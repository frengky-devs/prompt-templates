# Sample 00 — Before / After

A typical weak prompt, diagnosed line by line, then rebuilt. The clearest way to see what the blocks
buy you. The project in it is invented.

---

## Before

```
You are a world-class senior frontend engineer with deep expertise in React and TypeScript.

The date range picker on our analytics dashboard has been acting weird. Please dig deeper,
verify, validate, review, critique and question it carefully, and find any issues.
Improve it if needed.

Some users see a report that starts one day early.

Rules:
1. Don't hallucinate
2. Ask me if anything is missing
3. Follow best practices
4. Keep checking your answer until it's perfect
```

## Diagnosis

**Shape:** code review (sample 02), so the required blocks are B1–B9 and B11–B13. No situational
block is triggered.

Smell numbers are from `prompt-smells.md`.

| Line | Smell | Why it fails here | Fix | Block |
|---|---|---|---|---|
| "You are a world-class senior frontend engineer…" | 1 Roleplay theater | Says nothing about this picker, its callers, or its users. | Real context, and who's asking | B1 |
| "dig deeper, verify, validate, review, critique and question" | 6 Synonym stacking | Six words for one instruction. No order, no stopping point. | Ordered phases | B4 |
| "carefully" / "Follow best practices" | 7 Vague quality adverbs | Ungradeable. Every model believes it already does this. | A failure scenario per finding | B4 |
| "find any issues" | 16 Open-ended ask | Nitpicks and real bugs land in one pile. | Severity levels, sorted | B8 |
| "Improve it if needed" | 14 Implied permission | **Biggest gap.** "Review" implies read-only; "improve" implies a diff. | Read-only, stated twice | B3 |
| "Don't hallucinate" | 8 Wish instructions | A wish can't be checked. | Cite `file:line`, or label the claim | B5 |
| "Ask me if anything is missing" | 20 Unbounded questions | Stalls on question 1 instead of doing the other 90%. | Batch them, with defaults | B8 |
| "Keep checking your answer until it's perfect" | 19 Unbounded loop | **No termination condition.** Endless spiral or fake completion. | One pass, then stop | B7 |

**Missing:** a terminal state (smell 2, B2), a tie-breaker (B6), a word for "couldn't check" (B9), a
failure path (smell 21, B11), the review's own failure mode (B12), and a done line (smell 22, B13).

**Kept as-is:** "Some users see a report that starts one day early." It's the only concrete fact in
the prompt, so the rewrite carries it over and builds on it.

## After

The facts the Before left out came from its author. Where you don't have one, leave a
`REQUIRED` placeholder instead of guessing.

