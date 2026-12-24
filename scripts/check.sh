#!/usr/bin/env bash
#
# check.sh — consistency checks for this prompt template library.
# Run it before committing a change to the library.
#
#   0. ENDINGS — no library file has CRLF line endings.
#   1. SHAPES  — the README Shapes table and samples/ hold the same numbers, and every sample's
#                "Core blocks" and "Often add" lines match its row.
#   2. BLOCKS  — every block from B1 to the highest one is defined in blocks.md exactly
#                once, and no file refers to a block number past it.
#   3. TREE    — the README tree names every sample on disk, and nothing that isn't there.
#   4. FENCES  — every code fence is closed.
#   5. TABLES  — every row of a table has the same number of columns as its first row.
#   6. FIXES   — the fix for each of the eight design failures, and for the done and autonomy
#                failures, is still present. Deleting one is as easy as breaking it, so this pins
#                them. A fix in a sample has to be in its full version.
#   7. PLAIN   — the design pack (samples 19-23, blocks B25 onward, the design and autonomy
#                smells) and the skills avoid the hard words listed in HARD.
#   8. SCRIPTS — every script in scripts/ parses.
#   9. SKILLS  — every skill has closed front matter, a name equal to its folder and a
#                description of 1,024 characters at most, SKILL.md has 200 lines at most, and
#                every library file a skill names exists.
#  10. COUNTS  — smells are numbered 1 to N with no gap or duplicate, and the block, sample and
#                smell counts written in prose match the files.
#  11. TRIGGERS — each situational block has a row in the blocks.md trigger table and a compact
#                add-on in prompt-template.md.
#  12. BODY    — the prompt under a sample's "Full version" contains what its "Core blocks" line
#                promises (see MARKERS). The short version doesn't count.
#  13. LABELS  — "unverified" appears only as the label "(recalled, unverified)".
#  14. LINTER  — lint-prompt.sh fails bad prompts, passes good ones, and gives each smell it
#                checks the right number on that smell's own example.
#  15. LAYOUT  — samples 01 and up have one "Short version" section and then one "Full version"
#                section.
#  16. SHORT   — each short version is one code fence of 20 lines at most, with no marker or TODO,
#                and passes lint-prompt.sh. So do the filled examples in prompt-template.md,
#                README.md and the prompt-builder skill. The unfilled short prompt is 20 lines at
#                most and fails lint-prompt.sh.
#  17. LINKS   — every relative link in a markdown file leads to a file in the library, and every
#                #anchor to a heading in it. docs-results.md may be missing.
#  18. PLUGIN  — the plugin files are valid JSON, name the same plugin, and point at it; the install
#                command in the docs uses their names. Skipped with a note if there is no python3.
#
# Scope: the library's own files. In a git work tree those are the tracked files, plus new files that
# git doesn't ignore: markdown files at the root, and files in samples/, scripts/, skills/ and
# .claude-plugin/. So a new sample is checked before its first commit. Elsewhere they are the
# markdown files and the license at the root, and those four folders. Notes in docs/ and filled
# prompts in prompts/ are never read: lint-prompt.sh checks a filled prompt.
#
# The checks read a temporary copy with LF line endings. Nothing is written in the repository.
#
# Usage:  ./scripts/check.sh
# Exit:   0 all checks pass, 1 something failed.

set -u
export LC_ALL=C
unset CDPATH
cd -- "$(dirname -- "$0")/.." || exit 1
fail=0
bad() { echo "FAIL: $*"; fail=1; }

tmp=$(mktemp -d "${TMPDIR:-/tmp}/check-library.XXXXXX") || { echo "FAIL: can't create a temporary folder"; exit 1; }
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
lib="$tmp/library"
mkdir "$lib" "$tmp/fixtures" "$tmp/short" "$tmp/full" || exit 1

