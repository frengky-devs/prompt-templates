# Sample 23 — Course-Correct a Running Session

- **Shape:** "change what a session that's already running is doing, without starting it over"
- **Core blocks:** B2 B3 B8 B13 B14 B21
- **Often add:** B5 Grounding · B19 Checkpoints · B22 Priorities · B29 Autonomy
- **Examples:** new facts arrived mid-run; a decision changed; add or cut a stage; narrow the
  scope; pull a drifting run back; answer the questions it parked under "Waiting on you".

**The failure mode this shape always has:** the message is read as a new task, so the session drops
its plan and starts again. Or it's followed for an hour and then lost when the context is compacted.
Or it quietly contradicts a decision the run already logged, and nobody finds out which one won.
The fix: **say only what changes, and name what doesn't; say where each change applies from; say
which wins where the message and the prompt disagree; and have the session write the changes into
its progress file before it acts on them.**

This is a message, not a prompt: paste it into the running session as its next message. B1
Context is left out on purpose, because the session already has it. Add only context that changed.
If the message grows longer than the prompt it amends, it's a new prompt. Stop the session, and
write the next one instead (the prompt-builder skill's Continue mode).

---

## Short version

A session is moving a product's docs from Sphinx to MkDocs, and two new facts arrive after 14 pages.

```
New context for this run: old page addresses must keep working, and API v1 is out. Read all of it before
your next edit. It changes the two items below and nothing else.

1. Add a redirect to `docs/_redirects` for every page you move.
   Why: the help buttons inside the product link to the old addresses.
   Applies from: finished work too. Add redirects for the 14 pages you already moved.
2. Do not move the "API v1" section.
   Why: v1 shuts down next month, and its pages go with it.
   Applies from: your next edit.

Unchanged: the branch `docs-move`, one commit per section, and no edits to the wording of a page.
This message wins over your prompt for items 1 and 2 only. Everywhere else, your prompt wins.

Before your next edit, write both changes into `notes/docs-move.md` under Decisions, dated 2026-09-14.
Then tell me in 5 lines at most what the plan gained and lost, and carry on. Do not start over.
This ends with both changes in the notes file, the plan updated, and the run going on.
Done when your original done line holds, and `python scripts/check_redirects.py` finds no old address
without a redirect, apart from the API v1 pages.
If you are blocked on one change, make the other. List what you skipped and why.
```

Swap the changes, each with its reason and where it applies from, then the unchanged list, the progress file
and the added check.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
New context for this run. Read all of it before your next <<edit | step>>.
It changes the items below and nothing else. The rest of your prompt, your plan, and your logged
decisions still stand.
This ends with the changes written into <<progress file>>, your plan updated, and the run going on.

<changes>
1. <<REQUIRED: one change: a new fact, a changed decision, a scope line, a stage added or cut>>
   Why: <<one clause, so you can apply it to cases this doesn't list>>
   Applies from: <<pick one: your next edit | the next stage | finished work too: redo <<items>>>>
2. <<...>>
</changes>

<unchanged>
Still true, even where a change above seems to touch it: <<the boundary, the branch, the
non-goals, the done line — name the ones a reader could think have changed>>.
</unchanged>

<precedence>
Where this message and your prompt disagree, this message wins for items 1-<<N>> only. Everywhere
else, the prompt wins.
If a change contradicts a decision in your log, the change wins. Log the reversal, with this
message as its evidence.
If a change contradicts what you verified in the code, don't pick one quietly. The code wins for
what is true today. <<pick one: Report the conflict and carry on | Stop and tell me>>.
</precedence>

<apply>
Before your next edit:
  1. Write each change into <<progress file>> under Decisions, with "new context, <<YYYY-MM-DD>>"
     as its evidence. That way it survives a context compaction.
  2. Re-plan. Report what the plan gained, lost, or reordered, in <<5>> lines at most, then carry
     on without waiting. <<optional: Stop and wait instead, when the plan changed so much that I
     should see it first.>>
  3. Finished work that a change breaks goes under Next as rework. Don't leave it quietly.
</apply>

<done>
This adds to your done line. It doesn't replace it:
- [ ] Every change 1-<<N>> is in <<progress file>>'s Decisions, with its date
- [ ] The plan's changes were reported
- [ ] <<a done line for the change itself, e.g. Stage 5's verify command passes>>
</done>

<rules>
Don't start over. Don't redo finished work unless a change says so.
Don't widen a change: "rename X" doesn't allow tidying Y while you're there.
If a change is unclear, take the reading that changes less, mark it ASSUMED, and carry on.
</rules>
```
