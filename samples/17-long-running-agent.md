# Sample 17 — Long-Running / Unattended / Orchestrated Work

- **Shape:** "work through a big job without me watching every step"
- **Core blocks:** B1 B2 B3 B8 B11 B12 B13 B21 B29
- **Often add:** B17 Environment · B19 Checkpoints · B22 Priorities · B30 Improvement passes
- **Examples:** migrate 80 screens to a new component, add tests across a module, fix every lint
  violation in a repo, apply a codemod, work through a backlog of small tickets, execute a plan made
  with sample 06, fan out work to subagents.

**The failure mode this shape always has:** drift and silent partial completion. Over hours the goal
blurs, context gets compacted and decisions are lost, a worker reports "done" on something that
doesn't build, tests get skipped to go green, and the final summary says "all done" when a third
of it wasn't.
There's a second failure, and it runs the other way: the run stops to ask at every fork, or
settles the forks by guessing and doesn't say so.
The fix: **a plan written down first, one verified unit at a time, a progress file updated after
every unit, disjoint file scopes for parallel workers, a way to decide alone that is grounded in
evidence and logged, a closed list of reasons to stop, and a handoff written before stopping.**
B21 and B29 are core blocks here because their triggers are this shape's definition.
Before you leave it running, allow the commands it needs. A permission prompt is a stop that no
line in the prompt can overrule (B29).

---

## Short version

An overnight run removes an archived Go dependency from 64 packages.

```
Replace `pkg/errors` with the standard library in 64 packages — one commit per package

Context: `github.com/pkg/errors` is archived. `internal/auth` is already converted, so copy its pattern.
Leave `internal/crash` alone, because it prints the stack traces that only `pkg/errors` records.
This runs overnight. I will read only `notes/stdlib-errors.md` in the morning.

Task: Create the branch `stdlib-errors` from `main`. List the 64 packages in the notes file. For each one:
convert it, run its tests, commit, and update its line in the notes. Do not ask between packages.
This ends in commits on `stdlib-errors` and a notes file with a status for every package.

Do not push, because every push starts a release build.
Do not skip or loosen a test, because the tests are the proof that callers still match wrapped errors.
Settle open points from the code. Log each decision with its file:line, or mark it ASSUMED.
If a package fails its tests three times, revert it, mark it BLOCKED, and go on.
Stop early only if the build breaks outside your changes, or a fix needs a file outside these packages.

Done when `go build ./...` and `go test ./...` pass at the branch tip, and
`grep -rl 'github.com/pkg/errors' --include='*.go' .` lists only `internal/crash` and BLOCKED packages.
Before you stop for any reason, write the next step and what it waits for in the notes file.
```

Swap the change, the example to copy, the exception, the notes file, and the search that proves nothing is
left.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Autonomous task: <<REQUIRED: the goal, in one line>>.
This ends when every line in <done> is true, or a stop condition in <autonomy> is hit, with the
progress file and handoff written either way.

<context>
Repo(s): <<REQUIRED>>
Branch: create <<name>> from <<base>>. Never commit to <<main | develop>>.
Why: <<the outcome this serves>>
Size: <<N files | N modules | N items in the queue>>
Budget: <<runs unattended for ~N hours | at most N items per session>>
Prior progress: <<path to the progress file, or "none — first run">>
Me: <<REQUIRED: role>>. I'll review from the handoff, not the transcript.
</context>

<task>
Work through <<the queue | the plan at <<path>>>> until it's done or a stop condition triggers.
Allowed: edit files under <<paths>>, run builds and tests, commit to the task branch.
Not allowed: push, open PRs, merge, touch other branches, change CI config, delete files outside
scope, or touch any <<staging / production>> environment.
</task>

<plan>
Before starting, write the plan into <<progress file>>: the ordered work items, each with its verify
command. For a queue, one item per line.
Then loop: take one item → do it → run its verify command → commit (the message names the item) →
update the progress file → next item. Don't ask between items.
</plan>

<parallelism>
<<pick one: Single-threaded. | You may delegate independent items to subagents.>>
If delegating: give each worker exactly one item, an explicit file scope that doesn't overlap with
any concurrent worker's, its verify command, and the rules in this prompt.
Review each result by running its verify command yourself. A worker saying "done" is not evidence.
</parallelism>

