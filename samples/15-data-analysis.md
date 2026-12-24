# Sample 15 — Data Analysis / SQL

- **Shape:** "answer a question with data"
- **Core blocks:** B1 B2 B3 B4 B5 B7 B8 B9 B12 B13
- **Often add:** B15 Glossary (metric definitions) · B18 Data safety
- **Examples:** "did conversion drop after release X?", "which endpoints cause most errors?",
  "how many users are still on the old app version?", funnel analysis, cohort retention, a log
  investigation.

**The failure mode this shape always has:** a confident number from a wrong query. The usual causes
are a join that fans out, the wrong time zone, test accounts left in, nulls silently dropped, rows
double-counted because the table has one row per *status change* rather than per order, and
units misread (cents as whole amounts, milliseconds as seconds).
The fix: **define the metric precisely, profile the table's grain before querying, run explicit
sanity checks, and show the query.** Read-only, always.

---

## Short version

A public library wants to know whether dropping late fees changed how many books come back on time.

```
Did more books come back on time after late fees ended? — an answer with its query

Context: The library ended late fees on 2026-03-01. The board votes on keeping that change and will read
this answer. `loans.duckdb` has one row per status change in `loan_events`, not one row per loan.
On-time rate = loans returned on or before the due date, divided by all loans due in the period.
Exclude staff loans (`patron_type = 'staff'`). Dates are in UTC. The annual report counts 212,000 loans
due from March to August 2025.

Task: Compare the on-time rate for loans due 2025-03-01 to 2025-08-31 with 2026-03-01 to 2026-08-31.
This ends in `answer.sql` and a report: both rates, the difference in percentage points, the main caveat.

Run SELECT only, because the branches work from this same file.
Do not output patron names or card numbers, because the board's papers are public.
Do not write that ending the fees caused the difference, because opening hours changed that year too.
Label what you could not check as undetermined, and give the query that would check it.

Done when `duckdb -readonly loans.duckdb < answer.sql` prints the rates in the report, and the report shows
the row count before and after each join, sets your 2025 loan count beside 212,000, and explains any gap.
If you are blocked on one part, finish the rest. List what you skipped and why.
```

Swap the question, the metric definition, the two periods, the figure you already trust, and what one row
means in your table.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Answer: <<REQUIRED: the question, framed around a decision — "Did X change after Y?" not "look at
the data">>

<context>
Data source: <<REQUIRED: database / warehouse, schema, tables — or files>>
Access: <<REQUIRED: read-only replica <<name>> — never the primary>>
Why I'm asking: <<the decision this informs>>

Definitions:
  <<REQUIRED: the metric, precisely — e.g. "active customer = at least one completed order in the
  period, excluding internal and test accounts (is_test = true)">>
Time window: <<REQUIRED: e.g. 2026-08-01 to 2026-08-31>>. Time zone: <<REQUIRED: e.g. UTC>>
Reference number: <<optional, high value: a figure you already trust, to sanity-check against —
  "the monthly report says ~N for August">>
Known traps: <<e.g. the orders table has one row per status change | soft-deleted users |
  amounts stored in minor units | timestamps in UTC | a backfill on <<date>>>>
Me: <<REQUIRED: role>>. I <<read SQL | don't read SQL>>.
</context>

<task>
Answer the question with evidence. This ends in an answer, the queries, and the checks that make me
trust it.
SELECT only. No INSERT / UPDATE / DELETE / DDL, no temp tables on shared databases. Put a LIMIT on
exploratory queries.
</task>

<phases>
Phase 0 — Profile the tables you'll use
  Row grain (one row per what?), keys, null rates on the columns you depend on, the date range
  actually covered.

Phase 1 — Write the query
  State every assumption as a comment in the SQL.

Phase 2 — Sanity checks, all of them:
  - Row counts before and after each join: did anything fan out?
  - Totals reconcile with the reference number, or the gap is explained
  - Test and internal accounts excluded
  - Time zone boundaries are right at both ends of the window
  - 3–5 individual records spot-checked by hand

Phase 3 — Answer, with the caveat that matters most.
</phases>

<output>
1. Answer — one or two sentences, with the number, its unit, and its period.
2. Confidence, and the main caveat.
3. The final query, runnable, with assumptions as comments.
4. | Sanity check | Expected | Actual | Pass? |
5. What would change the answer: the definition choices that matter, and by how much.
6. A chart only if it shows something a sentence can't.
7. Not covered: what you couldn't query or check, one line each.
</output>

<done>
Deliverable
- [ ] Any failed check is stated before the number in section 1
- [ ] Section 3's query is SELECT only, and running it as shown returns the number in section 1
Evidence
- [ ] Section 4 has a row for each of the five Phase 2 checks, with Actual from a query you ran
- [ ] Section 4 shows the row count before and after each join; unexplained increases: 0
Honest record
- [ ] A check you couldn't run is marked undetermined in section 4, with the query to run
</done>

<rules>
If a sanity check failed, say so before giving the number, not after.
If the question is ambiguous, don't pick a definition silently. State your choice and what it changes.
Use correlation language unless the design actually supports a causal claim.
Never output raw rows containing PII. Aggregate, or mask.
If you're blocked on one part, finish every other part in full. List the blocked one in
section 7, with why, what you tried, and the command or access I'd need.
</rules>
```
