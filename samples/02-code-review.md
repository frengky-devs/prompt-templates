# Sample 02 — Code Review

- **Shape:** "judge this existing artifact"
- **Core blocks:** B1 B2 B3 B4 B5 B6 B7 B8 B9 B11 B12 B13
- **Often add:** B14 Sources · B15 Glossary · B23 Effort
- **Examples:** PR review, module review, API design review, config review, IaC review.

**The failure mode this shape always has:** finding inflation. Forty findings where six are
real, because style preferences and hypotheticals get the same weight as bugs.
The fix is the **concrete failure scenario** requirement plus a severity enum.

---

## Short version

A pull request that replaces the rate limiter in a Go API gateway.

```
Review PR #482, the new rate limiter in `gateway/limit/` — findings report.

Context: The PR replaces the fixed-window limiter with a token bucket, so clients can burst for a
moment without being blocked. Six gateway replicas share one Redis. The old limiter let clients
through at twice the limit when a window rolled over, and that must not come back. I care about
correct limits under concurrent requests first, then about what happens when Redis is down.
The benchmark is already reviewed. Skip it.

Task: Review the diff and the code that calls it. Give each finding a severity (broken, risk,
design, polish) and a failure scenario: input or state, then wrong outcome. This ends in a report.
List the findings in order of harm to users, worst first.
Do not edit, commit, or comment on the PR, because the author is still pushing to it and I pick
which findings to send.

Cite file:line for every claim; label what you recall but did not read.
Done when every finding has a `file:line`, every finding above polish has a failure scenario, and
`git status --short` matches the start.
If you are blocked on one part, finish the rest and list what you skipped and why.
```

Swap the title, the context, and the reason in the boundary; the task and done lines fit most reviews.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Review <<REQUIRED: PR #N | the diff on branch X | module Y | @repo>> — findings report.

<context>
Project: <<REQUIRED>>
Stack: <<optional: only what the repo's own files don't say>>
What changed and why: <<REQUIRED for a diff review: the intent. Without it you get review
  against imagined requirements.>>
Blast radius: <<optional: who breaks if this is wrong — one app | all consumers | internal only>>
Maturity: <<production, N users | prototype>>

What I'm optimizing for: <<REQUIRED: e.g. correctness first, then API stability>>
Me: <<role>>. Assume I know the framework. Explain only what's specific to this code.
</context>

<task>
Review it and report findings. Understand the intent before judging the implementation.
This ends in a findings report, with nothing edited.
Read-only: do not edit, refactor, commit, or comment on the PR, because I pick what to act on.
</task>

<phases>
Phase 0 — Orient
  Read the actual code, including the callers. Don't infer behavior from names or comments.
  Output: what this does, its public surface, and what it touches. No opinions yet.

Phase 1 — Findings, grouped by kind, highest stakes first:
  a. Correctness — wrong output, crashes, races, leaks, lifecycle, error paths, and any mismatch
     between what the names, types, docs, and tests say and what the code does
  b. Security — input validation, authz, secrets, transport, injection
  c. API / design — what a consumer would misuse; what's expensive to change later
  d. Performance — only with a named cost; no theoretical claims
  e. Tests — what's untested that would fail silently

  Every finding needs a concrete failure scenario: specific inputs or state → specific wrong
  outcome. A finding without a failure scenario is downgraded, not dropped. Drop only what you
  disproved. Downgraded means S3.

Phase 2 — Adversarial pass (once, then stop)
  Try to disprove each finding. Look for the guard elsewhere, the caller that can't produce
  that input, the platform guarantee, the test that already covers it.
  Mark survivors CONFIRMED or PLAUSIBLE.
</phases>

<evidence>
Cite `file:line` for every claim. Uncited claims are labelled (recalled, unverified) or undetermined,
never stated as fact, and go in section 6 instead of the findings table.
If behavior depends on a device, a generated file, or a dependency you can't read, say
"undetermined" and show what you checked.
</evidence>

<judgment>
Tie-breaker: what breaks in production or blocks another engineer beats what violates style.
If the real problem is upstream, or the right move is deleting this rather than fixing it,
say that plainly instead of reviewing line by line.
</judgment>

<output>
1. What this does — 5 lines max. If my stated intent and the code disagree, lead with that.

2. | Sev | File:line | What's wrong | Failure scenario | Fix | Effort | Confidence |

   Sev:  S0 broken — wrong now: crash, data loss, security hole
         S1 risk   — correct today, breaks under a condition you can name
         S2 design — works, costly to live with. Name the cost.
         S3 polish — preference. One line, no elaboration.
   Effort: trivial | hours | days | needs-design
   Confidence: CONFIRMED | PLAUSIBLE

   Example row, format only (fictional):
   | S1 risk | `net/client.ts:88` | Retry has no backoff | 3 concurrent 503s → thundering herd
     on recovery | Exponential backoff + jitter | hours | CONFIRMED |

3. Already good — what's solid, so I don't touch it.
4. Top 3 — if I fix only three, which and why.
5. Open questions — batched, each with your default assumption.
6. Not covered — what you couldn't reach.
</output>

<done>
Deliverable
- [ ] Each finding in section 4 is a row in section 2
- [ ] `git status --short`, run last, matches the start
Evidence
- [ ] Every row in section 2 has a `file:line`; rows without one: 0
- [ ] Every S0, S1 and S2 row has a failure scenario: input or state, then outcome. Without: 0
- [ ] Every row is marked CONFIRMED or PLAUSIBLE, and what Phase 2 disproved is gone from the table
Honest record
- [ ] What you couldn't check is marked undetermined in section 6, with how to check it
</done>

<rules>
Don't pad the list. Ten real issues beat forty with thirty nitpicks.
Don't rewrite working code to match a style preference.
Don't stop mid-review to ask — batch questions into section 5.
If you're blocked on one part, finish every other part in full. List the blocked one in
section 6, with why, what you tried, and the command or access I'd need.
Reminder: no edits.
</rules>
```