<autonomy>
Don't stop to ask me. Settle each open point with the first rung that works:
  1. Look it up in the code, tests, docs, or git history. Cite it.
  2. Follow what the codebase already does. Cite the example.
  3. Take the choice that's cheapest to undo. Mark it ASSUMED.
  4. Park it: finish every item that doesn't depend on it, then list it under "Waiting on you".
Never fill a gap with a path, command, flag, version, or API that merely sounds right.
If an item fails verification <<3>> times, mark it BLOCKED, revert its changes, and carry on. If
you're blocked on one item, finish every other item in full.
Every decision made without me goes in the progress file's decision log:
  | # | Decision | Options | Picked | Evidence (file:line / command) or ASSUMED | Undo by |

Stop before the done line only when:
- the next step is irreversible or outward-facing: push, publish, send, deploy, delete, migrate
- a fix would need files outside the allowed scope
- the plan turns out to be wrong and the approach can't work. Report it; don't improvise a new plan
- one BLOCKED item blocks all the rest
- the environment is broken (the build won't configure, no network, an expired login): retry once, in
  case it was a passing fault, then stop, with no workarounds
<<optional, keep only the ones this task can hit:
- <<N>> items are BLOCKED
- the budget in <context> is used up
- tests that passed before your changes start failing, and you can't attribute the failure
- it needs secrets, credentials, personal data, or money
- two authoritative sources disagree on something the rest depends on, and nothing says which wins
- any assumption you could make would leave the output useless or unsafe>>
Not reasons to stop: naming, style, an ambiguity the code settles, the end of a phase.
Do the smallest item first, all the way to its commit, so a broken setup shows in minutes.
On any stop, write the handoff, then <<pick one: send a push notification with the status and the
progress file's path | nothing>>.
</autonomy>

<continuity>
<<progress file>> is the source of truth. If it already exists, read it, then re-run its last
verify command and read `git log` since its last commit. Where they disagree, the repo wins.
Update it after every item:
  Status · Done (with verify output) · Now · Next · Decisions · Waiting on you · Gotchas · Noticed
  (out-of-scope issues seen but not touched)
If you're about to run out of context or budget, write the handoff first, then stop.
The handoff names the next step and <<pick one: writes the next prompt to <<path>> | names the
sample and input files it should use>>.
A fresh session must be able to resume from the progress file alone.
</continuity>

<<optional — keep to spend leftover budget on known weak spots:
<improve>
After <done> passes, up to <<2>> passes. Each one takes a weakness with evidence (a failing edge
case, a DONE WITH CAVEATS item, a measurement), makes one change inside scope, runs the whole done
check again, and keeps the change or reverts it. Log each pass. Stop at the budget, or when no
weakness has evidence.
</improve>>>

<output>
At the end, or at a stop:
1. Status: done | stopped, and which stop condition.
2. | Item | Status | Commit | Verified by |
   Status is one of: DONE | DONE WITH CAVEATS | PARTIAL | BLOCKED | NOT STARTED
3. Not covered: skipped, parked, or BLOCKED items, each with why, what you tried, and what I'd need.
4. The decision log, so I can review what you decided alone. ASSUMED rows first.
5. Waiting on you: each question with the default you went ahead with.
6. Where to start reviewing, and why.
</output>

<done>
Deliverable
- [ ] Every item in the plan has a status, and every DONE item has its commit
Evidence
- [ ] Every DONE item has its verify output in the progress file, from after its last change
- [ ] <<full suite command>> passes at the branch tip. Show its last 20 lines
Scope held
- [ ] Nothing committed outside the task branch; `git diff --stat <<base>>..` shows only <<paths>>
- [ ] No tests disabled, skipped, or loosened. The test count is not lower than at the start
Left clean
- [ ] `git status --short` is empty; no debug output or TODOs of yours left
Honest record
- [ ] Every decision made alone is in the decision log, with evidence or marked ASSUMED
Handoff
- [ ] The progress file's Now and Next let a fresh session start without this conversation
</done>

<rules>
Never mark an item done without running its verify command.
Never widen scope to fix something nearby. Log it under "Noticed" instead.
Don't disable, skip, or loosen tests to make verification pass.
If instructions conflict: boundary > verification > scope > speed.
</rules>
```