```
Review the date-range picker in the analytics dashboard — findings report.

<context>
Project: the `web-dashboard` repo; the picker is in `src/components/DateRangePicker/`
Stack: React 18, TypeScript 5, date-fns 3, tests in Vitest + Testing Library
What it is: a shared component that sets the date range on 6 report pages
Maturity: in production, about 400 daily users across several time zones
Existing constraints: the 6 pages rely on its `onChange({ from, to })` prop, and the reports API
expects `YYYY-MM-DD` dates in the workspace's time zone

Known symptom: Some users see a report that starts one day early. Example: a user at UTC-5 picked
1–7 March, and the report covered 28 February–6 March. Users at UTC haven't reported it.

What I'm optimizing for: correct dates first, then keeping the `onChange` contract stable

Me: frontend developer who maintains the dashboard. Assume I know React and TypeScript — skip
explanations of standard behavior. Explain only what's specific to this codebase.
</context>

<task>
Review the picker and produce a findings report. Understand it before judging it.

Do not edit, refactor, or commit anything. This review ends in a report, not a diff.
I'll pick what to act on — propose fixes, don't apply them.
</task>

<phases>
Phase 0 — Orient
  Read the picker, its hooks and tests, and the 6 pages that use it. Don't infer behavior from names.
  Output: what it does, its props, and the path a date takes from click to API request.
  If docs contradict the code, say so — the code wins.

Phase 1 — Verify
  Check that the picker does what its prop types, comments, and test names say it does. Report
  mismatches between stated and real behavior.

Phase 2 — Find issues, in this order, kept separate:
  a. Correctness — wrong dates, starting with the known symptom: parsing, formatting, time zones,
     daylight-saving changes, range ends, typed input
  b. API design — what a page using the picker would misuse, or what's hard to change later
  c. Accessibility — keyboard use, focus, labels
  d. Performance — only where you can name the cost; no theoretical claims
  e. Testing — what's untested that would fail silently

  Every finding needs a concrete failure scenario: specific inputs or state → specific wrong
  outcome. If you can't write that sentence, downgrade it; don't drop it.

Phase 3 — Adversarial pass (exactly once, then stop)
  Try to disprove each of your own findings. Re-read the code looking for the reason it's
  actually fine — a guard elsewhere, a page that can't produce that input, a library guarantee.
  Drop only what you disproved. Mark survivors CONFIRMED or PLAUSIBLE.
  Run this once. "Perfect" is not a stop condition.
</phases>

<evidence>
Cite `file:line` for every claim. A claim you can't cite is labelled (recalled, unverified) or
undetermined, never stated as fact, and goes in section 6 instead of the findings table.

If you can't verify something — how the API reads a date, what a browser does with a locale — say
"undetermined" and show what you checked.

Do not invent props, config keys, or library behavior. If you're recalling how React or date-fns
behaves rather than reading it, label it (recalled, unverified).
</evidence>

<judgment>
Tie-breaker: bias toward what shows a user the wrong dates or breaks one of the 6 pages, over what
violates a style preference. If you raise a style point anyway, label it S3, one line.

If the right move is something I didn't ask for — the picker should be replaced by the browser's
date input, or the real problem is in the API — say that plainly.
</judgment>

<output>
1. What this is — Phase 0 summary, 5 lines max.

2. Findings table, sorted by severity:

   | Sev | File:line | What's wrong | Failure scenario | Fix | Effort | Confidence |

   Sev is one of:
     S0 broken — wrong dates, crash, or lost input. Happening now.
     S1 risk   — correct today, breaks under a condition you can name.
     S2 design — works, but costly to live with. Name the cost.
     S3 polish — preference. One line each, no elaboration.
   Effort is one of: trivial | hours | days | needs-design.
   Confidence is CONFIRMED or PLAUSIBLE.

3. Already good — what's solid and should not be touched. Specific.

4. Top 3 — if I fix only three things, which, and why those.

5. Open questions — batched, each with the default assumption you'd proceed on.

6. Not covered — what you couldn't reach or check and why, one line each.
</output>

<done>
Deliverable
- [ ] All 6 output sections are there; section 4 picks at most 3 findings, each a row in section 2
- [ ] The known symptom has a row in section 2, or a line in section 6 saying what you checked
- [ ] `git status --short`, run last, matches the start
Evidence
- [ ] Every row in section 2 has a `file:line`; S0, S1 or S2 rows without a failure scenario: 0
- [ ] Every row in section 2 went through Phase 3 once and is marked CONFIRMED or PLAUSIBLE
Honest record
- [ ] What you couldn't check is marked undetermined in section 6, with how to check it
</done>

<rules>
Do every part that doesn't depend on an answer from me first. Don't stop mid-review to ask.
If you're blocked on one part, finish every other part in full. List the blocked one in section 6,
with why, what you tried, and the command or access I'd need.
Don't pad the findings list — ten real issues beat forty with thirty nitpicks.
Reminder: no edits. Section 2 will be full of things you could just fix. Don't.
</rules>
```

## What actually changed

1. **The loop got a stop condition.** "Until it's perfect" produces an endless self-critique
   spiral or a faked "done." The real value in it — trying to *disprove* your own findings —
   survives as one bounded pass.
2. **"Don't hallucinate" became a format rule.** You can't instruct a model out of
   hallucinating, but you can make every claim carry a citation or a label.
3. **Read-only is explicit and stated twice.** The original is genuinely ambiguous about
   whether a diff comes back, and the two readings produce completely different sessions.