# The library's files, one per line.
library_files() {
  if [ "$(git rev-parse --show-toplevel 2>/dev/null)" = "$(pwd -P)" ]; then
    git -c core.quotePath=false ls-files
    git -c core.quotePath=false ls-files --others --exclude-standard -- \
      ':(glob)*.md' samples scripts skills .claude-plugin
  else
    printf '%s\n' *.md LICENSE samples/*.md scripts/*.sh skills/*/*.md .claude-plugin/*.json
  fi
}

# 0. ENDINGS, and the copy the other checks read
cr=$(printf '\r')
library_files > "$tmp/files"
while IFS= read -r f; do
  [ -f "$f" ] || continue
  if grep -q "$cr\$" < "$f"; then bad "$f has CRLF line endings; save it with LF"; fi
  mkdir -p "$lib/$(dirname "$f")"
  tr -d '\r' < "$f" > "$lib/$f" || bad "can't read $f"
done < "$tmp/files"
cd "$lib" || exit 1
missing=0
for f in README.md blocks.md prompt-template.md prompt-smells.md scripts/check.sh scripts/lint-prompt.sh \
         skills/prompt-builder/SKILL.md samples/00-before-after.md \
         .claude-plugin/plugin.json .claude-plugin/marketplace.json; do
  [ -s "$f" ] || { bad "missing or empty file $f"; missing=1; }
done
[ "$missing" -eq 0 ] || { echo "CHECKS FAILED"; exit 1; }

# awk: fence(line) is true for a line that opens or closes a code fence, and infence says whether the
# line is inside one. A fence closes on a run of the same character at least as long as its opener.
# shellcheck disable=SC2016
FENCE='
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
  infence = 1; fch = c; flen = n; opened = NR
  return 1
}'
# fenced FILE HEADING [N] — the text inside the code fences of one section of FILE, or of its Nth
# fence only. A section runs to the next heading of the same level or higher. An empty HEADING means
# the whole file. fence_count takes the same FILE and HEADING.
# shellcheck disable=SC2016
SECTION='
BEGIN { all = (h == ""); match(h, /^#+/); level = RLENGTH }
{ was = infence; edge = fence($0) }
!was && !edge && /^#+ / { match($0, /^#+/); if ($0 == h) on = 1; else if (RLENGTH <= level) on = 0; next }
!(on || all) { next }
edge && infence { count++ }'
fenced() { awk -v h="$2" -v only="${3:-0}" "$FENCE$SECTION"' !edge && infence && (!only || count == only)' "$1"; }
fence_count() { awk -v h="$2" "$FENCE$SECTION"' END { print count + 0 }' "$1"; }
lines_in() { wc -l < "$1" | tr -d ' '; }
# The blocks named on a sample's "Core blocks" or "Often add" line, e.g. "B1 B2".
header_blocks() { grep -m1 "^- \*\*$2:\*\*" "$1" | grep -oE 'B[0-9]+' | tr '\n' ' ' | sed 's/ $//'; }
column() { printf '%s\n' "$1" | awk -F'|' -v c="$2" '{ gsub(/^ +| +$/, "", $c); print $c }'; }

# 1. SHAPES
rows=$(sed -n '/^## Shapes/,/^## Hybrids/p' README.md | grep -E '^\| [0-9]+ \|')
[ -n "$rows" ] || bad "README Shapes table has no rows"
for n in $(printf '%s\n' "$rows" | awk '{ print $2 }'); do
  set -- samples/"$n"-*.md
  [ -f "$1" ] || bad "README Shapes table has row $n, but there is no samples/$n-*.md"
done
for f in samples/*.md; do
  b=$(basename "$f"); n=${b%%-*}
  case "$n" in 00) continue ;; [0-9][0-9]) ;; *) bad "$f doesn't start with a two-digit number"; continue ;; esac
  set -- samples/"$n"-*.md
  [ $# -eq 1 ] || [ "$f" != "$1" ] || bad "$# samples have the number $n: $*"
  row=$(printf '%s\n' "$rows" | grep "^| $n |")
  [ -n "$row" ] || { bad "README Shapes table has no row $n for $f"; continue; }
  [ "$(printf '%s\n' "$row" | wc -l)" -eq 1 ] || { bad "README Shapes table has more than one row $n"; continue; }
  case "$row" in *"($f)"*) ;; *) bad "README Shapes row $n doesn't link to $f" ;; esac
  sc=$(header_blocks "$f" "Core blocks"); rc=$(column "$row" 4)
  so=$(header_blocks "$f" "Often add"); ro=$(column "$row" 5)
  [ -n "$sc" ] || bad "$f has no \"Core blocks\" line"
  [ "$sc" = "$rc" ] || bad "$n core: sample='$sc' readme='$rc'"
  [ "$so" = "$ro" ] || bad "$n often: sample='$so' readme='$ro'"
done

# 15. LAYOUT, and the two prompts of each sample for the checks below
for f in samples/[0-9][0-9]-*.md; do
  b=$(basename "$f")
  case "$b" in 00-*) continue ;; esac
  got=$(awk "$FENCE"'
    { was = infence; edge = fence($0) }
    !was && !edge && /^## (Short|Full) version *$/ { printf "%s ", $2 }' "$f")
  case "$got" in
    "Short Full ") ;;
    *Short*Full*|*Full*Short*) bad "$f must have one \"## Short version\" and then one \"## Full version\"; it has: $got" ;;
    *) case "$got" in *Short*) ;; *) bad "$f has no \"## Short version\" section" ;; esac
       case "$got" in *Full*) ;; *) bad "$f has no \"## Full version\" section" ;; esac ;;
  esac
  fenced "$f" "## Short version" > "$tmp/short/$b"
  fenced "$f" "## Full version" > "$tmp/full/$b"
done

# 2. BLOCKS
max=$(grep -oE '^## B[0-9]+ — ' blocks.md | grep -oE '[0-9]+' | sort -n | tail -1)
[ -n "$max" ] || { bad "no blocks found in blocks.md"; max=0; }
for i in $(seq 1 "$max"); do
  c=$(grep -c "^## B$i — " blocks.md)
  [ "$c" -eq 1 ] || bad "blocks.md defines B$i $c times"
done
for f in *.md samples/*.md skills/*/*.md; do
  [ -f "$f" ] || continue
  for k in $(grep -oE '(^|[^A-Za-z0-9])B[0-9]+' "$f" | sed 's/.*B//' | sort -un); do
    { [ "$k" -ge 1 ] && [ "$k" -le "$max" ]; } || bad "block ref out of range (B1-B$max): B$k in $f"
  done
done

# 3. TREE
for p in $(grep -oE '[0-9]{2}-[a-z0-9-]+\.md' README.md | sort -u); do
  [ -f "samples/$p" ] || bad "README names samples/$p, not on disk"
done
for f in samples/*.md; do grep -qF "── $(basename "$f") " README.md || bad "$(basename "$f") not in the README tree"; done
for p in prompt-template.md blocks.md prompt-smells.md 'prompts/' 'scripts/' 'skills/' 'lint-prompt.sh'; do
  grep -qF "$p" README.md || bad "README tree doesn't mention $p"
done
for d in skills/*/; do
  [ -d "$d" ] || continue
  grep -qF "$(basename "$d")/" README.md || bad "README tree doesn't mention skill $(basename "$d")"
done

# 4. FENCES
for f in *.md samples/*.md skills/*/*.md; do
  [ -f "$f" ] || continue
  out=$(awk "$FENCE"' { fence($0) } END { if (infence) print opened }' "$f")
  [ -z "$out" ] || bad "code fence never closed in $f, opened at line $out"
done

# 5. TABLES (outside fences)
for f in *.md samples/*.md skills/*/*.md; do
  [ -f "$f" ] || continue
  out=$(awk "$FENCE"'
    fence($0) || infence { intable = 0; next }
    /^\|/ { n = gsub(/\|/, "|")
            if (!intable) { intable = 1; want = n; start = NR }
            else if (n != want) print "line " NR " has " n " pipes; table at line " start " has " want
            next }
    { intable = 0 }' "$f")
  [ -z "$out" ] || bad "table columns in $f: $out"
done

# 6. FIXES
need() { [ -f "$1" ] || { bad "missing file $1"; return; }; grep -qiF -- "$2" "$1" || bad "fix missing in $1: $2"; }
# need_full SAMPLE TEXT — the same, in the prompt of the sample's full version.
need_full() {
  [ -f "$tmp/full/$1" ] || { bad "missing file samples/$1"; return; }
  grep -qiF -- "$2" "$tmp/full/$1" || bad "fix missing in the full version of samples/$1: $2"
}
need blocks.md "anti-reference"
need blocks.md "screens × states"
need blocks.md "NEW COMPONENT"
need blocks.md "ready for sign-off"
need_full 19-claude-design.md "<visual-direction>"
need_full 19-claude-design.md "<states>"
need_full 19-claude-design.md "<rounds>"
need_full 19-claude-design.md "<deck>"
need_full 20-ui-in-code.md "NEW COMPONENT"
need_full 20-ui-in-code.md "<states>"
need_full 20-ui-in-code.md "<rounds>"
need samples/04-build-implement.md "B26"
need samples/14-transform-port.md "B26"
need_full 21-system-design-doc.md "ASSUMED"
need_full 21-system-design-doc.md "show the arithmetic"
need_full 21-system-design-doc.md "at least two"
need_full 21-system-design-doc.md "Rejected options"
need_full 21-system-design-doc.md "must stay true"
need_full 21-system-design-doc.md "Revisit when"
need_full 22-diagram.md "one question per diagram"
need_full 22-diagram.md "legend"
need_full 22-diagram.md "facts this diagram depends on"
# done and autonomy
need blocks.md "taken after your last change"
need blocks.md "Every line must name its own check"
need blocks.md "mark it undetermined and carry on"
need blocks.md "for facts, findings, and done lines alike"
need blocks.md "B29's rung 4"
need blocks.md "Report and carry on"
need blocks.md "The file is a lead, not a fact"
need blocks.md "Keep going: when a unit is done"
need blocks.md "Stop and ask only for these"
need blocks.md "Decision log"
need blocks.md "never an invented fact"
need blocks.md "can't name a weakness with evidence"
need blocks.md "permission prompts are stops too"
need blocks.md "the environment itself is broken"
need blocks.md "smallest unit that runs end to end"
need blocks.md "Knowing that it stopped"
# course-correct, and the skill
need_full 23-course-correct.md "<unchanged>"
need_full 23-course-correct.md "<precedence>"
need_full 23-course-correct.md "survives a context compaction"
need skills/prompt-builder/SKILL.md "Size it first"
need skills/prompt-builder/SKILL.md "only for the facts that change the prompt's shape"
need skills/prompt-builder/continue.md "Log the last run"
need blocks.md "Use these words and no synonyms"
need prompt-template.md "<autonomy>"
need prompt-template.md "<improve>"
need prompt-template.md "reasons to stop closed"
need_full 17-long-running-agent.md "<autonomy>"
need_full 17-long-running-agent.md "decision log"
need_full 04-build-implement.md "run after your last change"
need prompt-smells.md "Ask-first reflex"
need prompt-smells.md "Unfalsifiable done"
need skills/prompt-builder/SKILL.md "Check before sending"
need skills/prompt-builder/SKILL.md "lint-prompt.sh"

# 7. PLAIN
HARD='adversarial|traceab|load-bearing|serializ|normative|orthogonal|leverage|surface area|synthesi'
for f in samples/19-*.md samples/2[0-3]-*.md skills/*/*.md; do
  [ -f "$f" ] || continue
  hits=$(grep -noiE "$HARD" "$f")
  [ -z "$hits" ] || bad "plain words in $f: $hits"
done
hits=$( { sed -n '/^## B25 — /,$p' blocks.md; sed -n '/^## Design smells/,/^## The three most expensive/p' prompt-smells.md; } | grep -oiE "$HARD")
[ -z "$hits" ] || bad "plain words in new blocks or smells: $hits"

# 8. SCRIPTS
linter_parses=yes
for f in scripts/*.sh; do
  if ! out=$("${BASH:-bash}" -n "$f" 2>&1); then
    bad "$f has a syntax error: $out"
    [ "$f" != scripts/lint-prompt.sh ] || linter_parses=no
  fi
done

# 9. SKILLS
for d in skills/*/; do
  d=${d%/}; f=$d/SKILL.md
  [ -f "$f" ] || { bad "$d has no SKILL.md"; continue; }
  # Front matter runs from "---" on line 1 to the next "---". Inside it, a line is a key, an
  # indented continuation, a comment, or blank, so body text before the "---" means it isn't closed.
  out=$(awk '
    NR == 1 { if ($0 != "---") { print "has no front matter on line 1"; done = 1; exit } next }
    $0 == "---" { done = 1; exit }
    !/^([A-Za-z_-]+:|[ \t]|#[^#]|$)/ || /^# / { print "front matter is not closed before line " NR; done = 1; exit }
    END { if (!done) print "front matter is never closed" }' "$f")
  if [ -n "$out" ]; then
    bad "$f $out"
  else
    front=$(awk 'NR > 1 && $0 == "---" { exit } NR > 1' "$f")
    name=$(printf '%s\n' "$front" | sed -n 's/^name: *//p')
    [ "$name" = "$(basename "$d")" ] || bad "$f has name '$name'; its folder is '$(basename "$d")'"
    # The description on one line, as a folded YAML value reads. Dropping the continuation bytes of
    # UTF-8 leaves one byte per character.
    size=$(printf '%s\n' "$front" | awk '
      /^[A-Za-z_-]+:/ { on = /^description:/; sub(/^description: *([>|][-+]?)? *$|^description: */, "") }
      on { gsub(/^[ \t]+|[ \t]+$/, ""); if ($0 != "") { printf "%s%s", sep, $0; sep = " " } }' |
      tr -d '\200-\277' | wc -c | tr -d ' ')
    [ "$size" -gt 0 ] || bad "$f front matter has no description"
    [ "$size" -le 1024 ] || bad "$f has a description of $size characters; the limit is 1024"
  fi
  size=$(lines_in "$f")
  [ "$size" -le 200 ] || bad "$f has $size lines; the limit is 200"
  for g in "$d"/*.md; do
    # The skill's README.md is for people, so SKILL.md doesn't have to name it.
    [ "$g" = "$f" ] || [ "$g" = "$d/README.md" ] || grep -qF "\`$(basename "$g")\`" "$f" || bad "$f doesn't point at $(basename "$g")"
    # Paths under a library folder, and bare file names in backticks: next to the skill or at the
    # library root. CLAUDE.md belongs to the user's project.
    for ref in $( { grep -oE '(samples|scripts|skills)/[A-Za-z0-9._/-]*[A-Za-z0-9]' "$g"
                    grep -oE '`[A-Za-z0-9_-]+\.(md|sh)`' "$g" | tr -d '`' | grep -vx 'CLAUDE\.md'; } | sort -u); do
      [ -e "$ref" ] || [ -e "$d/$ref" ] || bad "$g names $ref, not on disk"
    done
  done
done

for f in continue improve full-version delegate README; do
  [ -s "skills/prompt-builder/$f.md" ] || bad "missing or empty file skills/prompt-builder/$f.md"
done

# 10. COUNTS
core=$(sed '/^# Situational blocks/,$d' blocks.md | grep -cE '^## B[0-9]+ — ')
situ=$(sed -n '/^# Situational blocks/,$p' blocks.md | grep -cE '^## B[0-9]+ — ')
nums=$(grep -oE '^\| [0-9]+ \|' prompt-smells.md | tr -d '| ')
smells=$(printf '%s\n' "$nums" | sort -n | tail -1)
[ -n "$smells" ] || { bad "prompt-smells.md has no numbered smells"; smells=0; }
for i in $(seq 1 "$smells"); do
  c=$(printf '%s\n' "$nums" | grep -cx "$i")
  [ "$c" -eq 1 ] || bad "prompt-smells.md has smell number $i $c times"
done
samples=0
for f in samples/[0-9][0-9]-*.md; do case "$f" in samples/00-*) ;; *) samples=$((samples + 1)) ;; esac; done
# stated FILE PATTERN WANT WHAT — the first number in the first line of FILE that matches PATTERN.
stated() {
  local got
  got=$(grep -m1 -E -- "$2" "$1" | grep -oE '[0-9]+' | head -1)
  [ "$got" = "$3" ] || bad "$1 says '$got' $4; the files have $3"
}
got=$(grep -m1 '── blocks\.md ' README.md | grep -oE '[0-9]+ core \+ [0-9]+ situational')
[ "$got" = "$core core + $situ situational" ] || bad "README tree says '$got'; blocks.md has $core core + $situ situational"
stated README.md '^- \*\*[0-9]+ blocks\*\*' "$((core + situ))" "blocks (opening)"
got=$(grep -oE 'numbered B1 to B[0-9]+' README.md | grep -oE '[0-9]+$')
[ "$got" = "$max" ] || bad "README.md says the blocks are numbered B1 to 'B$got'; blocks.md ends at B$max"
stated README.md '^- \*\*[0-9]+ sample skeletons\*\*, one per kind of task, each with a short and a full version' \
  "$samples" "sample skeletons, each with a short and a full version (opening)"
stated README.md '^- \*\*[0-9]+ prompt smells\*\*' "$smells" "prompt smells (opening)"
stated README.md '── prompt-smells\.md ' "$smells" "smells (tree)"
stated prompt-smells.md '^[0-9]+ anti-patterns' "$smells" "anti-patterns (opening)"
for f in *.md samples/*.md skills/*/*.md; do
  # docs-results.md reports measurements, so a number of smells there isn't the size of the list.
  [ -f "$f" ] && [ "$f" != docs-results.md ] || continue
  for got in $(grep -oE '[0-9]+ (prompt )?(smells|anti-patterns|patterns)' "$f" | grep -oE '^[0-9]+' | sort -u); do
    [ "$got" = "$smells" ] || bad "$f says '$got' smells; prompt-smells.md has $smells"
  done
done

# 11. TRIGGERS
for b in $(sed -n '/^# Situational blocks/,$p' blocks.md | grep -oE '^## B[0-9]+ — ' | grep -oE 'B[0-9]+'); do
  sed -n '/^# Situational blocks/,/^## B/p' blocks.md | grep -q "^| $b |" || bad "blocks.md trigger table has no row $b"
  grep -q "^\*\*$b " prompt-template.md || bad "prompt-template.md has no compact add-on for $b"
done

# 12. BODY
# MARKERS — one line per check: block, where to look, pattern. The place is "tag" (the pattern is
# the name of a section that must open and close), "text" (the whole full version on one line), or a
# comma-separated list of sections. Every line for a block has to hold.
# No block is left out. Two markers show less than the others: B9's word also appears in done
# lines, and B12's only shows that <rules> forbids something, not that it's the right thing.
MARKERS="
B1 tag context
B2 text (^|[^a-z])(ends (in|with|when)|this ends)[^a-z]
B3 task,tool,unchanged (do not|don't) (edit|modify|install|start|post|run|change|call|touch|commit|delete)|not allowed:|write (code )?only|select only|only file you may write|the boundary
B4 tag phases
B5 tag evidence
B6 text <judgment>|tie-breaker
B7 text <self-check>|phase [0-9] — [^(]*(adversarial pass|self-check|equivalence check|check your own work|prove it wrong) \((exactly )?once
B8 tag output
B9 text undetermined
B10 text questions[^.]{0,80}(default assumption|the answer you)
B11 text blocked on one [a-z]+, finish every other
B11 text not covered
B12 rules (^| )(don't|never) [a-z]
B13 tag done
B14 tag sources
B15 tag glossary
B16 tag audience
B17 tag environment
B18 tag data-safety
B19 text <checkpoints>|wait for my go
B20 tag examples
B21 tag continuity
B22 tag priorities
B23 tag effort
B24 tag recency
B25 tag visual-direction
B26 tag states
B27 tag build-target
B28 tag rounds
B29 tag autonomy
B30 tag improve"
# Samples that carry a block's rule inside another section, with no section of its own. Each line
# replaces that block's marker for that sample, and pins the words that do the job there.
FOLDED="
01 B5 phases actually probe\. don't guess
08 B5 phases count, don't estimate
13 B5 phases read the profile, don't guess from code
15 B5 phases profile the tables you'll use
22 B5 phases each with its source \(.file:line
15 B7 phases sanity checks, all of them
23 B8 apply report what the plan gained, lost, or reordered
23 B14 tag precedence
23 B21 apply write each change into .* under decisions"

# The text of one section of $prompt, on one line.
section() {
  awk -v t="$1" '
    $0 == "</" t ">" { on = 0 }
    on { gsub(/ +/, " "); printf "%s ", $0 }
    $0 == "<" t ">" { on = 1 }' <<< "$prompt"
}
nl='
'
# lines_for TABLE KEY — sets want to the lines of TABLE that start with KEY, without the key.
lines_for() {
  local line
  want=""
  while IFS= read -r line; do
    case "$line" in "$2 "*) want="$want${want:+$nl}${line#"$2 "}" ;; esac
  done <<EOF
$1
EOF
}
# matches TEXT PATTERN — an extended regular expression, in any case. It starts no process.
matches() {
  local found=1
  shopt -s nocasematch
  [[ "$1" =~ $2 ]] && found=0
  shopt -u nocasematch
  return "$found"
}
# holds PLACE PATTERN
holds() {
  local t
  case "$1" in
    tag)  case "$nl$prompt$nl" in *"$nl<$2>$nl"*"$nl</$2>$nl"*) return 0 ;; *) return 1 ;; esac ;;
    text) matches "$flat" "$2" ;;
    *)    for t in $(printf '%s' "$1" | tr ',' ' '); do matches "$(section "$t")" "$2" && return 0; done
          return 1 ;;
  esac
}
for f in samples/[0-9][0-9]-*.md; do
  n=$(basename "$f" | cut -c1-2)
  [ "$n" = "00" ] && continue
  prompt=$(cat "$tmp/full/$(basename "$f")")
  flat=$(printf '%s\n' "$prompt" | tr '\n' ' ' | tr -s ' ')
  for b in $(header_blocks "$f" "Core blocks"); do
    lines_for "$FOLDED" "$n $b"
    [ -n "$want" ] || lines_for "$MARKERS" "$b"
    [ -n "$want" ] || { bad "$f has $b as core, and MARKERS in check.sh has no line for $b"; continue; }
    while read -r place pattern; do
      [ "$place" = tag ] && what="complete <$pattern> section" || what="text matching: $pattern"
      holds "$place" "$pattern" || bad "$f has $b as core, but its full version has no $what"
    done <<EOF
$want
EOF
  done
done

# 13. LABELS
for f in samples/*.md prompt-template.md; do
  hits=$(sed 's/(recalled, unverified)//g' "$f" | grep -niF 'unverified')
  [ -z "$hits" ] || bad "use \"undetermined\" in $f: $hits"
done

# 14. LINTER
# lints WANT WHAT FILE [TEXT] — the linter's exit code on FILE is WANT, and its output has TEXT.
lints() {
  local got
  lint_out=$("${BASH:-bash}" scripts/lint-prompt.sh "$3" 2>&1); got=$?
  [ "$got" -eq "$1" ] || { bad "lint-prompt.sh exits $got on $2, not $1"; return; }
  case "$lint_out" in *"${4:-}"*) ;; *) bad "lint-prompt.sh on $2 doesn't say \"$4\"" ;; esac
}
# lints_without WHAT FILE TEXT — the linter passes FILE, and its output doesn't have TEXT.
lints_without() {
  lints 0 "$1" "$2"
  case "$lint_out" in *"$3"*) bad "lint-prompt.sh on $1 says \"$3\"" ;; esac
}
if [ "$linter_parses" = yes ]; then
  fx="$tmp/fixtures"
  good='Review the parser. This ends in a report.
Done when every row has a file:line.'
  : > "$fx/empty.md"
  printf '%s\n<<REQUIRED: scope>>\n' "$good" > "$fx/unfenced.md"
  printf '%s\nKeep: <<optional: a note>>\n' "$good" > "$fx/optional.md"
  printf '````\n%s\n```\nrun <<command>>\n```\n````\n' "$good" > "$fx/nested.md"
  printf '# <<REQUIRED: name>>\n\n```\n%s\n```\n' "$good" > "$fx/header.md"
  printf '```\n%s\n' "$good" > "$fx/unclosed.md"
  printf '%s\n' "$good" > "$fx/clean.md"
  printf '# Parser\n\n- **Made from:** sample 02.\n\nHow to run: paste the box.\n\n````\n%s\n```\ncat <<EOF\nx\nEOF\n```\n````\n\n## Run log\n' "$good" > "$fx/saved file.md"
  fenced prompt-template.md "## 1. The short prompt" 1 > "$fx/short.md"
  # Placeholders in other styles, one file per style, and text that only looks like one.
  printf '%s\nModule: {{MODULE}}\n' "$good" > "$fx/braces.md"
  printf '%s\nRepo: [YOUR REPO]\n' "$good" > "$fx/your.md"
  printf '%s\nName: [INSERT NAME]\n' "$good" > "$fx/insert.md"
  printf '%s\nToken: <YOUR TOKEN>\n' "$good" > "$fx/angle.md"
  printf '%s\n- TBD\n' "$good" > "$fx/tbd.md"
  printf '%s\nAdd a TODO list feature. Run `docker ps --format "{{.Names}}"`. See [Your profile](profile.md) and `row[insert_at]`.\n' "$good" > "$fx/lookalikes.md"
  printf 'Review {{MODULE}} in [YOUR REPO]. This ends in a report.\nTODO: say what matters\nDone when every row has a file:line.\n' > "$fx/styles.md"
  # Done lines that say nothing, and ones whose condition is on the next lines.
  printf 'Fix the parser. This ends in a commit.\n<done>\n\n</done>\n' > "$fx/done-block.md"
  printf 'Fix the parser. This ends in a commit.\nDone when:\n\nIf blocked, finish the rest.\n' > "$fx/done-line.md"
  printf 'Fix the parser. This ends in a commit.\nDone when:\n\n- `make test` passes\n\n<done>\n- [ ] `make test` passes\n</done>\n' > "$fx/done-list.md"
  printf 'You are a world-class senior engineer. Fix the parser and iterate forever.\nThis ends in a commit.\n<done>\n</done>\n' > "$fx/persona.md"
  # A ban and an order that clash, and bans that leave room for the order.
  printf 'Review the parser. Do not edit.\nThis ends in a report.\nThen fix and push.\nThis ends in a commit.\nDone when `make test` passes.\n' > "$fx/clash.md"
  printf 'This is a read-only task. This ends in a report.\n1. Install the profiler.\nDone when every row has a file:line.\n' > "$fx/clash-read-only.md"
  printf 'Fix the parser and commit the fix. Do not push to `main`, and do not edit the changelog. Push the branch.\nNot allowed: install.\nThis ends in a commit.\nDone when `make test` passes.\n' > "$fx/no-clash.md"
  { printf '%s\n' "$good"; seq 1 59 | sed 's/^/Read chapter /'; } > "$fx/long.md"
  { cat "$fx/long.md"; echo 'This runs unattended.'; } > "$fx/long-run.md"
  { printf '%s\n' "$good"; seq 1 58 | sed 's/^/Read chapter /'; } > "$fx/sixty.md"

  lints 1 "a missing file" "$fx/none.md" "no such file"
  lints 1 "an empty file" "$fx/empty.md" "empty"
  lints 1 "an unfenced <<REQUIRED" "$fx/unfenced.md" "unfilled placeholder"
  lints 1 "a kept optional marker" "$fx/optional.md" "placeholder left in"
  lints 1 "a marker in a nested fence" "$fx/nested.md" "placeholder left in"
  lints 1 "a <<REQUIRED in the header" "$fx/header.md" "unfilled placeholder"
  lints 1 "an unclosed fence" "$fx/unclosed.md" "never closed"
  lints 1 "the unfilled short prompt" "$fx/short.md" "placeholder left in"
  for i in braces your insert angle tbd; do
    lints 1 "a placeholder in another style ($i)" "$fx/$i.md" "placeholder left in"
  done
  lints 0 "text that looks like a placeholder" "$fx/lookalikes.md"
  lints 1 "three styles of placeholder" "$fx/styles.md" "styles.md:2: FAIL placeholder left in"
  lints 1 "an empty done block" "$fx/done-block.md" "nothing says when it is done"
  lints 1 "an empty \"Done when\" line" "$fx/done-line.md" "nothing says when it is done"
  lints 0 "done conditions on the next lines" "$fx/done-list.md"
  lints 1 "a persona, an endless loop and an empty done block" "$fx/persona.md" "nothing says when it is done"
  lints 0 "\"do not edit\" and \"then fix and push\"" "$fx/clash.md" "WARN possible contradiction"
  lints 0 "a read-only task that installs" "$fx/clash-read-only.md" "WARN possible contradiction"
  lints_without "bans that leave room for the order" "$fx/no-clash.md" "contradiction"
  lints 0 "a prompt of 61 lines" "$fx/long.md" "WARN long prompt"
  lints_without "a long unattended prompt" "$fx/long-run.md" "long prompt"
  lints_without "a prompt of 60 lines" "$fx/sixty.md" "long prompt"
  lints 0 "any prompt" "$fx/clean.md" "lint checks form only"
  lints 1 "the skeleton sample 02" samples/02-code-review.md "unfilled placeholder"
  lints 0 "a clean prompt" "$fx/clean.md"
  lints 0 "a clean saved file" "$fx/saved file.md"
  lints 0 "sample 00" samples/00-before-after.md

  # Each smell the linter checks fires on its own "Looks like" example. The four about loops and
  # questions are close to each other, so there only the right one may fire.
  for i in 1 2 7 11 19 20 22 30 33; do
    grep "^| $i |" prompt-smells.md | awk -F'|' 'NR == 1 { print $4 }' > "$fx/smell.md"
    lints 0 "the example of smell $i" "$fx/smell.md" "smell $i"
    case "$i" in 19|20|30|33)
      got=$(printf '%s\n' "$lint_out" | grep -oE 'WARN smell (19|20|30|33) ' | grep -oE '[0-9]+' | sort -u | tr '\n' ' ')
      [ "$got" = "$i " ] || bad "lint-prompt.sh calls the example of smell $i smell $got" ;;
    esac
  done
fi

# 16. SHORT
# Each filled prompt goes in $tmp/filled in a fence of its own, so a fence inside it stays part of it.
mkdir "$tmp/filled" || exit 1
# filled NAME WHAT FILE — FILE holds one filled short prompt.
filled() {
  local size
  size=$(lines_in "$3")
  [ "$size" -gt 0 ] || { bad "$2 has no prompt in a code fence"; return; }
  [ "$size" -le 20 ] || bad "$2 has $size lines; the limit is 20"
  { echo '``````````'; cat "$3"; echo '``````````'; } > "$tmp/filled/$1"
  printf '%s\t%s\n' "$1" "$2" >> "$tmp/filled.names"
}
: > "$tmp/filled.names"
for f in "$tmp"/short/*.md; do
  b=$(basename "$f"); what="the short version in samples/$b"
  got=$(fence_count "samples/$b" "## Short version")
  [ "$got" -eq 1 ] || { bad "$what has $got code fences, not 1"; [ "$got" -gt 0 ] || continue; }
  hits=$(grep -nE '(^|[^A-Za-z])(TODO|TBD|FIXME)([^A-Za-z]|$)|[{][{]|[}][}]' "$f")
  [ -z "$hits" ] || bad "$what has a marker left in: line $hits"
  filled "$b" "$what" "$f"
done
got=$(fence_count prompt-template.md "## 1. The short prompt")
[ "$got" -eq 2 ] || bad "prompt-template.md section 1 has $got code fences, not 2: the short prompt and a filled example"
fenced prompt-template.md "## 1. The short prompt" 1 > "$tmp/skeleton"
size=$(lines_in "$tmp/skeleton")
[ "$size" -gt 0 ] || bad "prompt-template.md section 1 has no short prompt"
[ "$size" -le 20 ] || bad "the short prompt in prompt-template.md has $size lines; the limit is 20"
fenced prompt-template.md "## 1. The short prompt" 2 > "$tmp/example"
filled template.md "the filled example in prompt-template.md" "$tmp/example"
fenced README.md "## What a difference looks like" 2 > "$tmp/example"
filled readme.md "the short prompt in README.md" "$tmp/example"
# The skill's example is a fence that holds a request, a prompt in a fence of its own, and a note.
fenced skills/prompt-builder/SKILL.md "### Example" 1 > "$tmp/outer"
fenced "$tmp/outer" "" 1 > "$tmp/example"
filled skill.md "the example in skills/prompt-builder/SKILL.md" "$tmp/example"
if [ "$linter_parses" = yes ]; then
  out=$("${BASH:-bash}" scripts/lint-prompt.sh "$tmp"/filled/*.md 2>&1); got=$?
  if [ "$got" -ne 0 ]; then
    hits=$(printf '%s\n' "$out" | grep -F ' FAIL ')
    [ -n "$hits" ] || bad "lint-prompt.sh exits $got on the filled prompts: $out"
    while IFS='	' read -r b what; do
      while IFS= read -r line; do
        case "$line" in "$tmp/filled/$b:"*) bad "$what fails lint-prompt.sh: ${line#*FAIL }" ;; esac
      done <<EOF
$hits
EOF
    done < "$tmp/filled.names"
  fi
fi

# 17. LINKS (outside fences and inline code)
# Prints "file:line<TAB>link<TAB>file it leads to<TAB>problem" for each relative link. An anchor is the
# heading in lower case, without punctuation, with "-" for each space, and "-1" on a repeat. Headings
# here have no accented letters, so every byte outside ASCII counts as punctuation.
set --
for f in *.md samples/*.md skills/*/*.md; do [ ! -f "$f" ] || set -- "$@" "$f"; done
awk "$FENCE"'
  function normal(p,   n, i, part, k, out, r) {
    n = split(p, part, "/"); k = 0
    for (i = 1; i <= n; i++) {
      if (part[i] == "" || part[i] == ".") continue
      if (part[i] == ".." && k > 0 && out[k] != "..") k--
      else out[++k] = part[i]
    }
    r = ""
    for (i = 1; i <= k; i++) r = r (i > 1 ? "/" : "") out[i]
    return r == "" ? "." : r
  }
  function link(t) {
    sub(/^[ \t]+/, "", t); sub(/[ \t].*$/, "", t); gsub(/^<|>$/, "", t)
    if (t == "" || t ~ /^[A-Za-z][A-Za-z0-9+.-]*:/ || t ~ /^\/\//) return
    links++; url[links] = t; where[links] = FILENAME ":" FNR; from[links] = FILENAME
  }
  FNR == 1 { infence = 0; read[FILENAME] = 1 }
  fence($0) || infence { next }
  /^#+ / {
    s = $0; sub(/^#+ +/, "", s); sub(/ +#* *$/, "", s); gsub(/\]\([^)]*\)/, "", s)
    s = tolower(s); gsub(/[^a-z0-9 _-]/, "", s); gsub(/ /, "-", s)
    key = FILENAME "#" s
    if (key in seen) anchor[key "-" seen[key]] = 1; else anchor[key] = 1
    seen[key]++
  }
  {
    s = $0; gsub(/`[^`]*`/, "", s)
    if (match(s, /^ *\[[^]]+\]: */)) { link(substr(s, RLENGTH + 1)); next }
    while (match(s, /\]\([^)]*\)/)) { link(substr(s, RSTART + 2, RLENGTH - 3)); s = substr(s, RSTART + RLENGTH) }
  }
  END {
    for (i = 1; i <= links; i++) {
      p = url[i]; a = ""
      if (at = index(p, "#")) { a = substr(p, at + 1); p = substr(p, 1, at - 1) }
      if (p == "") p = from[i]
      else if (p ~ /^\//) p = normal(p)
      else { d = from[i]; if (!sub(/\/[^\/]*$/, "", d)) d = "."; p = normal(d "/" p) }
      print where[i] "\t" url[i] "\t" p "\t" ((a != "" && (p in read) && !((p "#" a) in anchor)) ? "no heading for #" a " in " p : "")
    }
  }' "$@" > "$tmp/links" || bad "can't read the links"
while IFS='	' read -r at url p problem; do
  if [ ! -e "$p" ]; then
    [ "$p" = docs-results.md ] || bad "broken link at $at: $url leads to $p, not in the library"
  elif [ -n "$problem" ]; then
    bad "broken link at $at: $url has $problem"
  fi
done < "$tmp/links"

# 18. PLUGIN
if python3 -I -c 'import json' > /dev/null 2>&1; then
  out=$(python3 -I - 2>&1 <<'EOF'
import json, os

def read(path):
    try:
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
    except ValueError as e:
        print(f"{path} is not valid JSON: {e}")
        return None
    if not isinstance(data, dict):
        print(f"{path} is not a JSON object")
        return None
    return data

folder = ".claude-plugin"
plugin = read(f"{folder}/plugin.json")
market = read(f"{folder}/marketplace.json")
if plugin is not None:
    for key in ("name", "version"):
        if not (isinstance(plugin.get(key), str) and plugin[key].strip()):
            print(f"{folder}/plugin.json has no {key}")
if plugin is not None and market is not None:
    name = plugin.get("name")
    entries = market.get("plugins")
    entries = [e for e in entries if isinstance(e, dict)] if isinstance(entries, list) else []
    entry = next((e for e in entries if e.get("name") == name), None)
    if entry is None:
        names = ", ".join(str(e.get("name")) for e in entries) or "none"
        print(f"{folder}/marketplace.json names the plugin '{names}'; plugin.json names it '{name}'")
    else:
        source = entry.get("source")
        if not isinstance(source, str) or not os.path.isdir(source):
            print(f"{folder}/marketplace.json has source '{source}', which is not a folder here")
        elif not os.path.isfile(os.path.join(source, folder, "plugin.json")):
            print(f"{folder}/marketplace.json has source '{source}', which has no {folder}/plugin.json")
    command = f"claude plugin install {name}@{market.get('name')}"
    for doc in ("README.md", "skills/prompt-builder/README.md"):
        if os.path.isfile(doc):
            with open(doc, encoding="utf-8") as f:
                if command not in f.read().splitlines():
                    print(f"{doc} doesn't have the install command '{command}'")
EOF
)
  got=$?
  if [ -n "$out" ]; then
    while IFS= read -r line; do bad "$line"; done <<EOF
$out
EOF
  elif [ "$got" -ne 0 ]; then
    bad "the plugin check stopped with exit code $got"
  fi
else
  echo "NOTE: no working python3, so the plugin files in .claude-plugin/ were not checked"
fi

if [ "$fail" -eq 0 ]; then echo "ALL CHECKS PASS"; else echo "CHECKS FAILED"; exit 1; fi
