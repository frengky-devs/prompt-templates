# Sample 21 — System Design Doc

- **Shape:** "design a system or feature, and write it up"
- **Core blocks:** B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B12 B13 B19
- **Often add:** B14 Sources · B15 Glossary · B16 Audience · B24 Recency
- **Examples:** a new service, a feature that spans the backend and the app, a caching layer, a
  notification system, replacing part of an existing system, a design review before a build.

**The failure mode this shape always has:** it says "it scales" with no numbers behind it. It shows
one design as if it were the only way, with no other options and nothing about what breaks. And it's
right on the day it's written, then quietly wrong a month later, because nothing marks what was
planned and what was built.
The fix: **numbers first, the math shown, at least two real options, a table of what fails, and a
status on every section, with the facts that must stay true.**

**How it fits:** sample 05 picks between options you already have; this sample creates the options,
picks one, and designs it. **Next:** sample 22 draws the diagrams, 11 threat-models the design, and
06 stages the build.

---

## Short version

A classifieds site resizes sellers' photos inside the web request, and uploads time out at busy hours.

```
Design photo resizing outside the web request for a classifieds site — design doc

Context: Sellers upload photos, and the Django app resizes them before it answers. At busy hours, uploads
time out. More web workers helped for only a month.
Load: 4,000 photos a day, 3 a second at peak, 4 MB each on average. Each photo needs 3 sizes, ready within
10 s at p95. The new parts may cost $250 a month at most. Three people run one app and one Postgres
database, and none of them has run a message queue. I rank few moving parts first, cost second.

Task: Compare at least two real designs and the simplest fix that could work. Pick one. Show the
arithmetic for peak load, storage per year and monthly cost. For your pick, say what fails, how we notice,
and at what load it stops coping.
This ends in `docs/design/photo-resizing.md`, ready for the team to review.

Write only that file, because the team reviews the design before anyone writes code.
Cite file:line for every claim about the current app. Label a price or a limit you did not check
(recalled, unverified). Label a number you chose ASSUMED.

Done when every number in the doc has a source or a label, every rejected design has its reason, and
`git status --short` lists only the doc.
If you are blocked on one part, finish the rest. List what you skipped and why.
```

Swap the problem, the numbers, what the team already runs, what was already tried, and the doc's path.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Design <<REQUIRED: the system or feature>>, and write the design doc.
This ends in a design doc ready for review — not code.

<context>
What it's for: <<REQUIRED: the problem, in 2-3 lines>>
Existing system: <<pick one: none — it's new | the repo at <<path>>, which already does <<...>>>>
Requirements: <<REQUIRED: a ticket, a PRD, a chat thread — or "below">>
Team: <<REQUIRED: how many people, and what they already know and run>>
Constraints: <<cloud, languages, budget, compliance, deadlines, things that can't change>>
Decision criteria, in order: <<REQUIRED: e.g. 1. simple for a small team to run 2. cost 3. speed of
  delivery>>
Me: <<role>>. Skip the basics.
</context>

<task>
The only file you may write is the doc at <<path, e.g. docs/design/<<name>>.md>>.
Don't write code, change config, or create anything else.
</task>

<phases>
Phase 0 — Requirements, with numbers
  What it must do. Then the numbers:
    - load: average and peak (e.g. requests per second)
    - data: size today, and growth per month
    - speed: the latency target (e.g. p95 under <<N>> ms)
    - availability target
    - cost ceiling
    - team size
  If I gave every number, carry on. For every number I didn't give, ask in one list with a default,
  and label the default ASSUMED. Then stop: show me the numbers and wait for my go. Everything after
  this depends on them.

Phase 1 — Rough math
  From the numbers: requests per second at peak, storage per year, bandwidth, and monthly cost.
  Show the arithmetic, so I can check it.

Phase 2 — Options
  At least two real designs, plus the simplest thing that could work.
  <<If a system already exists: also "extend what we have".>>
  Compare them on the decision criteria, with numbers where you have them:
  | Option | <<criterion 1>> | <<criterion 2>> | <<criterion 3>> | Verdict |
  Pick one. Keep the others in a "Rejected options" section, each with the reason.

Phase 3 — The chosen design. Cover, in the order that reads best:
  - The parts, and what each one does
  - The data model
  - The APIs between the parts
  - The key flows, step by step
  - What fails: | Part | What fails | Effect | How we notice | What we do |
  - Limits: where it breaks, and at what number
  - Security and privacy
  - Rollout: how it goes live, and how to switch it off
  - Health: the metrics that show it's working
  - Cost at today's numbers, and at 10×
  - Status of every section: Proposed | Accepted | Built (with the date)
  - 3-5 facts that must stay true, and where each one will live in the code, so a later check can
    tell whether the doc still matches
  - The doc's owner, and "Revisit when": the numbers or events that call for a new review

Phase 4 — Try to prove it wrong (once)
  Make the strongest case against the chosen design. Run it at 10× load. Ask what happens if the main
  assumption is wrong. If the chosen design loses, change it and say so.
</phases>

<evidence>
Every number has a source — me, a doc, a measurement — or is labeled ASSUMED or ESTIMATED.
If a system already exists, back each claim about it with `file:line`.
If you're recalling a fact about a tool or service (its limits, its pricing) rather than checking
it, label it (recalled, unverified).
</evidence>

<judgment>
Tie-breaker: the simplest design that meets the numbers, with the headroom stated. Don't design for
a scale the numbers don't show.
If the right answer is "don't build this" or "use something that already exists", say so.
</judgment>

<output>
The doc, in this order:
1. Summary: the decision, in 5 lines
2. Requirements and numbers, each with its source or labeled ASSUMED
3. Rough math
4. Options considered, and the choice
5. The chosen design (Phase 3)
6. Rejected options, each with the reason
7. Status, owner, the facts that must stay true, and "Revisit when"
8. Open questions, each with the answer you assumed, and anything not covered
9. Diagrams needed: one question per diagram, for sample 22
</output>

<done>
Deliverable
- [ ] The doc at <<path>> has all 9 sections, and each one has a status
- [ ] Every requirement in section 2 names the part that meets it; every part has a "what fails" row
Evidence — checked in the doc after your last edit
- [ ] Every number has its source beside it, or the label ASSUMED or ESTIMATED
Scope held
- [ ] `git status --short` shows only the doc
Left clean
- [ ] `grep -nE "TODO|TBD" <<path>>` finds nothing
Honest record
- [ ] What you couldn't check is marked undetermined in section 8, with how to check it
</done>

<rules>
Don't write "it scales" without the number where it stops scaling.
Don't show one design as the only way.
Don't mix what exists with what's planned without marking which is which.
Don't pad the doc. If a section doesn't apply, say so in one line.
If you're blocked on one part, finish every other part in full. List the blocked one in
section 8, with why, what you tried, and the command or access I'd need.
</rules>
```
