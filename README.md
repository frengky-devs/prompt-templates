# Prompt Templates

Short prompts for real work, and add-ons for when a short prompt is not enough. It is for people who
hand tasks to a coding agent such as Claude Code: reviews, audits, builds, migrations, long
unattended runs.

What's in it:

- **The short prompt**: 10–15 lines that say what matters, what to do, what not to touch, and when it
  is done. Start here.
- **30 blocks**, numbered B1 to B30: add-ons of a few lines, each preventing one named failure.
- **23 sample skeletons**, one per kind of task, each with a short and a full version, plus one
  worked before-and-after.
- **36 prompt smells**, each with its fix.
- **A Claude Code skill** that builds a prompt from all of this when you say "write a prompt for …".
- **Two scripts**: one lints a filled prompt, the other keeps the library consistent with itself.

Everything is plain markdown and bash. Nothing to install unless you want the skill.

## What a difference looks like

The prompt most people write:

```
Review the auth module thoroughly and fix any issues you find.
```

It doesn't say what matters, what counts as an issue, or when to stop. The same task as a short prompt:

```
Review `auth/` — findings report.

Context: `auth/` signs users in and issues session tokens. Since the last release, some users are
signed out at random. Clock drift between servers is already ruled out.
I am optimizing for correctness first, then for a small fix.

Task: review `auth/` and report what is wrong. This ends in a report.
Do not edit or commit, because I will pick which findings to fix.
Cite file:line for every claim; label what you recall but did not read.

Done when every finding has a file:line, and a failure scenario (this input, this wrong result) or
the label "minor".
If blocked, finish the rest and list what you skipped and why.
```

[Sample 00](samples/00-before-after.md) walks through a longer rewrite, line by line.

## Quick start

