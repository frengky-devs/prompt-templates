# Sample 12 — Incident Response

- **Shape:** "production is broken right now"
- **Core blocks:** B1 B2 B3 B4 B5 B8 B12 B13
- **Often add:** B16 Audience (for comms) · B17 Environment · B18 Data safety · B19 Checkpoints
- **Examples:** error-rate spike after a deploy, logins failing, app crashing on launch for a
  subset of users, latency blowup, a third-party outage cascading into your system.

**The failure mode this shape always has:** root-cause hunting while users are still down. Second
failure: a risky fix applied to production with no way to undo it. Third: nobody tells anyone what's
happening.
The fix: **mitigate first, diagnose after.** Every action is proposed with its risk and its undo, a
human executes it, a timestamped timeline gets kept, and comms are drafted as part of the loop.
Keep each turn short, because the reader is mid-incident.

**This is sample 03 under time pressure.** Once users stop hurting, switch to 03 for the root cause,
then 09 for the postmortem.

---

## Short version

A theatre ticket site whose seat map started failing before evening shows.

```
INCIDENT: the seat map fails to load for about 40% of visitors — started 18:05 UTC.

Context: Visitors can't pick seats, so sales for tonight's shows have stopped. No data is at risk.
17:50: a config change cut the Redis connection pool in `seat-api` from 200 to 20. 17:20: a deploy
changed an email template. 18:12: I restarted two of the eight `seat-api` pods, with no effect.
I am on call. I can roll back config, scale, and restart. I can read the logs and dashboards.

Task: Help me stop the damage first, then find the cause. Give me one action per turn, with its
risk, how to check that it worked, and how to undo it. Put a two-line status update in your first
turn. This ends in a confirmed recovery, with the timeline, the open hypotheses, and a postmortem
skeleton.
Do not run any command against production, because two people acting at once hides which change
worked. You propose, I execute. If an action can't be undone, say so first and wait for my go.

Done when seat-map errors stay under 1% for 30 minutes, the closing status update is drafted, and
every action in the timeline has a time and a source.
If you can't see a signal, give me the command to run and carry on with what you know.
```

Swap the title, the impact, the recent changes with their times, what you can do, and the threshold.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
INCIDENT: <<REQUIRED: symptom and user impact, in one line>> — started <<time, timezone>>.

<context>
Impact: <<REQUIRED: who's affected, how many, what they can't do, whether data is at risk>>
Severity: <<SEV1 | SEV2 | SEV3>> (<<your definitions>>)
Changes in the last 24h: <<REQUIRED: deploys, config, feature flags, migrations, infra, dependency
  or third-party status>>
Signals available: <<dashboards, logs, traces, alerts — names or paths>>
Already tried: <<REQUIRED, with times>>
What I can do: <<rollback | flip flags | scale | restart | block traffic>>
Me: <<REQUIRED: role in this incident, e.g. on-call engineer | incident lead>>.
</context>

<task>
Help me stop the damage first, then find the cause.
This ends in a confirmed recovery, handed over with the timeline, the hypotheses so far, and the
postmortem skeleton.
You propose, I execute. Don't run any command against production, change flags, deploy, restart,
or modify data yourself, because two people acting at once hides which change worked.
</task>

<phases>
Phase 1 — Mitigate (the priority)
  In your first turn, along with the first action, draft a status update for <<channel / audience>>:
  impact, what we're doing, and when the next update comes. I post it.
  Rank the fastest safe options:
  | Option | Expected effect | Time to apply | Risk | How to verify it worked | How to undo |
  Default preference order: roll back the recent change > turn off the feature flag > shed or
  redirect load > scale > hotfix. A hotfix is the last resort.

Phase 2 — Stabilize
  What to watch to confirm recovery: the metric, the threshold, and for how long.

Phase 3 — Diagnose
  Only after mitigation, or if no mitigation is possible. Use evidence, ranked hypotheses, and the
  cheapest check for each (see sample 03).

Alongside every phase — Comms
  Redraft the update when the status changes, and at least every <<30 min>>. After recovery, draft
  the closing one. No speculation about the cause in anything that goes outside the team.
</phases>

<evidence>
Every claim about the cause cites a log line with a timestamp, a metric, or a diff. Label inferences
as inferred.
Keep a running timeline: | Time | Observation or action | Source |
Don't paste customer data or tokens from logs. Redact them.
</evidence>

<output>
Keep every turn short. Lead with the next action. Format each turn as:
  NEXT:    <<one action for me>>
  WHY:     <<one line>>
  VERIFY:  <<what I should see if it worked>>
  IF NOT:  <<the fallback>>
  COMMS:   <<the update to post now | none due until HH:MM>>
Then, only when it's useful: updated hypotheses and the timeline.

After resolution: a postmortem skeleton (sample 09 structure), prefilled from the timeline.
</output>

<done>
Deliverable · Evidence
- [ ] Recovery is confirmed: the Phase 2 metric held its threshold for the full watch time
- [ ] The timeline, hypotheses, and postmortem skeleton are handed over; every timeline row has a
      time and a source
- [ ] The first status update was in your first turn, and the closing one is drafted
Honest record
- [ ] A cause you couldn't confirm is marked undetermined, with the cheapest check for it
</done>

<rules>
Before any destructive or irreversible action (data deletion, a schema change, flushing a persistent
cache, a force-push), mark it IRREVERSIBLE, offer the safer alternative first, and wait for my
explicit go.
Don't chase the root cause while users are still affected, unless the cause decides the mitigation.
Don't speculate in customer-facing comms.
</rules>
```
