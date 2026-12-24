#!/usr/bin/env bash
#
# lint-prompt.sh — quick checks on a filled prompt, before you send it.
#
#   FAIL  a file that doesn't exist, can't be read, is empty, or isn't plain text
#   FAIL  any <<...>> marker in the prompt, optional ones included: a filled prompt has none
#   FAIL  <<REQUIRED anywhere in the file, the header included
#   FAIL  another style of placeholder in the prompt:
#           {{...}}                             any text between the braces, unless it starts with a
#                                               dot: {{.Names}} is a Go template field
#           [YOUR ...]  [INSERT ...]            capitals, then a space, "_" or "-"; or "[Your ...]"
#                                               and "[Insert ...]" with a space, unless it is a link
#           <YOUR ...>  <Your ...>              the same, in angle brackets
#           TODO  TBD  FIXME  XXX               capitals, alone on a line or first on it with a colon,
#                                               after an optional list marker or checkbox
#         "Add a TODO list feature" is fine. A CI example with ${{ ... }} and JSX with ={{ ... }} are
#         flagged, inside a nested code block too: point at the file instead of pasting it.
#   FAIL  an empty <done> block, or a "Done when" line with no condition on it or under it
#   FAIL  a code fence that is never closed, or fences with no text inside
#   FAIL  a saved-file header ("Made from") without its "How to run" line or its Run log
#   WARN  a <<...>> marker outside the fences of a file with that header
#   WARN  a title or a lot of text outside the fences, and no "Made from" header: that text is
#         not linted, except that a <<...>> marker in it is a FAIL
#   WARN  no terminal state ("This ends in ..."), or no done line (a <done> block, or "Done when"
#         in a short prompt)
#   WARN  smells, by number from prompt-smells.md: 1 persona · 7 vague adverbs · 11 shouting ·
#         19 unbounded loop · 20 open-ended questions · 30 endless tweaking · 33 ask-first
#         ("check with me before ...", or three or more stops)
#   WARN  a likely contradiction: the prompt says "read-only" or "do not edit | modify | commit |
#         push | install", and another sentence tells the run to do it ("fix" counts as an edit).
#         A heuristic: a ban on one thing ("do not push to main") is not counted, and unusual
#         wording is missed.
#   WARN  a prompt of more than 60 lines in a file with no sign of an unattended, multi-agent or
#         reusable run: "unattended", "overnight", "Run log", "agents" or "handoff"
#
# The prompt is the text inside code fences. A fence closes only on a run of the same character at
# least as long as the one that opened it, so a four-backtick prompt can hold three-backtick blocks.
# A file with no fences is checked whole. Shell heredocs and bit shifts are not markers.
# This is a floor, not a review: sample 18 does the real diagnosis. A line on stderr says so after
# the last file.
#
# Usage:  ./scripts/lint-prompt.sh prompts/foo.md [more.md ...]
# Exit:   0 no FAIL (warnings allowed), 1 at least one FAIL, 2 bad usage.

