# Sample 08 — Refactor Plan / Scope a cleanup (no edits)

This prompt produces a plan and forbids edits. To carry the plan out, use sample 04 (Build), one
stage at a time.

- **Shape:** "bound this change to existing code"
- **Core blocks:** B1 B2 B3 B4 B5 B6 B7 B8 B12 B13
- **Often add:** B19 Checkpoints · B21 Continuity
- **Examples:** extract a module, remove dead code, kill a deprecated API, reduce duplication,
  tech-debt paydown, dependency removal.

**The failure mode this shape always has:** unbounded blast radius. You ask to clean up one
thing and get a 200-file diff that also renames things, reformats, and "improves" adjacent
code — unreviewable, and impossible to bisect later.
The fix is: **behavior-preservation as a hard rule**, plus an explicit blast-radius budget.

---

## Short version

Three copied CSV exporters in a Rails app, planned as one.

```
Plan the merge of the three CSV exporters in `app/exports/` into one — staged plan, no edits.

Context: `MembersExport`, `VisitsExport`, and `LoansExport` were copied from each other. Every fix
has to be made three times, and two fixes last quarter missed one of the three. Only
`MembersExport` has tests. Partner libraries load these files with their own scripts, so headers,
column order, and line endings must stay the same. I prefer small reviews over a complete cleanup.

Task: Count the callers. Then plan the merge in stages of at most 10 files each. Behavior must not
change. List any bug you find separately. This ends in a plan, not a diff.
Do not edit any files, because two open branches touch `app/exports/` and I pick when to start.

Done when stage 1 adds tests for the two untested exporters, every stage names a verify command and
a revert step, every count shows its command, and `git status --short` matches the start.
If the merge is not worth its risk, say so first.
If you are blocked on one part, finish the rest and list what you skipped and why.
```

Swap the title, the cost in the context, what counts as behavior, and the file budget.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Scope the refactor: <<REQUIRED: what to clean up, in one line>>.

<context>
Project: <<REQUIRED>>
Stack: <<optional: only what the repo's own files don't say>>
The problem it causes today: <<REQUIRED: the concrete cost — "every new screen copies 40
  lines" / "3 bugs last quarter traced here" / "blocks the framework upgrade".
  If you can't name a cost, don't refactor it.>>

Test coverage here: <<REQUIRED: good | thin | none — this decides whether it's safe at all>>
Who else touches this: <<optional: other teams, open PRs that would conflict>>
Freeze windows / release timing: <<optional>>

What I'm optimizing for: <<REQUIRED: e.g. reviewability over completeness>>
Me: <<role>>.
</context>

<task>
Produce a scoped refactor plan. This ends in a plan, not a diff.
Do not edit any files, because <<reason, e.g. I pick which stages go ahead>>.

Hard rule: behavior must not change. If a cleanup would alter observable behavior — even to
fix a bug you find — that's a SEPARATE change. List it, don't fold it in.
</task>

<phases>
Phase 0 — Establish the safety net
  What tests exist for the current behavior? Run them and report the actual result.
  If coverage is thin or absent, say so — and make "add characterization tests" stage 1.
  A refactor without a safety net is a rewrite with extra confidence.

Phase 1 — Map the blast radius
  Count, don't estimate: call sites, files, modules, public API surface, consumers outside
  this repo. Include the ones that are easy to miss — reflection, generated code, string keys,
  serialized names, DI graphs, tests, docs, other repos.
  Output a number. If it's over <<REQUIRED: total budget, e.g. 30 files>>, stop and propose
  a narrower cut instead of proceeding.

Phase 2 — Stage it
  Each stage: independently mergeable, behavior-preserving, revertable, verifiable.
  Order so that the riskiest stage comes AFTER the safety net and is as small as possible.

Phase 3 — Adversarial pass (once, then stop)
  Where could this silently change behavior? Look specifically at: default arguments,
  null/optional handling, ordering, equality and hashing, lazy vs eager evaluation,
  thread/dispatcher, exception types, serialization names, and anything reflective.
  These are where "pure refactors" actually break.
</phases>

<judgment>
Tie-breaker: reviewability beats completeness. Three mergeable PRs beat one perfect one.
Prefer a mechanical change a reviewer can skim over a clever one they must study.
If the honest answer is "delete this instead of refactoring it" or "leave it alone, the cost
doesn't justify the risk" — say that. Not refactoring is a valid recommendation.
</judgment>

<output>
1. Verdict — do it | do a narrower version | don't do it. One line of why, up front.
2. Real blast radius — counted numbers from Phase 1, including the easy-to-miss ones.
3. Safety net status — what covers this today, what needs writing first.
4. | # | Stage | Files | What changes | Behavior-preserving? | Verify with | Revert by |
   Behavior-preserving must be "yes" for every stage. Anything else belongs in section 5.
5. Behavior changes found but NOT included — bugs, dead code, and wrong defaults you spotted.
   Separate list, separate PRs. | What | File:line | Why it's separate |
6. Silent-breakage risks — Phase 3 output, with the check for each.
7. Effort — per stage, and total. Compare it against the cost in my context block: is this
   worth it? Say so plainly.
8. Not covered — anything you couldn't map, with the command to map it.
</output>

<done>
Deliverable
- [ ] Every row of the stage table is behavior-preserving, and names a verify command and a revert step
- [ ] Every behavior change found is a row in section 5, and none is in the stage table
- [ ] `git status --short`, run last, matches the start
Evidence
- [ ] Every number in section 2 was counted, not estimated: show each count command and its last lines
- [ ] Section 3 shows the last lines of the Phase 0 test run, or says that no tests exist
Honest record
- [ ] What you couldn't map or check is marked undetermined in section 8, with the command to run
</done>

<rules>
Don't fold a bug fix into a refactor. Ever. List it separately.
Don't reformat, rename, or reorganize anything outside the stated scope.
Don't refactor toward a future requirement that doesn't exist yet.
Don't propose a stage that touches more than <<REQUIRED: per-stage budget, e.g. 10>> files — split it.
If you're blocked on one part, finish every other part in full. List the blocked one in
section 8, with why, what you tried, and the command or access I'd need.
</rules>
```
