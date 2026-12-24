# Sample 05 — Decide / Compare

- **Shape:** "pick between these options"
- **Core blocks:** B1 B2 B5 B6 B7 B8 B9 B10 B12 B13
- **Often add:** B16 Audience · B24 Recency
- **Examples:** ADR, library selection, architecture choice, build-vs-buy, framework migration
  go/no-go.

**The failure mode this shape always has:** a balanced survey that recommends nothing. Four
options, a pros/cons list each, "it depends on your needs." You already knew that.
The fix is: **demand one recommendation**, force a decision criterion up front, and require a
kill condition for the winner.

**Need to create the options, not just pick between them?** Use sample 21. It designs the options,
then picks one.

---

## Short version

A museum choosing a search engine for its online collection.

```
Decide: Postgres full-text search or OpenSearch for the collection search — one recommendation.

Context: The collection has 1.2 million records and peaks at 40 searches a second, growing about
10% a year. Visitors who misspell an artist's name get no results today, from a plain `LIKE`
query. Two people run everything. They know Postgres and have never run a search cluster.
Criteria, in order: work to operate, tolerance for misspellings, monthly cost.
Already ruled out: hosted search, because the records must stay on our servers.

Task: Pick one. Count "keep what we have" as an option. Give the strongest argument against your
pick. This ends in one recommendation I can put in a decision record.
Do not edit, install, or sign up for anything, because the choice is not made yet.

Cite the source of every version, limit, and cost; label what you recall but did not check.
Done when the answer names one option, judges every option on all three criteria, and gives a
metric with a threshold that would reverse the choice.
If you are blocked on one part, finish the rest and list what you skipped and why.
```

Swap the title, the numbers, the ranked criteria, and what is ruled out; keep the task and done lines.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Decide: <<REQUIRED: the question, as a choice. "X or Y for Z" — not "thoughts on X?">>

<context>
Project: <<REQUIRED>>
Stack: <<optional: only what the repo's own files don't say>>
Scale now: <<REQUIRED: requests/sec, users, data size, team size — whatever's load-bearing>>
Scale in 12 months: <<optional: the realistic number, not the fantasy one>>
Team: <<REQUIRED: size, and what they already know. This usually decides it.>>
Existing constraints: <<budget, cloud, compliance, on-prem, existing contracts, hiring market>>
Reversibility need: <<optional: is this a one-way door?>>

Decision criteria, ranked — this is the tie-breaker:
  1. <<REQUIRED: e.g. operational burden on a 3-person team>>
  2. <<e.g. hiring pool / how mainstream it is>>
  3. <<e.g. cost at 12-month scale>>
  4. <<e.g. migration cost from what we run now>>

Me: <<role>>. Skip the 101 explanations of each option.
</context>

<task>
Give me ONE recommendation with a rationale, plus the conditions under which it's wrong.
This ends in a decision I can put in an ADR, not a survey.
Do not edit, install, or sign up for anything, because the choice is not made yet.
</task>

<options>
Candidates: <<REQUIRED: the ones I'm considering>>
Add at most <<1-2>> I haven't listed, only if they'd plausibly win. Say why in one line.
Include "do nothing / keep what we have" as a real candidate — it usually should be.
</options>

<evidence>
Use current facts, not recalled ones: check actual version numbers, current pricing, current
maintenance status (last release date, open issue trend, whether it's a solo-maintainer
project). If you're recalling rather than checking, label it
(recalled, unverified).

Where a claim depends on our numbers, compute it with the scale figures above and show the
arithmetic. "Expensive at scale" is not an argument; "$N/month at 2M requests" is.

Say "undetermined" where you can't verify — especially pricing and roadmap claims.
</evidence>

<self-check>
One adversarial pass, then stop: argue the strongest case AGAINST your recommendation.
If that case wins, change the recommendation. If it doesn't, keep the strongest counter-
argument in the output — I want to see the best version of the road not taken.
</self-check>

<output>
1. Recommendation — one line. The choice, not a lean.
2. Why — 3 bullets max, each tied to a numbered decision criterion above.
3. | Option | <<criterion 1>> | <<criterion 2>> | <<criterion 3>> | <<criterion 4>> | Verdict |
   Verdict is one of: recommended | viable, second choice | ruled out — <<reason>>
4. Strongest argument against the recommendation, stated fairly.
5. Kill conditions — what would have to become true for this to be the wrong call.
   Name the metric and the threshold, so I can actually watch for it.
6. What it costs to reverse — and when the door closes.
7. Hidden costs — license, account, egress, lock-in, operational burden, on-call load,
   privileges, compliance review.
8. Open questions — batched, with your default assumption per item.
9. Not covered — what you couldn't reach, one line each.
</output>

<done>
Deliverable
- [ ] Section 1 names one option, or says the decision doesn't matter. It never says "it depends"
- [ ] "Keep what we have" is one of the rows in section 3
- [ ] Every kill condition in section 5 names a metric and a threshold
Evidence
- [ ] Every version, price, and maintenance claim was checked in this session or is labeled
      (recalled, unverified)
- [ ] Every claim about cost or scale shows its arithmetic, using the figures in <context>
Honest record
- [ ] What you couldn't check is marked undetermined, with how to check it
</done>

<rules>
Don't answer "it depends." Depend on the criteria above and commit.
Don't give four balanced options. Rank them and defend first place.
Don't recommend the newest thing because it's newest. Maintenance status and hiring pool are
criteria, not afterthoughts.
If you're blocked on one part, finish every other part in full. List the blocked one in
section 9, with why, what you tried, and the command or access I'd need.
If the honest answer is "this decision doesn't matter, pick either," say exactly that — it's
a valid and useful outcome.
</rules>
```