1. **Copy** the [short prompt](prompt-template.md#1-the-short-prompt). For an example closer to your
   task, open its sample in the [Shapes](#shapes) table and copy the short version.
2. **Fill** every `<<…>>` marker, and delete the lines that don't apply. The lines that pay are the
   ones that say what the repo cannot tell the agent: what matters, what is known, what was ruled out,
   and what must not be touched and why.
3. **Send it.** Add a block first only when you already know the failure it prevents has happened to
   you ([the add-on rule](blocks.md)).
4. **Optional, for a prompt you save:** run `bash scripts/lint-prompt.sh <file>`. It checks form only,
   not whether the prompt asks for the right thing.

If it missed, find the failure in [`prompt-smells.md`](prompt-smells.md) and add the block its fix
names. For an unattended or high-stakes run, start from the full version in your shape's sample.

Already have a prompt? Use [sample 18](samples/18-prompt-improver.md) to diagnose and rewrite it. Or let
Claude Code write one: see [the prompt-builder skill](#the-prompt-builder-skill).

## Does it work?

On three small tasks, context mattered more than structure: an engineer's unstructured notes scored
within half a point of this library's prompts, short or long. On two of the three, the
two-line prompts lost points for what they left out. [`docs-results.md`](docs-results.md) has the numbers
and their limits.

## Shapes

Prompts differ by **task shape**, not by topic. A code review of a Go library and a code review of a
Terraform module need the same prompt. An audit and a review need different ones.

Each sample has a short version to start from and a full version. "Core blocks" are what the full
version is made of, and "Often add" are the add-ons that shape most often needs.
[`blocks.md`](blocks.md#contents) lists every block and what it is for.

| # | Shape | Core blocks | Often add | The failure it defends against |
|---|---|---|---|---|
| 01 | [Audit / inventory](samples/01-audit-inventory.md) | B1 B2 B3 B4 B5 B6 B8 B9 B11 B13 | B17 B24 | Answering from memory instead of probing |
| 02 | [Code review](samples/02-code-review.md) | B1 B2 B3 B4 B5 B6 B7 B8 B9 B11 B12 B13 | B14 B15 B23 | Finding inflation — 40 findings, 6 real |
| 03 | [Debug / diagnose](samples/03-debug-diagnose.md) | B1 B2 B3 B4 B5 B7 B8 B9 B12 B13 | B17 B19 B24 | Patching a plausible cause without reproducing |
| 04 | [Build / implement](samples/04-build-implement.md) | B1 B2 B3 B4 B6 B8 B10 B12 B13 | B19 B20 B21 B26 B29 | Silent scope drift + big-bang delivery |
| 05 | [Decide / compare](samples/05-decide-compare.md) | B1 B2 B5 B6 B7 B8 B9 B10 B12 B13 | B16 B24 | A balanced survey that recommends nothing |
| 06 | [Plan / migration](samples/06-plan-migration.md) | B1 B2 B3 B4 B6 B8 B10 B11 B13 | B16 B19 B21 | Stages that can't ship or revert alone |
| 07 | [Research / explain](samples/07-research-explain.md) | B1 B2 B3 B5 B8 B9 B12 B13 | B15 B16 B23 | Textbook prose that doesn't separate spec from *your* code |
| 08 | [Refactor plan / scope](samples/08-refactor-scope.md) | B1 B2 B3 B4 B5 B6 B7 B8 B12 B13 | B19 B21 | Unbounded blast radius; bug fixes folded into refactors |
| 09 | [Write / communicate](samples/09-write-communicate.md) | B1 B2 B3 B8 B12 B13 | B14 B16 B18 B20 | Written for the author, not the reader |
| 10 | [Test strategy](samples/10-test-strategy.md) | B1 B2 B3 B4 B6 B8 B12 B13 | B17 B20 | Tests that can't fail; testing the implementation |
| 11 | [Security / threat model](samples/11-security-threat-model.md) | B1 B2 B3 B4 B5 B7 B8 B9 B11 B12 B13 | B15 B18 B23 | Generic checklist dump with no reachable path |
| 12 | [Incident response](samples/12-incident-response.md) | B1 B2 B3 B4 B5 B8 B12 B13 | B16 B17 B18 B19 | Root-cause hunting while users are still down |
| 13 | [Performance](samples/13-performance.md) | B1 B2 B3 B4 B5 B8 B12 B13 | B17 B24 | Optimizing without measuring |
| 14 | [Transform / port](samples/14-transform-port.md) | B1 B2 B3 B4 B5 B7 B8 B12 B13 | B15 B20 B24 B26 | Compiles, looks idiomatic, silently changed behavior |
| 15 | [Data analysis](samples/15-data-analysis.md) | B1 B2 B3 B4 B5 B7 B8 B9 B12 B13 | B15 B18 | A confident number from a wrong query |
| 16 | [LLM feature prompt](samples/16-llm-feature-prompt.md) | B1 B2 B3 B4 B7 B8 B12 B13 | B16 B18 B20 B24 | Tuned on two happy examples, no evals, no fallback |
| 17 | [Long-running agent](samples/17-long-running-agent.md) | B1 B2 B3 B8 B11 B12 B13 B21 B29 | B17 B19 B22 B30 | Drift, lost context, "done" without evidence, stopping to ask what the code answers |
| 18 | [Prompt improver](samples/18-prompt-improver.md) | B1 B2 B4 B8 B12 B13 | B20 | A rewrite that's longer but not better |
| 19 | [Claude Design](samples/19-claude-design.md) | B1 B2 B4 B7 B8 B10 B12 B13 B25 B26 B28 | B3 B5 B16 B20 B27 | Generic look, happy path only, can't be built, endless rounds |
| 20 | [UI in code](samples/20-ui-in-code.md) | B1 B2 B3 B4 B5 B8 B12 B13 B19 B25 B26 B27 B28 | B17 B20 B24 | Copying pixels instead of using parts |
| 21 | [System design doc](samples/21-system-design-doc.md) | B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B12 B13 B19 | B14 B15 B16 B24 | No numbers, one option, drifts from the code |
| 22 | [Diagram](samples/22-diagram.md) | B1 B2 B3 B4 B5 B7 B8 B12 B13 | B14 B15 B19 B25 | One giant diagram of everything |
| 23 | [Course-correct](samples/23-course-correct.md) | B2 B3 B8 B13 B14 B21 | B5 B19 B22 B29 | The message replaces the plan, or is lost at the next compaction |

Some situational blocks are core for a shape, because there their trigger always applies: the design
blocks B25, B26 and B28 for 19, all of B25–B28 for 20, and B21 and B29 for 17, where running on its
own is what the shape is. Shape 21 uses none of the design blocks, and 22 adds B25 only when the
look matters.

[Sample 00](samples/00-before-after.md) isn't a shape. It's a typical weak prompt, diagnosed and
rebuilt. Read it first if the blocks feel abstract.

## The prompt-builder skill

[`skills/prompt-builder/`](skills/prompt-builder/SKILL.md) is a Claude Code skill that runs this
library for you. It has four modes:

- **Build**: a task in words becomes a [short prompt](prompt-template.md#1-the-short-prompt) in chat.
  It uses a shape's full version only when a trigger is plainly true, or when you ask for it.
- **Improve**: an existing prompt gets sample 18's diagnosis and a rewrite.
- **Continue**: when a run ends, it checks what the run left behind against the repo and writes
  the next prompt in the chain.
- **Delegate**: a coordinator splitting one job across agents gets a role file and a brief per
  agent, saved in the project, with non-overlapping file scopes and a shared contract. It writes
  the briefs and stops. Asked to run the delegation too, the coordinator commits the contract
  first and re-checks every agent's result.

A full version, or any prompt you ask to keep, is saved in the project it is for: in its
prompts folder, or a new `prompts/` at its root. The file ends with a **Run log**, and the Continue mode
fills it in from what the run actually did.

It checks facts before it asks you anything. It writes into the prompt only what you said, what
it checked, or a library default, and it lists each assumption under "Check before sending". It
reads the library at run time, so a new block or sample reaches it without editing the skill.

Install it once, from the library root. It's a link, so the library stays the only copy:

```bash
mkdir -p ~/.claude/skills && ln -sfn "$PWD/skills/prompt-builder" ~/.claude/skills/prompt-builder
```

Or install it as a Claude Code plugin, which needs no clone:

```bash
claude plugin marketplace add frengky-devs/prompt-templates
```

```bash
claude plugin install prompt-templates@prompt-templates
```

[`skills/prompt-builder/README.md`](skills/prompt-builder/README.md) has both routes in full.

## Hybrids — chain, don't merge

If a prompt has two "this ends in…" lines, it's really two prompts. Chain them, with a checkpoint
(B19) where your decision changes the next step:

| Goal | Chain |
|---|---|
| Review, then fix | **02** → checkpoint: you pick findings → **04**, scoped to those findings only |
| Incident to postmortem | **12** (mitigate) → **03** (root cause) → **09** (postmortem) |
| Upgrade something old | **01** (what's there) → **05** (pick the target, if not obvious) → **06** (stage it) |
| Understand, then clean up | **07** → **08** |
| Port safely | **10** (characterization tests on the source) → **14** → run the same tests on the target |
| Harden a feature | **11** → **04** per accepted finding → **02** to verify the fixes |
| Ship an LLM feature | **16** → **04** → **10** (the eval set becomes the test suite) |
| Big mechanical change | **06** (plan) → **17** (execute unattended from the plan) |
| Prototype to code | **19** (design) → **20** (build it) → **10** (screenshot tests) → **02** (review) |
| Design a system | **07** (if something exists) → **21** → **22** (diagrams) → **11** (threat model) → **06** (stage it) → **17** (build it unattended) |
| Explain a system visually | **07** → **22** |
| Steer a long run | **17** running → new facts or decisions → **23** as its next message → it carries on |
| Keep a chain going | each run ends by writing its handoff (B21) → the prompt-builder skill, in Continue mode, checks it against the repo and writes the next prompt → a fresh session runs it |

Handing the output of one prompt to the next beats one mega-prompt: each stage is checkable, and a
bad stage doesn't contaminate the next one.

## Where each block should live

Not everything belongs in the prompt. Facts you repeat every time bloat prompts and drift out of sync.

| Content | Put it in | Why |
|---|---|---|
| Stack, build/test commands, repo layout, house style | Project `CLAUDE.md` | Every session in that repo needs it. Write it once. |
| Environment traps (B17), glossary (B15) | Project `CLAUDE.md` or memory | Stable across tasks |
| Your role, level, language, and tone preferences (B1, B16) | User-level `~/.claude/CLAUDE.md` | Applies to every project |
| A workflow you repeat — your review format, your debug protocol | A skill or slash command | Invoke by name, version it, share it |
| Mission, boundary, scope, output contract, checkpoints | The prompt | These actually change per task |

Once the stable parts live elsewhere, the per-task prompt shrinks to the parts that actually vary.
Turning a task into a prompt from this library is itself a repeated workflow, so it's a skill too:
[`skills/prompt-builder/`](skills/prompt-builder/SKILL.md).

## Prompt lifecycle

1. **Start from the short version of the closest sample**, not a blank page. (The prompt-builder skill
   does steps 1–2 and checks a saved prompt with [`scripts/lint-prompt.sh`](scripts/lint-prompt.sh).)
2. **Fill every marker, and delete the optional lines you don't use.** No `<<…>>` stays in the
   prompt. To keep the prompt, save it in the
   [saved-file format](prompt-template.md#4-the-saved-file), which has the Run log, and run
   `bash scripts/lint-prompt.sh <file>` on it. The script exits non-zero while a marker is unfilled.
3. **Run it** on the real task.
4. **Grade the output line by line against the prompt.** For each miss, find the line that should
   have prevented it and tighten *that line*. If no line covers it, add the block that does, next to
   what it governs. Don't pile new rules at the bottom: that's how prompts start to contradict
   themselves. Add a row to the prompt file's **Run log**: the date, the result, the line that
   failed, and the fix. The skill's Continue mode fills in this row for the run it follows.
5. **If it's reusable, test it on 2–3 different inputs**, including one awkward edge case. A prompt
   that only works on the case you wrote it for isn't a template yet.
6. **Save the improved version.** The Run log is its changelog. After about ten runs it shows which
   blocks earn their place: a block that no run ever needed can go.

**Filled prompts stay local.** `.gitignore` excludes everything in `prompts/`, because a filled prompt
describes your own project: its paths, branches, and plans. To version one, keep it in the project
it's about. What you commit here is a change to the library itself, such as a better sample or block.

## What's in the repository

```
templates/
├── README.md              ← you are here. Quick start, shapes, hybrids, lifecycle.
├── prompt-template.md     ← the short prompt, the full version, compact add-ons, saved-file format, pre-send checklist
├── blocks.md              ← the block library: 13 core + 17 situational add-ons, copy individually
├── prompt-smells.md       ← 36 prompt anti-patterns, each with its fix
├── docs-results.md        ← what was measured, what it shows, and what it doesn't
├── samples/               ← one sample per task shape, short and full version, plus a worked example (00)
│   ├── 00-before-after.md          a typical weak prompt, diagnosed and rebuilt
│   ├── 01-audit-inventory.md       what exists / what's missing
│   ├── 02-code-review.md           judge existing work
│   ├── 03-debug-diagnose.md        find why it broke
│   ├── 04-build-implement.md       write new code
│   ├── 05-decide-compare.md        pick between options
│   ├── 06-plan-migration.md        stage a big change
│   ├── 07-research-explain.md      understand something
│   ├── 08-refactor-scope.md        bound a cleanup
│   ├── 09-write-communicate.md     PR description, postmortem, update, README
│   ├── 10-test-strategy.md         write or plan tests
│   ├── 11-security-threat-model.md threat-model your own system
│   ├── 12-incident-response.md     production is broken right now
│   ├── 13-performance.md           make it faster / smaller / cheaper
│   ├── 14-transform-port.md        convert X → Y, behavior preserved
│   ├── 15-data-analysis.md         answer a question with SQL / data
│   ├── 16-llm-feature-prompt.md    design a production prompt + evals
│   ├── 17-long-running-agent.md    unattended / multi-session / orchestrated work
│   ├── 18-prompt-improver.md       diagnose and rewrite any prompt using this library
│   ├── 19-claude-design.md         a design, prototype, or deck in Claude Design
│   ├── 20-ui-in-code.md            turn a design into working screens
│   ├── 21-system-design-doc.md     design a system and write it up
│   ├── 22-diagram.md               diagrams that each answer one question
│   └── 23-course-correct.md        change what a running session is doing
├── .claude-plugin/        ← the plugin manifest
├── prompts/               ← your filled-in prompts. Local only: git ignores them
├── scripts/               ← run check.sh before committing a change to this library
│   ├── check.sh
│   └── lint-prompt.sh     ← quick checks on one filled prompt before you send it
└── skills/                ← Claude Code skills built on this library
    └── prompt-builder/    ← "write a prompt for …" → a filled prompt file
```

## Placeholder convention

- `<<REQUIRED: …>>` — the prompt degrades badly without this. Fill it.
- `<<optional: …>>` — improves the output, safe to delete. If you keep it, write it as plain text.
- `<<pick one: a | b | c>>` — choose one, don't leave the list in
- Any other marker, such as `<<source>>` or `<<Col>>` — a slot named after what goes in it. Replace it
  with your own value, or delete the line if it doesn't apply.

A saved, filled prompt contains no `<<…>>` markers at all, optional ones included: a model can't tell
whether a marked line is meant. The full versions in the samples are skeletons, so they keep theirs.

## Contributing

Issues and pull requests are welcome; run `bash scripts/check.sh` first. It needs only bash, grep, sed
and awk, and it exits 1 when a sample, a table, a count or a label no longer agrees with the rest.

## License

MIT. See [`LICENSE`](LICENSE).
