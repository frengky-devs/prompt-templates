# Sample 03 — Debug / Diagnose

- **Shape:** "find why this broke"
- **Core blocks:** B1 B2 B3 B4 B5 B7 B8 B9 B12 B13
- **Often add:** B17 Environment · B19 Checkpoints · B24 Recency
- **Examples:** crash, flaky test, a prod incident once it's mitigated (still live? use sample 12), perf regression, works-locally-fails-in-CI.

**The failure mode this shape always has:** jumping to a plausible cause and "fixing" it
without reproducing. You get a confident patch for a bug that was never the bug.
The fix is: **reproduce before theorizing**, and rank hypotheses instead of committing to one.

---

## Short version

A nightly Python import that sometimes leaves duplicate rows.

```
Diagnose the duplicate rows left by the nightly catalogue import — root cause.

Context: `jobs/import_catalogue.py` loads a supplier file into the `books` table. Since 4 March,
about one night in five leaves 200 to 900 duplicate ISBNs, always from the last chunk of the file.
The weekly full import runs the same code and has never left one. Already ruled out: repeated
lines in the supplier file, and two copies of the job running at once.

Task: Reproduce the bug on the local test database. Then find the mechanism that explains both the
bad nights and the clean weekly runs. This ends in a diagnosis with a proposed fix, not applied.
Do not change code, config, or shared data, because the fix gets its own review. One exception:
you may add temporary logging and a failing test that reproduces the bug. Remove both before you
finish, and put the test's code in the report. Keep scratch files outside the project, or delete them.

Cite file:line or command output for every claim; label what you inferred.
Say which other causes you ruled out, and how.
Done when the report shows the reproduction's output, or says "could not reproduce" and what is
missing, and `git status --short` matches the start.
If you are blocked on one part, finish the rest and list what you skipped and why.
```

Swap the title, the context, and where to reproduce; keep the rule on temporary work and the done line.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Diagnose <<REQUIRED: the symptom, precisely — not "it's broken">> — root cause.

<context>
Project: <<REQUIRED>>
Stack: <<optional: only what the repo's own files don't say — above all, a deployed version that
  differs from the lockfile>>

Symptom: <<REQUIRED: exact observable behavior. Error text verbatim, not paraphrased.>>
Where it happens: <<REQUIRED: device/OS/env/browser/region; which build; debug or release>>
Where it does NOT happen: <<REQUIRED if known — this is often the whole answer>>
Frequency: <<always | ~N% | only under load | only after N minutes | once, unreproduced>>
First seen: <<date/build>>. Last known good: <<date/build>>.
What changed around then: <<optional: deploys, dependency bumps, config, traffic, data volume>>

Already ruled out: <<REQUIRED if you've tried things — otherwise you'll get those suggestions
  back as the answer>>

Me: <<role>>. Skip framework basics.
</context>

<task>
Find the root cause. Don't fix it yet.
This ends in a diagnosis with evidence, and a proposed fix I can review before it's applied.
Do not change code or config, commit, or restart anything, because the fix gets its own review.
One exception: you may add temporary logging and a failing test that reproduces the bug. Remove both
before you finish, and put the test's code in section 1. Keep scratch files outside the project, or
delete them.
</task>

<phases>
Phase 1 — Reproduce before theorizing
  State the minimal reproduction, or say plainly that you can't reproduce it and what you'd
  need to. Do not proceed to a cause you haven't observed evidence for.
  If reproduction isn't possible here, say so and work from artifacts only — logs, stack
  traces, diffs, metrics — and mark everything downstream as PLAUSIBLE, not CONFIRMED.

Phase 2 — Localize
  Narrow to the smallest region of code, config, or infra that can produce this symptom.
  Show the narrowing: what you eliminated and the evidence that eliminated it.

Phase 3 — Hypotheses, ranked
  List every cause consistent with the evidence, most likely first.
  For each: the mechanism (how it produces exactly this symptom), the evidence for, the
  evidence against, and the single cheapest check that would confirm or kill it.
  Do not collapse to one hypothesis until a check has actually eliminated the others.

Phase 4 — Adversarial pass (once, then stop)
  For your top hypothesis: what does it fail to explain? If it can't explain the
  "where it does NOT happen" line above, it's wrong. Say so and fall back to the next one.
</phases>

<evidence>
Cite `file:line`, log lines with timestamps, or command output for every claim.
Distinguish what you OBSERVED from what you INFERRED — label each.
If you're recalling how a library behaves rather than reading its source, label it
(recalled, unverified); version differences are usually the bug in this shape of problem.
If something is undetermined, say so and give me the exact command to determine it.
</evidence>

<output>
1. Reproduction — the minimal case, or "could not reproduce" + what's needed. Include the failing
   test's code if you wrote one.
2. Root cause — one paragraph. Mechanism, not just location.
3. | Rank | Hypothesis | Mechanism | Evidence for | Evidence against | Cheapest check |
4. Proposed fix — the change, why it addresses the mechanism, and its blast radius.
5. Why it wasn't caught — the missing test, alert, or type. One line.
6. Confidence — CONFIRMED (mechanism traced end to end) or PLAUSIBLE, and what would change
   your mind.
7. Open questions — batched, each with your default assumption.
8. Not covered — what you couldn't reach, one line each.
</output>

<done>
Deliverable
- [ ] Section 2's cause explains the symptom AND each "where it does NOT happen" entry, one line each
- [ ] The fix is written in section 4, not applied, and all temporary work is gone:
      `git status --short`, run last, matches the start
Evidence
- [ ] Every claim cites `file:line`, a log line, or command output, or is labeled as inferred
- [ ] The reproduction's last lines are shown, or section 1 says "could not reproduce" + what's needed
Honest record
- [ ] Section 6 says CONFIRMED or PLAUSIBLE. What you couldn't check is marked undetermined, with the
      command to check it
</done>

<rules>
Don't propose a fix before Phase 3. A patch for an unreproduced bug is a guess with a diff.
Don't say "likely" without the mechanism. "Likely a race condition" is not a diagnosis.
Don't suggest things I listed as already ruled out.
If you're blocked on one part, finish every other part in full. List the blocked one in
section 8, with why, what you tried, and the command or access I'd need.
</rules>
```

The fix is a second prompt: use sample 04, with section 4 of this report as its input.
