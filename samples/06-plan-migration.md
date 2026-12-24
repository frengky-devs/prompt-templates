# Sample 06 — Plan / Migration

- **Shape:** "stage this big change"
- **Core blocks:** B1 B2 B3 B4 B6 B8 B10 B11 B13
- **Often add:** B16 Audience · B19 Checkpoints · B21 Continuity
- **Examples:** framework upgrade, monolith split, DB migration, rename across a codebase,
  platform port, dependency major-version bump.

**The failure mode this shape always has:** a plan with no rollback and no independently
shippable steps — a 6-week branch that either lands or doesn't.
The fix is: **every stage must be independently shippable and independently revertable**, and
each needs a named verification.

---

## Short version

An internal admin site that has to leave Vue 2 before a fixed date.

```
Plan the migration of `admin-ui/` from Vue 2 to Vue 3 — staged plan.

Context: Our security team stops accepting Vue 2 on 30 September. Two developers have half their
time for this. We release every Tuesday and can't freeze features. Old and new pages can run side
by side, split by route. Known hard part: `src/plugins/legacy-grid` wraps a grid library that has
no Vue 3 version. I prefer a slower plan we can abandon at any stage over a faster one we can't.

Task: Count the components, plugins, and call sites that must change. Then cut the work into stages
that each ship alone and revert alone. This ends in a plan.
Do not edit files or install packages, because feature branches are open on most of these files.

Done when every stage names a verify command and a revert step, every count shows the command that
produced it, the plan names its point of no return, and `git status --short` matches the start.
If you are blocked on one part, finish the rest and list what you skipped and why.
```

Swap the title, the deadline, the team, the known hard part, and what to count; keep the done line.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Plan the migration: <<REQUIRED: from X to Y>>.

<context>
Project: <<REQUIRED>>
Current state: <<REQUIRED: what we run now, with versions>>
Target state: <<REQUIRED: with versions>>
Why now: <<REQUIRED: forcing function — EOL date, a blocking bug, a compliance deadline.
  "It's old" is not a reason and produces a plan nobody executes.>>

Size: <<REQUIRED: N files / N services / N call sites — count it in Phase 0 if unknown>>
Team: <<REQUIRED: how many people, how much of their time>>
Deadline: <<optional: hard or soft>>
Can we run both old and new in parallel? <<REQUIRED: yes | no — this decides the whole shape>>
Traffic/downtime tolerance: <<REQUIRED for anything live: zero | maintenance window | N min>>

Me: <<role>>.
</context>

<task>
Produce a staged execution plan. This ends in a plan I can hand to the team, not a diff.
Do not start the migration, install anything, or modify any files, because <<reason, e.g. the team
reviews the plan first>>.
</task>

<phases>
Phase 0 — Measure the real size
  Count the actual call sites, files, and consumers. Don't estimate — grep and report numbers.
  Find the things that look easy but aren't: generated code, reflection, string-based lookups,
  serialized state, public API consumed outside this repo, anything mirrored in another repo.
  Output: a factual scope number. If it's much bigger than I implied, say so before planning.

Phase 1 — Plan, from Phase 0's numbers
  Goal: stages that each ship alone, revert alone, and are verified by a command. A stage that
  only makes sense alongside the next one is not a stage.
  - Name the shim or adapter that lets old and new coexist, if coexistence is possible.
  - For each stage, say what breaks if it's half-deployed, what breaks for consumers who haven't
    upgraded, and which signal would show it.
  - If it genuinely can't be staged, say so and explain why. Then plan the big-bang with a
    rollback, rather than pretending it's incremental.
</phases>

<judgment>
Tie-breaker: prefer reversible over optimal. A slower plan that can be abandoned at any stage
beats a faster one that can't.
Prefer boring mechanical steps that a second engineer can execute from the doc, over clever
steps that need the author present.
If the honest recommendation is "don't migrate" or "rewrite instead of migrate", say that.
</judgment>

<output>
1. Real scope — the counted numbers from Phase 0, and what's bigger than expected.
2. Shape — incremental with a shim, parallel run, or big-bang. One line on why.
3. | # | Stage | What changes | Files/count | Verify with | Revert by | Ships alone? | Risk |
   Ships alone is yes/no. If no, merge it into the adjacent stage.
   Risk is one of: low | medium | high — <<one-line reason>>
4. Critical path — which stages block which. Call out what can run in parallel across people.
5. Point of no return — the first stage that can't be cheaply reverted, and what makes it so.
6. Pre-flight — what must exist before stage 1: tests, metrics, feature flag, backup, comms.
7. Rollback plan — per stage, and the global "abandon the whole migration" path.
8. Effort — per stage: trivial | hours | days | weeks. Total, and the biggest unknown.
9. Open questions — batched, with your default assumption per item.
10. Not covered — anything you couldn't scope, with the command I can run to scope it.
</output>

<done>
Deliverable
- [ ] Every row of the stage table has "Verify with" and "Revert by" filled in
- [ ] Section 5 names the stage that is the point of no return
- [ ] `git status --short`, run last, matches the start
Evidence
- [ ] Every number in section 1 was counted, not estimated: show each count command and its last lines
Honest record
- [ ] What you couldn't count or check is marked undetermined in section 10, with the command to run
</done>

<rules>
Don't produce a plan where stage 1 is "refactor everything."
Don't write a stage you can't verify — if there's no command, say what needs building first.
Don't hide the boring prerequisite work (test coverage, observability) inside a feature stage.
If you're blocked on one part, finish every other part in full. List the blocked one in
section 10, with why, what you tried, and the command or access I'd need.
</rules>
```