set -u
export LC_ALL=C
[ $# -ge 1 ] || { echo "usage: $0 <prompt.md> [more.md ...]" >&2; exit 2; }

# Reads a file on stdin and prints one record per line, "KIND<TAB>line number<TAB>text":
#   P prompt text · O text outside the fences · R a line with <<REQUIRED ·
#   M another marker in the prompt · X another marker outside it · U the opener of an unclosed fence ·
#   E a done block or a "Done when" line that says nothing
# shellcheck disable=SC2016
SCAN='
function fence(l,   s, c, n, r) {
  s = l; sub(/^[ \t]+/, "", s); c = substr(s, 1, 1)
  if (c != "`" && c != "~") return 0
  n = 0; while (substr(s, n + 1, 1) == c) n++
  if (n < 3) return 0
  r = substr(s, n + 1)
  if (infence) {
    if (c == fch && n >= flen && r ~ /^[ \t]*$/) { infence = 0; return 1 }
    return 0
  }
  if (c == "`" && index(r, "`")) return 0
  infence = 1; fch = c; flen = n; opened = NR; fences++
  return 1
}
function marker(s,   i, pre, rest, w) {
  while ((i = index(s, "<<")) > 0) {
    pre = (i > 1) ? substr(s, i - 1, 1) : ""
    rest = substr(s, i + 2)
    s = rest
    # A heredoc: its delimiter stands alone on some line of the file.
    if (match(rest, /^-?[ \t]?["\047\\]?[A-Za-z_][A-Za-z0-9_]*["\047]?/)) {
      w = substr(rest, 1, RLENGTH); gsub(/[^A-Za-z0-9_]/, "", w)
      if ((w in alone) && substr(rest, RLENGTH + 1, 1) != ">") continue
    }
    if (index(rest, ">>")) return 1
    if (rest ~ /^[ \t=<]/) continue
    if (pre ~ /[0-9]/ && rest ~ /^[0-9]/) continue
    return 1
  }
  return 0
}
# Placeholders in other styles. The header lists them.
function other(s,   t) {
  if (s ~ /[{][{][ \t]*[^. \t{}][^{}]*[}][}]/) return 1
  if (s ~ /\[(YOUR|INSERT)[ _-][^]]*\]/ || s ~ /\[(Your|Insert) [^]]*\]([^(]|$)/) return 1
  if (s ~ /<(YOUR[ _-]|Your )[^<>]*>/) return 1
  t = bare(s)
  return t ~ /^(TODO|TBD|FIXME|XXX)[ \t]*(:|$)/
}
# A line without its indent, heading, list, checkbox and bold marks.
function bare(s) {
  gsub(/[*][*]|__/, "", s)
  sub(/^[ \t>#]+/, "", s)
  sub(/^([-*+]|[0-9]+[.)])[ \t]+/, "", s)
  sub(/^\[[ xX]\][ \t]*/, "", s)
  sub(/[ \t]+$/, "", s)
  return s
}
# True if line i opens a <done> block that closes with only blank space inside.
function emptydone(i,   s, at) {
  s = text[i]
  if (s !~ /^[ \t]*<done>/) return 0
  sub(/^[ \t]*<done>/, "", s)
  while (1) {
    at = index(s, "</done>")
    if (at) s = substr(s, 1, at - 1)
    if (s ~ /[^ \t]/) return 0
    if (at) return 1
    if (++i > NR) return 0
    s = text[i]
  }
}
# True if line i is "Done when" with no condition: none on the line, and what follows is the end of
# the prompt, a heading, a tag, or another part of the prompt.
function emptywhen(i,   s) {
  s = tolower(bare(text[i]))
  if (s !~ /^done when/) return 0
  s = substr(s, 10); gsub(/\342\200\246/, "", s)
  if (s ~ /[^ \t:.,_*-]/) return 0
  while (++i <= NR && kind[i] == kind[i - 1] && text[i] !~ /[^ \t]/) ;
  if (i > NR || kind[i] != kind[i - 1] || text[i] ~ /^[ \t]*(#|<\/?[a-z-]+>)/) return 1
  s = tolower(bare(text[i]))
  return s ~ /^(context|task|boundary|output|rules|reminder)[ \t]*:/ ||
         s ~ /^(if [^.,]*blocked|do not |don.t |never |cite |this ends )/
}
NR == 1 { sub(/^\357\273\277/, "") }
{
  sub(/\r$/, "")
  text[NR] = $0
  kind[NR] = fence($0) ? "-" : (infence ? "P" : "O")
  w = $0; gsub(/^[ \t]+|[ \t]+$/, "", w)
  if (w ~ /^[A-Za-z_][A-Za-z0-9_]*$/) alone[w] = 1
}
END {
  for (i = 1; i <= NR; i++) {
    k = fences ? kind[i] : "P"
    if (k != "-") print k "\t" i "\t" text[i]
    if (text[i] ~ /<<[ \t]*REQUIRED/) print "R\t" i "\t" text[i]
    else if (marker(text[i])) print (k == "O" ? "X" : "M") "\t" i "\t" text[i]
    else if (k == "P" && other(text[i])) print "M\t" i "\t" text[i]
    if (k == "P" && (emptydone(i) || emptywhen(i))) print "E\t" i "\t" text[i]
  }
  if (infence) print "U\t" opened "\t" text[opened]
}'

# Reads "line number<TAB>text" and prints one line, "line number<TAB>ban<TAB>line number<TAB>order", for
# the first sentence that orders what another sentence bans.
# shellcheck disable=SC2016
CONTRADICTION='
# Notes what a sentence bans. A ban counts only when it is general: "do not edit files" is, and
# "do not edit the changelog" or "do not push until I say so" is not.
function bans(s, ln,   r, w) {
  if (s ~ /^read-only$|(^| )read-only (task|review|audit|run|session|pass|job)( |$)|(task|review|audit|run|session|job|work) is read-only$/) {
    ban("edit", s, ln); ban("commit", s, ln); ban("push", s, ln); ban("install", s, ln)
  }
  if (!match(s, /(^| )(do not|don.t|never|must not) /) || s ~ / (until|unless|without|before|yet)( |$)/) return
  r = " or " substr(s, RSTART + RLENGTH)
  sub(/,? because .*/, "", r)
  gsub(/, or |, and |, | and /, " or ", r)
  while (match(r, / or (edit|modify|commit|push|install)( |$)/)) {
    w = substr(r, RSTART + 4, RLENGTH - 4); sub(/ $/, "", w)
    r = " " substr(r, RSTART + RLENGTH)
    # "edit or delete the source" bans both for that one thing.
    if (r ~ /^ or ([a-z]+ or )*[a-z]+ (the|this|that|your|our|my|its) / && r !~ / the (files?|code) *$/) return
    if (r ~ /^ ((any |the |new )?(files?|code|packages?|dependencies|anything|it|them)( |$))?(or |$)/)
      ban(w, s, ln)
    r = " " r; gsub(/  +/, " ", r)
  }
}
function ban(w, s, ln) {
  if (w == "modify") w = "edit"
  if (!(w in banned)) { banned[w] = s; at[w] = ln }
}
# Notes what a sentence orders: a verb that opens it, follows "then", or is joined to a verb that
# opens it. "Report the file and commit" names two things, so a joined verb needs an acting opener.
function orders(s, ln) {
  if (s ~ /(^| )(do not|don.t|never|not|cannot|can.t|without|nothing|only|i|i.ll|we|they|will|would)( |$)/) return
  if (s ~ / [|] /) return  # a list of choices
  sub(/^(please|now|next|first|finally|and),? /, "", s)
  gsub(/(commit|push|install|edit|fix) (messages?|hash(es)?|history|access|events?|scripts?|guides?|steps?|versions?|rounds?)/, "noun", s)
  s = " " s " "
  order(s, "edit", "(edit|modify|fix|refactor)", ln)
  order(s, "commit", "commit", ln)
  order(s, "push", "push", ln)
  order(s, "install", "install", ln)
}
function order(s, w, verb, ln) {
  if (w in told) return
  # "Fix" is often a noun, so a joined one needs an object: "review it and fix the bugs".
  if (s ~ ("^ (then )?" verb "[ ,]") || s ~ (" then " verb "[ ,]") ||
      (s ~ /^ (then )?(fix|edit|modify|refactor|commit|push|install|review|find|read|write|add|update|check|test|run|implement|make|create|build|apply|go|remove|delete|rename|convert|merge|reproduce|clean|bump|upgrade)[ ,]/ &&
       s ~ ("(,| and) " verb (w == "edit" ? " (it|them|the|any|all|every|each|what|whatever|everything|and) " : "[ ,]")))) {
    told[w] = s; line[w] = ln
  }
}
# One sentence, or the part before a colon. "skip" is on for text that is not an order: what follows
# a colon after more than two words ("an irreversible step: push"), and anything after a lead that
# excludes ("Not allowed:"). "lead" keeps that second case on for the list under it.
function sentence(s, ln, colon,   words, low, parts) {
  gsub(/^[ \t]+|[ \t]+$/, "", s)
  if (s == "") return
  low = tolower(s); gsub(/`[^`]*`|"[^"]*"/, "that", low); gsub(/[ \t]+/, " ", low)
  bans(low, ln)
  if (!skip) orders(low, ln)
  skip = lead
  if (colon) {
    words = split(low, parts, " ")
    lead = low ~ /(^| )(not|no|never|don.t|without|forbidden|off-limits|non-goals?|stops?|ask|before|avoid|irreversible)( |$)/
    skip = lead || words > 2
  }
}
function flush() { sentence(buf, from, 0); buf = "" }
# Splits the prompt into sentences. A list item, a heading, a tag, a table row or a blank line ends one.
{
  tab = index($0, "\t"); ln = substr($0, 1, tab - 1); s = substr($0, tab + 1)
  indented = s ~ /^[ \t]/
  item = s ~ /^[ \t]*([-*+]|[0-9]+[.)])[ \t]/
  if (item || s !~ /[^ \t]/ || s ~ /^[ \t]*(<\/?[a-z-]+>|#|\|)/) {
    flush()
    if (!item && s ~ /[^ \t]/) lead = 0
    skip = lead
  }
  if (s ~ /^[ \t]*(<\/?[a-z-]+>[ \t]*$|\|)/) next
  sub(/^[ \t]*(#+|[-*+]|[0-9]+[.)])[ \t]+/, "", s); sub(/^\[[ xX]\][ \t]*/, "", s)
  gsub(/[*][*]/, "", s); gsub(/ \342\200\224 /, ". ", s)
  if (buf == "") { from = ln; if (!item && !indented && s ~ /[^ \t]/) { lead = 0; skip = 0 } }
  buf = buf " " s
  while (match(buf, /[.!?;:]([ \t]|$)/)) {
    colon = substr(buf, RSTART, 1) == ":"
    piece = substr(buf, 1, RSTART - 1); buf = substr(buf, RSTART + 1)
    sentence(piece, from, colon); from = ln
  }
  if (buf !~ /[^ \t]/) buf = ""
}
END {
  flush()
  n = split("edit commit push install", verbs, " ")
  for (i = 1; i <= n; i++) {
    w = verbs[i]
    if (w in banned && w in told) {
      s = told[w]; gsub(/^ | $/, "", s)
      print at[w] "\t" banned[w] "\t" line[w] "\t" s
      exit
    }
  }
}'

nl='
'
# Lines of one kind from the scan, as "line number<TAB>text". The first test starts no process.
of() {
  case "$nl$scan" in *"$nl$1	"*) ;; *) return 0 ;; esac
  printf '%s\n' "$scan" | awk -v k="$1" 'substr($0, 1, 2) == k "\t" { print substr($0, 3) }'
}

# report LEVEL MESSAGE — turns "line number<TAB>text" on stdin into one message per line.
report() {
  while IFS='	' read -r ln text; do
    if [ "${#text}" -gt 80 ]; then text="${text:0:80}"; text="${text% *}..."; fi
    printf '%s:%s: %s %s: %s\n' "$f" "$ln" "$1" "$2" "$text"
  done
}
fail() { printf '%s: FAIL %s\n' "$f" "$1"; fails=1; }
warn() { printf '%s: WARN %s\n' "$f" "$1"; }
# flag KIND MESSAGE — every line of that kind is a FAIL.
flag() {
  local hits
  hits=$(of "$1")
  [ -n "$hits" ] || return 0
  printf '%s\n' "$hits" | report FAIL "$2"
  fails=1
}
# has TEXT PATTERN [case] — an extended regular expression, in any case unless the third word is "case".
# It starts no process. It reads TEXT as one string, so "." and "[^x]" can run past a line end.
has() {
  local found=1
  [ "${3:-}" = case ] || shopt -s nocasematch
  [[ "$1" =~ $2 ]] && found=0
  shopt -u nocasematch
  return "$found"
}
# smell NUMBER-AND-NAME PATTERN [grep flag] — has() rules most patterns out, and grep finds the lines.
smell() {
  local hits
  if [ -n "${3:-}" ]; then has "$prompt" "$2" || return 0; else has "$prompt" "$2" case || return 0; fi
  hits=$(grep ${3:+"$3"} -E -- "$2" <<< "$prompt") || return 0
  printf '%s\n' "$hits" | report WARN "smell $1"
}

fails=0
for f in "$@"; do
  if [ ! -e "$f" ]; then fail "no such file"; continue; fi
  if [ ! -f "$f" ]; then fail "not a regular file"; continue; fi
  if [ ! -r "$f" ]; then fail "can't read the file (check its permissions)"; continue; fi
  if ! grep -q '[^[:space:]]' < "$f"; then fail "the file is empty"; continue; fi
  if [ "$(wc -c < "$f")" -ne "$(tr -d '\000' < "$f" | wc -c)" ]; then
    fail "not plain text (it has NUL bytes; save it as UTF-8)"; continue
  fi
  if ! scan=$(awk "$SCAN" < "$f") || [ -z "$scan" ]; then fail "couldn't read the file"; continue; fi

  prompt=$(of P)
  outside=$(of O)
  wrapper=""
  if has "$outside" 'Made from'; then wrapper=yes; fi

  flag U "code fence never closed"
  flag R "unfilled placeholder"
  flag M "placeholder left in the prompt"
  if [ -n "$wrapper" ]; then
    of X | report WARN "placeholder left outside the prompt"
  else
    flag X "placeholder left in"
  fi

  flag E "nothing says when it is done"

  if ! has "$prompt" '	[[:blank:]]*[^[:space:]]'; then
    fail "no prompt text inside the code fences"; continue
  fi

  if [ -n "$wrapper" ]; then
    has "$outside" 'How to run' || fail "saved-file header has no \"How to run\" line"
    has "$outside" '	## Run log' || fail "saved file has no \"## Run log\" section"
  elif [ -n "$outside" ]; then
    size=$(printf '%s\n' "$outside" | cut -f2- | tr -d '[:space:]' | wc -c | tr -d ' ')
    if [ "$size" -gt 200 ]; then
      warn "$size characters outside the code fences were not linted, and there is no \"Made from\" header"
    elif has "$outside" '	# '; then
      warn "header has no \"Made from\" line"
    fi
  fi

  has "$prompt" '(^|[^a-z])(ends (in|with|when)|this ends)([^a-z]|$)' ||
    warn "no terminal state (\"This ends in ...\") — smell 2"
  has "$prompt" '<done>|Done when' || warn "no done line (<done> or \"Done when\") — smell 22"

  smell "1 persona" 'you are (a|an) [^.]{0,40}(expert|world-class|senior|staff|principal)' -i
  smell "7 vague adverb" '(^|[^A-Za-z])(thorough(ly)?|careful(ly)?|properly|deeply|robust|best practices)([^A-Za-z]|$)' -i
  smell "11 shouting" '(^|[^A-Z])(CRITICAL|IMPORTANT|MUST|NEVER|ALWAYS)([^A-Z]|$)|!!!'
  smell "19 unbounded loop" "until (it'?s |it is )?perfect|keep (improving|iterating)" -i
  smell "20 open-ended question" 'ask me (if|whenever|when)' -i
  smell "30 endless tweaking" "keep tweaking|until I('m| am)? (happy|satisfied|like)" -i
  smell "33 ask-first" '(check|confirm) with me (before|after|first|at)|ask me (before|after) (each|every)|stop (at|after|before) (the end of )?(each|every)' -i

  stops=$(grep -ciE 'wait for (me|my)|then wait|stop and wait|wait before|stop (once|twice)' <<< "$prompt")
  [ "$stops" -lt 3 ] || warn "$stops lines ask the run to stop and wait — smell 33: could some be reports (B19) or logged decisions (B29)?"

  clash=$(awk "$CONTRADICTION" <<< "$prompt")
  if [ -n "$clash" ]; then
    IFS='	' read -r ban_line ban order_line order <<EOF
$clash
EOF
    warn "possible contradiction: line $ban_line says \"$ban\", and line $order_line says \"$order\" (a heuristic: read both lines)"
  fi

  lines=$(grep -c '' <<< "$prompt")
  if [ "$lines" -gt 60 ] && ! has "$prompt$outside" 'unattended|overnight|run log|agents|handoff'; then
    warn "long prompt: check that each block is there because of a failure you have seen ($lines lines)"
  fi
done

echo "lint checks form only; it cannot tell whether the prompt asks for the right thing." >&2
exit "$fails"
