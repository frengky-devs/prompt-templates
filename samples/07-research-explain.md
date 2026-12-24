# Sample 07 — Research / Explain

- **Shape:** "help me understand this" — no artifact changes
- **Core blocks:** B1 B2 B3 B5 B8 B9 B12 B13
- **Often add:** B15 Glossary · B16 Audience · B23 Effort
- **Examples:** understanding an unfamiliar codebase, how a protocol works, why a design is the
  way it is, onboarding to a new domain, reading someone else's architecture.

**The failure mode this shape always has:** confident textbook prose that's 80% right and
doesn't distinguish "this is how the spec works" from "this is how *your* code works."
The fix is: **separate general knowledge from repo-specific findings**, and label recall.

---

## Short version

A C# shift-planning service whose cache is about to change.

```
Explain how edits get through the roster cache — what I need to know to change it safely.

Context: I am about to give each site its own cache lifetime in `src/Roster/Cache/`. Planners
sometimes see yesterday's shifts for up to ten minutes after an edit. `docs/cache.md` says one
minute, and nobody remembers which one was intended. I know how in-memory caching works in .NET.
Skip that, and explain only what this code does differently.

Task: Trace one shift edit from the API call to the moment a reader sees it. Name what expires,
what gets evicted, and what would break if the lifetime differed per site. This ends in an
explanation.
Do not edit files or run anything that writes, because I make the change myself afterwards.

Cite file:line for every claim; label what you recall but did not read.
Done when every step from edit to read has a `file:line`, the answer says which lifetime the code
applies and where it is set, and `git status --short` matches the start.
If you are blocked on one part, finish the rest and list what you skipped and why.
```

Swap the title, why you are asking, what you already know, and the path to trace.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Explain <<REQUIRED: the thing>> — <<pick one: how it works | why it's built this way |
what I need to know to change it safely>>.

<context>
Subject: <<REQUIRED: @repo/path, a protocol, a system, a concept in context>>
Why I'm asking: <<REQUIRED — this changes the whole answer:
  about to modify it | debugging something adjacent | evaluating whether to adopt it |
  onboarding | writing docs for others>>

What I already know: <<REQUIRED: your baseline, so it doesn't start at zero>>
What I don't need: <<optional: e.g. "skip what HTTP caching is, I know; I need how OUR layer
  differs from the standard behavior">>

Depth: <<pick one: orientation — enough to navigate | working — enough to change it safely |
  deep — enough to defend a design decision about it>>

Me: <<role>>.
</context>

<task>
Explain it. Read-only commands are fine (search, `git log`, `git status`). Don't modify or install
anything, and don't run anything that writes, because <<reason, e.g. I make the change myself>>.
This ends in an explanation, not a change.
</task>

<evidence>
Separate these two things throughout, and label every claim as one or the other:
  [REPO]    — verified by reading this codebase. Cite `file:line`.
  [GENERAL] — how the technology/spec/library works in general. Unless you
              checked it, label it (recalled, unverified), and flag it if a version difference
              could make it wrong here.

Where the repo deviates from the general case, that deviation IS the answer — lead with it.

Read the actual code before describing behavior. Don't infer from naming, folder structure,
or the README. If docs and code disagree, say so — the code wins, and the disagreement is
worth reporting on its own.

If you can't determine something — generated code, a binary dependency, runtime-only behavior
— say "undetermined" and give me the probe.
</evidence>

<output>
1. The short answer — <<3-5 sentences>>. If I only read this, I should get the shape.

2. How it actually works — the mechanism, in the order data/control actually flows.
   Not a file-by-file tour; a causal chain.

3. | Piece | Where (file:line) | Responsibility | Talks to | Surprising because |
   Leave "Surprising because" blank when it isn't.

4. The non-obvious parts — what would bite someone who assumed the standard behavior.
   This is the highest-value section; spend your effort here.

5. Why it's like this — history, constraint, or accident. Say which. If it looks accidental,
   say "unclear, possibly historical" rather than inventing a rationale.

6. If I change it — what's load-bearing, what's safe to touch, what has no test coverage.
   <<include only when Why-I'm-asking is "about to modify it">>

7. Confidence — what you verified vs. inferred vs. recalled. What would change your mind.

8. Open questions — things I should ask a human who owns this.
</output>

<done>
Deliverable
- [ ] Section 4 names each place the repo departs from standard behavior, or says there are none
- [ ] If the subject is a repo: `git status --short`, run last, matches the start
Evidence
- [ ] Every claim is labeled [REPO] or [GENERAL]; [REPO] claims without a `file:line`: 0
Honest record
- [ ] Section 7 splits verified, inferred, and recalled. What you couldn't determine is marked
      undetermined, with the probe to run
</done>

<rules>
Don't explain things I said I already know.
Don't narrate the file tree. Structure the answer around behavior, not directories.
Don't smooth over contradictions between docs and code — those are the finding.
Don't present recalled library behavior as verified fact about my repo.
If you're blocked on one part, finish every other part in full. List the blocked one in
section 7, with why, what you tried, and the command or access I'd need.
</rules>
```
