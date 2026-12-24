# Sample 10 — Test Strategy / Write Tests

- **Shape:** "write tests, or plan what to test"
- **Core blocks:** B1 B2 B3 B4 B6 B8 B12 B13
- **Often add:** B17 Environment · B20 Examples
- **Examples:** unit tests for a module, characterization tests before a refactor, integration tests
  for an API, UI/screenshot tests, contract tests with the backend, a test plan for a release.

**The failure mode this shape always has:** tests that can't fail. You get mocks everywhere,
assertions that a mock got called, happy paths only, and a coverage number that goes up while
confidence doesn't. The tests restate the implementation, so they pass on buggy code and break on
harmless refactors.
The fix: **every test must name the bug it catches**, and a sample of them get **proven to fail**
against a deliberately broken version.

---

## Short version

A dbt model behind a public transport dashboard, before a rewrite.

```
Write unit tests for the dbt model `daily_ridership` — passing tests, ready to review.

Context: The model turns gate taps into trips per station per day for a public dashboard. It has
had two bugs: a trip across midnight counted twice, and a station with no taps disappeared instead
of showing 0. The model gets rewritten next week, so the tests must catch any change in its
results. Follow the style of `models/marts/_unit_tests.yml`.

Task: List what the model promises. Then write one test per promise in that file, the two old bugs
first. Give each test a description that names the bug it catches. This ends in passing tests,
uncommitted.
Do not change the model's SQL, because the rewrite happens on another branch. One temporary
exception: to prove a test can fail, put in a one-line bug, run the test, and revert the bug.

Done when `dbt test --select daily_ridership,test_type:unit` passes after your last change, the
tests for the two old bugs have each failed once on a planted bug, and `git status --short` lists
only `models/marts/_unit_tests.yml`. Show the output of each run.
If you are blocked on one part, finish the rest and list what you skipped and why.
```

Swap the title, the past bugs, the style file, and the test command; keep the exception.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
<<pick one: Write tests for | Design a test strategy for>> <<REQUIRED: target>>.

<context>
Project: <<REQUIRED>>
Stack & test tooling: <<optional: only what the repo's own files don't say>>
House style: <<REQUIRED: point at 1-2 existing test files to match>>
What worries me: <<REQUIRED: the specific risk — regressions in X, a race in Y, the contract with
  the backend, the upcoming refactor of Z>>
Current coverage: <<good | thin | none>> — <<how you know>>
Constraints: <<CI time budget | no network in tests | no real DB | how flaky tests are handled>>
Me: <<REQUIRED: role and level>>. Skip the test-framework basics.
</context>

<task>
<<Write the tests | Produce a prioritized test plan>>.
This ends in <<passing tests I can review | a plan with prioritized cases>>.

Write only under <<test source paths>>. Do not change production code, because <<reason>>. One
temporary exception: Phase 3 puts in a one-line bug, then reverts it and checks that it's gone.
If the code is untestable as it stands, name the missing seam (an injectable clock, scheduler, or
interface). Don't add it.
</task>

<phases>
Phase 0 — Behaviors, not functions
  Read the target and its callers. List what it *promises*: outputs, state changes, errors, events.
  One line per behavior.

Phase 1 — Case list, before any test code
  For each behavior, consider: happy path · boundaries (empty, one, many, max, off-by-one) ·
  invalid input · failure paths (network error, timeout, cancellation, partial response) ·
  state transitions · concurrency and lifecycle, where they apply.

  | Behavior | Case | Input / state | Expected | Level | Bug it catches |
  Level is one of: unit | integration | UI | contract | e2e
  "Bug it catches" is required. If you can't name one, drop the case.

Phase 2 — Write them (if writing), highest risk first. Match the house style.

Phase 3 — Prove they can fail (if writing; once)
  For the top <<5>> tests: introduce the one-line bug each is meant to catch, run it, confirm it
  fails, then revert it before the next one. Report the result. A test that can't fail is decoration.
  Confirm with `git diff` that production code is unchanged afterwards.
</phases>

<judgment>
Test behavior through the public surface, not the internals. Assert outcomes, not that a mock was
called — unless the call *is* the behavior (an analytics event, a sent request).
Prefer fakes for things we own and mocks for external boundaries.
Push each case down to the cheapest level that can still catch its bug.
Deterministic only: no sleeps, no real clock, no real network, no dependence on test order.
Inject time and scheduling.
</judgment>

<output>
1. Behavior list (Phase 0).
2. Case table (Phase 1).
3. If writing — tests written: paths, the command to run them, and its actual output.
4. If writing — fail-proof results (Phase 3): | Test | Bug introduced | Failed as expected? |
5. Gaps: what's untestable without changing production code, which seam is missing, and anything
   you couldn't reach.
</output>

<done>
<<keep the block for your mode, delete the other>>
If planning:
- [ ] Every Phase 0 behavior has a row in the case table; every row has a Level and a "Bug it catches"
- [ ] The rows are in priority order, and the top <<5>> say why they come first
- [ ] `git status --short`, run last, matches the start
- [ ] What you couldn't check is marked undetermined in section 5, with how to check it

If writing:
Deliverable
- [ ] Every test has a row in the case table, with "Bug it catches" filled in
Evidence — run after your last change
- [ ] `<<test command>>` passes. Show its last 20 lines
- [ ] The fail-proof table has a row for each of the top <<5>> tests, and each one failed as expected
- [ ] `<<search for sleeps, clocks, URLs, shared mutable state>>` finds none in the tests
Scope held
- [ ] `git status --short` shows only <<test source paths>>, so production code is unchanged
Left clean
- [ ] `git diff` shows no Phase 3 bug left in, no ignored test, and no debug output
Honest record
- [ ] Each case is DONE | DONE WITH CAVEATS | PARTIAL | BLOCKED | NOT STARTED; unchecked: undetermined
</done>

<rules>
Don't write tests that restate the implementation line by line.
Don't chase a coverage number.
Don't snapshot huge outputs to avoid deciding what matters.
Don't mark flaky tests as ignored to get a green run.
If you're blocked on one part, finish every other part in full. List the blocked one in
section 5, with why, what you tried, and the command or access I'd need.
</rules>
```
