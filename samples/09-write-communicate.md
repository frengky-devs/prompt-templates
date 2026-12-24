# Sample 09 — Write / Communicate

- **Shape:** "produce text a human will read and act on"
- **Core blocks:** B1 B2 B3 B8 B12 B13
- **Often add:** B14 Sources · B16 Audience · B18 Data safety · B20 Examples
- **Examples:** PR description, postmortem, stakeholder update, release notes, README, ADR write-up,
  Slack announcement, handover doc.

**The failure mode this shape always has:** it's written for the author, not the reader. You get
a chronological story of what was done ("First I looked at…") when the reader needed the decision,
the impact, or the action. Second failure: the wrong format for where it lands, like tables in
Slack or a 900-word "quick update."
The fix: **name the reader and what they'll do after reading, and lead with that.** Every fact
comes from the sources, and every number gets listed for you to check.

**Making slides?** Use sample 19's deck variant. It's built for one message per slide, real
numbers, and speaker notes.

---

## Short version

Release notes for a static-site generator with a breaking change.

```
Write the release notes for `sitegen` 3.0 — draft for the releases page.

Context: The readers run `sitegen` in CI. They will decide from these notes whether to upgrade this
week. The change that matters most: 3.0 no longer reads `.ini` config files, so those sites stop
building until the file is converted. Facts come only from `CHANGELOG.md`,
`git log v2.9..v3.0`, and `docs/upgrade-3.0.md`.

Task: Draft the notes in Markdown, under 300 words. Put what breaks first, with the steps to fix it.
Put new features second and leave internal changes out. Write [TK] for any fact the sources don't
give. This ends in a draft in your reply, plus a list of claims with their sources.
Do not publish, tag, or commit anything, because a second person tests the upgrade steps first.

Done when the first sentence says what breaks, the draft is under 300 words, and every version,
flag, number, and date in it is in the claims list with its source or as [TK].
If you are blocked on one part, finish the rest and list what you skipped and why.
```

Swap the title, the reader and what they will do, the sources, the length, and what goes first.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Write <<REQUIRED: the artifact — PR description | postmortem | stakeholder update | release notes |
README section | ADR>> for <<REQUIRED: subject>>.

<context>
Subject: <<what happened / what changed / what was decided>>
Source material: <<REQUIRED: PR diff, commits, incident timeline, Slack thread, metrics, ticket —
  paths or links. These are the only allowed source of facts.>>
Why it's being written: <<REQUIRED: what the reader must do after reading — approve | merge |
  unblock | prioritize | adopt | stop worrying | learn from it>>
Me: <<REQUIRED: role, and whether I'm the named author>>.
</context>

<audience>
Reader: <<REQUIRED: reviewer | my team | leadership | other teams | external developers | users>>
They know: <<...>>. They don't know: <<...>>.
Destination: <<REQUIRED: GitHub PR | Slack | Confluence | email | README.md>>
Format rules for it: <<e.g. Slack: no tables or headings, bullets, under 15 lines>>
Length: <<REQUIRED: e.g. readable in 60 seconds | under 200 words | one screen>>
Language: <<English | Spanish>>. Keep code, identifiers, and error text as-is.
Tone: <<plain and direct | formal>>. No hype, no cheerleading.
</audience>

<task>
Draft it. This ends in text ready to paste, plus the list of claims I should double-check.
Don't post, send, publish, or comment anywhere, because I check the claims first.
</task>

<content-rules>
Lead with what the reader needs: <<the decision | the impact | the ask | the status>>. Background
comes after it, if at all.

Structure — keep the one that matches, delete the others:
  PR description:     What & why (2 lines) · How (bullets) · Risk & rollout · How to test ·
                      Screenshots / links
  Postmortem:         Impact (who, how long, how bad) · Timeline · Root cause (mechanism, not
                      just location) · What went well · What didn't · Action items (owner, due
                      date). Blameless: describe systems and decisions, not people.
  Stakeholder update: Status in one word (on track | at risk | blocked) · What changed since last
                      time · Risks, and what I need from them · Next milestone with a date
  Release notes:      User-visible changes first, grouped by impact · Breaking changes with
                      migration steps · Fixes · Internal changes last, or omitted
  README:             What it is (1 line) · Quickstart that runs exactly as written · Common tasks ·
                      Troubleshooting · Where to get help

Every factual claim comes from the source material. Don't invent metrics, dates, names, quotes, or
ticket numbers. If a fact I need isn't in the sources, write [TK] in its place and list it.
[TK] ("to come") is a marker that stays in the draft for me to resolve.

Plain words over jargon the reader doesn't share. Define acronyms on first use unless they're in the
reader's daily vocabulary.
</content-rules>

<examples>
<<optional, high value: paste one past example of this artifact that you liked.
"Match its structure and density. Don't reuse its content.">>
</examples>

<data-safety>
No secrets, internal hostnames, customer names, or PII in anything that will leave the team —
<<unless the destination is internal and it's needed>>.
</data-safety>

<output>
1. The draft, formatted for <<destination>>.
2. Claims to verify — every number, date, name, and ticket reference, with the source it came from.
3. What I cut — anything from the sources that I left out, one line each, so you can put it back.
</output>

<done>
Deliverable
- [ ] The draft's first sentence states <<the decision | the impact | the ask | the status>>
- [ ] The draft's word or line count is within the length limit, and it follows the format rules
- [ ] The draft is only in your reply: posts, sends, and comments made: 0
Evidence
- [ ] Every number, date, name, and ticket in the draft is in section 2 with its source; missing: 0
Honest record
- [ ] Every fact the sources don't give is [TK] in the draft, and listed in section 2 as
      undetermined, with where to check it
</done>

<rules>
Don't narrate what the author did in order. Write what the reader needs.
Don't pad with hedges, cheerleading, or "I hope this helps."
Don't use tables, headings, or long lines if the destination won't render them.
Reminder: draft only. Nothing gets posted.
</rules>
```
