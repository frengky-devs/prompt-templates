# Sample 04 — Build / Implement

- **Shape:** "write this new thing"
- **Core blocks:** B1 B2 B3 B4 B6 B8 B10 B12 B13
- **Often add:** B19 Checkpoints · B20 Examples · B21 Continuity · B26 States & content · B29 Autonomy
- **Examples:** new feature, new endpoint, new component, new script, take-home project.

**The failure mode this shape always has:** silent scope drift — the model adds an
abstraction layer, a config system, and a dependency you didn't ask for. Plus a big-bang
delivery you can't verify until the end.
The fix is: **staged delivery with a verification per stage**, and an explicit non-goals list.

---

## Short version

A `--json` flag for a log-search command-line tool written in Rust.

```
Add `--json` output to `logsift search` — commits on `search-json`.

Context: People pipe `logsift search` into other tools and parse the coloured text. That broke
twice this year when the columns changed. `logsift stats` already has a `--json` flag in
`src/commands/stats.rs`; follow its shape. Some searches return millions of matches, so print each
match as it is found.

Task: Add `--json` to `search`. Print one JSON object per match, with `file`, `line`, `time`, and
`text`. Print nothing when there is no match. Test both cases, and a match that contains quotes.
This ends in commits on `search-json`.
Write only in `src/commands/` and `tests/`. Do not change the default text output, because scripts
depend on it. Do not add a crate or a general `--format` option, because `serde_json` is already
there and nobody needs a second format.

Done when `cargo test` and `cargo clippy -- -D warnings` pass after your last change,
`cargo run -q -- search --json error tests/fixtures/app.log | jq -e .file` exits 0, and the work is
committed: `git status --short` matches the start. Show the output.
If you are blocked on one part, finish the rest and list what you skipped and why.
```

Swap the title, the context, the behavior in the task, the paths, and the commands.

Keep one ending: commits, as above, or uncommitted work for review. For the second, end the title with
"uncommitted diff", write "This ends in an uncommitted diff, because I review it first", and
replace "the work is committed: …" in the done line with "`git status --short` adds only files in
`src/commands/` and `tests/`".

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Implement <<REQUIRED: the feature, in one line>>.

<context>
Project: <<REQUIRED>>
Stack: <<optional: only what the repo's own files don't say>>
Existing patterns to follow: <<REQUIRED: point at 1-2 files that show the house style.
  "Match the shape of `feature/profile/` " beats any style description.>>
Existing constraints: <<version pins, API compat, platforms, no-new-dependency rules>>

What I'm optimizing for: <<REQUIRED: e.g. shipping speed over generality>>
Budget: <<optional but powerful: ~N hours / must ship Friday — forces triage>>
Me: <<role>>.
</context>

<task>
<<REQUIRED: what to build, one line>>
This ends in <<pick one: commits on `<branch>`, one per stage | a PR, one commit per stage |
  uncommitted work in the tree, because I review it first. Do not commit>>.

Scope boundary: <<REQUIRED — pick one>>
  - Write code only inside <<paths>>. Don't touch anything else, because <<reason>>.
  - Propose the diff first; I'll say go before you write files.
</task>

<requirements>
Must do:
- <<REQUIRED: acceptance criteria, as behavior not implementation>>
- <<...>>

Non-goals — do NOT build these, even if they seem natural:
- <<REQUIRED: e.g. no config system, no plugin architecture, no caching layer,
  no new abstraction over the existing one, no migration of adjacent code>>

Dependencies: <<pick one: use only what's already in the manifest | you may add one, and
  justify it | anything mainstream is fine>>
</requirements>

<phases>
Build in stages. Each stage is independently verifiable.
Do not start stage N+1 before stage N's verification passes.

Stage 1 — <<the thinnest end-to-end slice that proves the approach works>>
  Verify: <<the exact command — `npm test -- path`, `pytest tests/unit`>>
Stage 2 — <<...>>
  Verify: <<...>>
Stage 3 — <<...>>
  Verify: <<...>>

Before stage 1: state the plan — files you'll create or modify, and the interface between
them. If my requirements are ambiguous or contradictory, say so now, not after you've built it.
</phases>

<judgment>
Tie-breaker: boring and obvious beats clever. Prefer the pattern already in this codebase over
the pattern you'd choose on a blank page, even if the existing one is worse — consistency is
worth more than local optimality here.

If a requirement is wrong, unbuildable, or would produce something bad, say so in two
sentences and then build it anyway under a stated assumption. Don't silently substitute your
own design.
</judgment>

<questions>
Do every part that doesn't depend on an answer first. Batch questions with the default
assumption you'd proceed on. Only stop if proceeding under any assumption would be unsafe or
make the work useless.
</questions>

<output>
Per stage: what you built, the verification command, and its actual output.
At the end:
1. What's done — against the acceptance criteria, checkbox per item.
2. What I should look at first in review, and why.
3. Assumptions you made.
4. What you did NOT build and why (scope, blocked, or you disagreed).
5. Known rough edges — what you'd fix with more time.
</output>

<done>
Deliverable
- [ ] Every "must do" item has a passing test named after it, or a stated reason it can't be tested
Evidence — run after your last change
- [ ] `<<build command>>` and `<<test command>>` pass. Show the last 20 lines of each
Scope held
- [ ] <<pick one, to match how this ends: `git diff --stat <base>..HEAD` | uncommitted:
      `git status --short`>> shows only <<paths>>. No non-goal was built
- [ ] No dependency added beyond what was allowed. No test skipped or loosened
Left clean
- [ ] No debug output, commented-out code, or TODOs of yours; `git status --short` <<pick one:
      matches the start | uncommitted: adds only the files of this work>>
Honest record
- [ ] Each "must do" item is DONE | DONE WITH CAVEATS | PARTIAL | BLOCKED, and each assumption is listed
"It compiles" is not "it works." Don't report passing on something you didn't run.
</done>

<rules>
Don't add abstraction for a second use case that doesn't exist yet.
Don't refactor adjacent code while you're in there. Note it instead.
Don't claim it works without running it.
If you're blocked on one stage, finish every stage that doesn't depend on it. List the blocked one
in section 4, with why, what you tried, and the command or access I'd need.
</rules>
```
