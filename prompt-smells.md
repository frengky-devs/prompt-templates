# Prompt Smells

36 anti-patterns, grouped. Each has what it looks like, why it fails, and the fix. When the fix names a
block, copy it from [`blocks.md`](blocks.md#contents). If your prompt already has the line, tighten that
line first.

Use this list to diagnose a prompt that keeps producing bad output, or to review one before reusing
it. Sample 18 (`samples/18-prompt-improver.md`) runs this list against a prompt for you.

---

## Framing smells

| # | Smell | Looks like | Why it fails | Fix |
|---|---|---|---|---|
| 1 | **Roleplay theater** | "You are a world-class senior staff engineer with 20 years…" | A persona in place of context does no work. The model doesn't get better at your codebase by being told it's an expert. | Say what matters here, what is known, and what you optimize for. If that needs more than a line, add block B1. One sentence of role is fine when it carries context: "you are reviewing for the on-call engineer who will be paged" |
| 2 | **Missing terminal state** | "Look into the auth module." | The model can't tell when it's done, so it stops wherever it gets tired. | Write "This ends in a report / a PR / one recommendation". If it still stops early, add block B2 |
| 3 | **Buried ask** | Six paragraphs of background, then the actual request | The ask gets less weight than the backstory, and scanning readers miss it. | State the deliverable in the title, so the ask comes first. Keep the context short, with the task right after it |
| 4 | **Two jobs in one prompt** | "Review it, fix everything, then write the PR description" | Stages contaminate each other, and there's no point where you can steer. | Chain prompts with a checkpoint between them (README → Hybrids) |
| 5 | **Stale boilerplate** | Stack, commands, and env notes pasted into every prompt | It drifts out of date and bloats every task. | Move it to `CLAUDE.md`. In the prompt, keep only what the repo's own files don't say |

## Instruction smells

| # | Smell | Looks like | Why it fails | Fix |
|---|---|---|---|---|
| 6 | **Synonym stacking** | "Dig deeper, verify, validate, review, critique, question" | Six words for one instruction, with no order, depth, or stopping point. | Say the goal and the constraints once. Where order matters, add block B4 |
| 7 | **Vague quality adverbs** | "Thoroughly," "carefully," "properly," "deeply," "robust," "best practices" | Ungradeable. Every model already believes it's doing this. | Replace each one with the check that would prove it |
| 8 | **Wish instructions** | "Don't hallucinate." "Be accurate." "Use facts." | You can't command a model out of hallucinating. | Add block B5: cite `file:line`, or label the claim `(recalled, unverified)` or `undetermined` |
| 9 | **Negative-only rules** | "Don't use library X." | The model grabs the nearest neighbor, which may be worse. | Say what to do instead: "Use Y; don't use X because…" |
| 10 | **Rule without reason** | "Never touch the `shared/` folder." | Brittle. The model can't generalize to cases the rule didn't list. | Add one clause of why: "…it's shared with another team's release." |
| 11 | **Shouting** | ALL CAPS, "CRITICAL!!!", "YOU MUST ALWAYS" | Recent models overreact and apply the rule everywhere, including where it doesn't fit. | State it once, calmly, with the reason |
| 12 | **Politeness padding** | "If you could possibly try to maybe…" | Noise, and it can turn a hard rule into a suggestion. | Plain imperative sentences |
| 13 | **Rule far from its target** | A rule about section 6 written at the top | Long prompts leak their opening rules. | Put the constraint next to what it constrains; for a critical boundary, add block B3 and its closing reminder |

## Scope & permission smells

| # | Smell | Looks like | Why it fails | Fix |
|---|---|---|---|---|
| 14 | **Implied permission** | "Enhance the component library." | Could mean propose or edit. Those two readings produce completely different sessions. | Say what must not be done, and why. If that isn't enough, add block B3, which names the mode: read-only / propose-only / write within `<scope>` |
| 15 | **Hidden constraints** | You know "no new dependencies" but didn't say it | The model can't respect a constraint it was never told. | State the constraint in the context and the non-goal beside the task |
| 16 | **Open-ended ask** | "Find any issues." | Finding inflation: forty findings, six real, all with the same weight. | Require a concrete failure scenario. A finding without a failure scenario is downgraded, not dropped. Drop only what you disproved. Add block B5 for that bar and block B8 for a severity enum |
| 17 | **Kitchen-sink context** | Every file pasted "just in case" | Dilutes attention. The important 5% gets the same weight as the rest. | Curate, and point to paths instead of pasting. If the scope is large, add block B23 |
| 18 | **Stale pasted snapshot** | Code pasted into the prompt that has changed since | The model reasons about code that no longer exists. | Point at the path so it reads the live file |

## Control-flow smells

| # | Smell | Looks like | Why it fails | Fix |
|---|---|---|---|---|
| 19 | **Unbounded loop** | "Keep improving until it's perfect." | No termination condition: you get an endless spiral or a faked "done." | For findings, add block B7: one bounded pass, then stop. For finished work, add block B30: a pass budget |
| 20 | **Unbounded questions** | "Ask me if anything is missing." | Stalls on question 1 instead of doing the other 90%. | Add block B10: do everything unblocked first, and batch questions with default assumptions |
| 21 | **No failure path** | Nothing about what to do when blocked | One snag collapses the whole deliverable, or gets silently skipped. | Write "If blocked, finish the rest and list what you skipped and why." If that isn't enough, add block B11 |
| 22 | **"Done" undefined** | "Implement the feature." | Done means whatever the model decided it means, often "it compiles." | Write "Done when" with one command or condition. If that isn't enough, add block B13 |

## Output & judgment smells

| # | Smell | Looks like | Why it fails | Fix |
|---|---|---|---|---|
| 23 | **Survey request** | "What are my options for X?" when you need to decide | A balanced pros/cons list that decides nothing. | "Recommend one. Here are my ranked criteria." (sample 05) |
| 24 | **Undefined labels** | "Rate each high / medium / low." | Everything becomes medium. Labels without definitions are noise. | Define each level against *your* situation. Add block B8 |
| 25 | **Example contradicts rules** | Rule says ≤5 lines; the example has 12 | Examples win over rules, every time. | Make every example obey every rule, or label it "format only". Block B20 has the rules |
| 26 | **Reasoning theater** | "Think step by step and show all your reasoning in the answer." | The output fills up with narration. You wanted the conclusion and the evidence. | Ask for the conclusion + evidence; request reasoning only where you'll audit it |

## Design smells

| # | Smell | Looks like | Why it fails | Fix |
|---|---|---|---|---|
| 27 | **Vague look** | "Make it look modern and clean." | Everyone's "modern and clean" is the same safe average, so you get a generic look. | Add block B25: a direction mode, with references and one anti-reference |
| 28 | **Happy-path brief** | "Design the checkout screen." — with sample text, three items, and a fast network | Real screens are often empty, loading, failing, or overflowing. Those states never get designed. | Add block B26: a state table with real content and worst cases |
| 29 | **Pixel-perfect copy** | "Make it pixel-perfect to the Figma." when the app has components | You get hardcoded values and home-made widgets instead of the parts the app already has. | Add block B27: map every element to a real part first, and flag anything new |
| 30 | **Endless tweaking** | "Keep tweaking until I like it." | There's no finish line, so rounds never end, and each round can undo the last. | Add block B28: a round budget, numbered feedback, and a sign-off checklist |
| 31 | **Numberless system design** | "Design a scalable notification system." | "Scalable" with no numbers can't be checked, so any design looks right. | Numbers first, with the math shown (sample 21) |
| 32 | **Everything diagram** | "Draw the architecture." | One diagram tries to answer every question and answers none. | One question per diagram (sample 22) |

## Autonomy & completion smells

| # | Smell | Looks like | Why it fails | Fix |
|---|---|---|---|---|
| 33 | **Ask-first reflex** | "Check with me before each step." A stop at the end of every phase. | Every stop is a round trip. Most of them ask what the code already answers, so the run takes a day of your attention. | Add block B29: stop only for what the evidence can't settle or can't be undone, and log the other decisions. For planned checkpoints, add block B19 |
| 34 | **Silent assumption** | "Don't ask me, just do it." — with no rule for how to decide | The gaps get filled with guesses that read like facts: a path that doesn't exist, a flag that was never there. | Add block B29: look it up, then follow what's there, then take the choice cheapest to undo and mark it ASSUMED. Log every decision |
| 35 | **Stale evidence** | "Tests pass" — run before the last three edits | The proof is for code that no longer exists, so the "done" is really about an earlier version. | Say "run after your last change" in the done line. For several checks, add block B13 |
| 36 | **Unfalsifiable done** | "Done when the code is clean and well tested." | Nothing on the list can fail, so every run ends "done". | Every done line names its own check: a command, a count, a file. Block B13 has examples |

---

## The three most expensive smells

If you only fix three things in a prompt, fix these. They cause the most wasted sessions:

1. **#14 Implied permission.** It decides whether you get a report or a surprise diff.
2. **#19 Unbounded loop.** It decides whether the session ends.
3. **#16 Open-ended ask.** It decides whether the output is triage or a pile.
