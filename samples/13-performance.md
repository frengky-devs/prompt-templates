# Sample 13 — Performance / Optimization

- **Shape:** "make it faster, smaller, or cheaper"
- **Core blocks:** B1 B2 B3 B4 B5 B8 B12 B13
- **Often add:** B17 Environment · B24 Recency
- **Examples:** API p95 latency, slow query, page load, bundle size, app cold start, memory
  pressure, cloud bill, build time.

**The failure mode this shape always has:** optimizing without measuring. Micro-optimizations on
cold paths, "this should be faster" with no numbers, benchmarks run on debug builds or toy data,
and changes that sit inside the noise but get reported as wins.
The fix: **a reproducible baseline first, a profile to find where the cost actually goes, one change
at a time with before/after numbers**, and a stop condition.

---

## Short version

A log-search command-line tool, written in Rust, has become slow on large files.

```
Speed up `logsift search` on large files — a measured fix on one branch

Context: `logsift search` takes 41 s (mean of 5 runs) on `bench/data/8gb.log`. Version 2.3 took 12 s on
the same file. A faster disk changed nothing, so I ruled out disk speed. I am optimizing for the run time
of this one command, not for memory.

Task: Profile a release build and find where the time goes. Fix the largest cost first. Make one change
per commit, and measure after each one.
This ends in commits on `perf/search` and a table of every change tried, with its time before and after.

Do not change the output format or the flags, because other teams' scripts parse them.
Do not measure a debug build, because its slow spots are not the release build's.
Revert a change that gains less than the spread between runs, because that gain is noise.

Done when these pass after your last commit: `cargo test`, `cargo build --release`, and
`hyperfine --runs 5 './target/release/logsift search ERROR bench/data/8gb.log'` with a mean under 15 s.
If you cannot reach 15 s, report the best time and where the rest of the time goes.
If you are blocked on one part, finish the rest. List what you skipped and why.
```

Swap the command, the two measured times, the target, and the reason the output must not change.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Improve <<REQUIRED: the metric — p95 latency | query time | page load | bundle size | cold start |
memory | monthly cost | build time>> of <<REQUIRED: target>>.

<context>
Current: <<REQUIRED: the number, how it was measured, and on what device / environment / dataset>>
Target: <<REQUIRED: the number that means done, e.g. p95 < 300 ms | page load < 1.5 s on
  <<reference device and network>>>>
Measurement setup: <<release or profiling build; device; dataset size; load profile>>
Tools available: <<e.g. EXPLAIN ANALYZE, k6, browser DevTools, Lighthouse, a flame graph, a
  platform profiler, the build tool's timing report>>
Constraints: <<no new dependency | the API contract can't change | memory ceiling | oldest supported platform>>
Me: <<REQUIRED: role and level>>. Skip the profiler basics.
</context>

<task>
Find where the cost actually goes and propose changes ranked by impact.
This ends in a ranked list with numbers<<, and applied changes on branch <<name>> if allowed>>.
<<pick one: Don't change code — propose only. | You may change code under <<paths>>, one change per
commit.>>
</task>

<phases>
Phase 0 — Baseline
  Reproduce the current number with a measurement that can be repeated: release/optimized config,
  representative data, N runs, reporting median and spread. If you can't measure it here, give me
  the exact commands to run and stop at a plan.

Phase 1 — Profile
  Where does the time, size, or memory go? List the top contributors with their share of the total.
  Read the profile, don't guess from code. If code reading is all that's possible, label everything
  [ESTIMATED].

Phase 2 — Change
  Rank a candidate for each top contributor by expected gain. If changes are allowed, apply one at a
  time, largest gain first. Re-measure after each one, in the same setup. Revert anything that
  doesn't move the number beyond the noise.

Stop when the target is met, or when every remaining candidate is expected to gain less than <<N%>>.
</phases>

<output>
1. Baseline: number, method, spread.
2. Profile breakdown: | Contributor | Share of total | Evidence |
3. | Change | Expected gain | Measured gain | Cost | Risk | Status: proposed / applied / reverted |
4. Result against the target.
5. What NOT to optimize: things that look slow but don't matter, with their share.
6. Not covered: what you couldn't measure or reach, one line each.
</output>

<done>
Deliverable
- [ ] Every change tried has a row in section 3, the reverted ones included
Evidence
- [ ] The baseline was measured <<N>> times with `<<command>>`; show the numbers and their spread
- [ ] Every claimed gain has a before and an after number in section 3, from that same setup
- [ ] `<<command>>` was run again after your last change. Show its last lines, next to the target
Scope held
- [ ] `git diff --stat <<base>>` shows only <<paths>>, or nothing if this was propose-only
Left clean
- [ ] `git status --short` is empty: no traces, benchmark output, or debug code left behind
Honest record
- [ ] Each phase is DONE | DONE WITH CAVEATS | PARTIAL | BLOCKED | NOT STARTED; unchecked: undetermined
</done>

<rules>
No claim of improvement without a before/after number from the same setup.
Don't benchmark debug builds or toy datasets and extrapolate.
Don't trade correctness or readability for a gain that's inside the noise.
If you're blocked on one part, finish every other part in full. List the blocked one in
section 6, with why, what you tried, and the command or access I'd need.
</rules>
```
