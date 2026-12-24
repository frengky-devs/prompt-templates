# Delegate

For a coordinator that splits one job across agents (subagents, or parallel sessions). Write the role
files and the briefs, then stop. The rules in `SKILL.md` hold here too. Read the cost rules and the
traps below before the first brief.

## Steps

1. **Split by files, not by topic.** Every agent owns a set of paths, and no two agents running at
   the same time own the same path. Shared files (lockfiles, config, the progress file) belong to the
   coordinator alone. If two pieces of work need the same file, run them one after the other, or
   leave that change to the coordinator.
2. **Settle the contract before the briefs.** That is whatever two agents both depend on: types, an
   API, a file format. Each brief points at its path. If it doesn't exist yet, don't write it: the
   report says what it must hold, and that it comes before any agent starts.
3. **Write a role file per agent**, where the project's agents live (e.g. `.claude/agents/<role>.md`):
   what it owns, what it never touches, how it reports.
4. **Write a brief per task**, in the project (e.g. `docs/briefs/<NN>-<role>-<task>.md`). A brief is a
   short prompt (Build steps 3–6 in `SKILL.md`) plus two parts:
   - **File scope:** the paths it may write, the contract's path, and the files to read. No commits,
     pushes, or installs, because agents that share a working tree commit each other's half-done
     files. If the contract has to change, the agent says so in its report and doesn't change it.
   - **Report**, always this shape: files changed · verify commands with their last lines · status per
     item (the closed list in B13) · decisions made alone · changes the contract needs.

   These two parts are what "several agents" calls for. Add a block only when another trigger is true
   or a failure is named. Past about 40 lines, the task is two tasks.
5. **Lint each brief** with `scripts/lint-prompt.sh`.
6. **Report and stop.** Give the paths, the order to start the agents in, the contract if it still has
   to be written, and the commands to allow. Don't start agents, commit, or edit project files.

## Running the delegation

Only when the user asks you to run it, not just to write the briefs.

1. **Write and commit the contract first**, if it doesn't exist. Then start the agents.
2. **Inspect every result.** An agent's "done" is not evidence. Run each verify command again, and
   read the diff against the brief's file scope. Give the review to a separate agent that didn't
   write the code and starts from the code, not from the author's summary. Accept it, send it back
   with the failing evidence, or take it over.
3. **Commit only what you accepted.** Nobody but the coordinator commits.

## Cost rules

Every agent re-reads its context from zero. Each rule below cuts that.

- **Usage first.** If the user has set a usage cap and usage is visible, check it before starting
  agents, and start none over the cap. Otherwise skip the check.
- **Do it yourself if it's small.** Five tool calls or fewer: that part is the coordinator's. No agent,
  no brief.
- **Name the reading.** The brief lists the 2-3 files (and sections) to read. Never "read the docs".
- **Name the screenshots.** Which views, which settings, six at most. None for text-only work.
- **Pass line in the first brief.** Exact checks and expected results, so work can't come back failing.
- **Send fixes back to the same agent.** It keeps its context; a new agent re-reads everything.
- **Pick the model per brief: Opus or Sonnet.** Opus for work that needs design or judgment, or
  that is costly to get wrong: a contract, an architecture change, a review of risky code. Sonnet
  for mechanical work with an exact pass line: renames, ports that follow a pattern, tests for
  code that exists, text and small checks. Unsure: Sonnet first, and send it back to Opus if it
  fails its pass line twice. The brief's header names the model and the reason in one clause.
- **Short report.** The fixed shape in step 4, 30 lines at most. Detail goes in a file.
- **Fresh coordinator at breaks.** When the coordinator's context passes about half, save the state to
  the project's notes and start a new session.

## Traps that cost real time

- `git worktree` needs at least one commit. A brand-new repo can't give agents worktrees until
  the coordinator makes the first commit.
- A subagent can't answer a permission prompt. Allow its commands before starting, or keep the
  work that needs them with the coordinator.
- Agents in the background can't ask the user anything. Their briefs park questions (B29 rung 4)
  and the coordinator decides or asks.
- In a shared working tree, an agent's temporary edit is live for every other agent. Mutation
  checks ("break the rule, see the test fail, put it back") and experiments go in a throwaway copy
  (`git worktree add`, or a copy of the folder), never in the shared files. Say so in any brief
  that asks for a mutation check.
- A test in one agent's scope that lists another agent's files (e.g. "every endpoint in
  the API schema has an example response") breaks whenever that agent adds a file. Either list
  such tests in the adding agent's brief, so the coordinator routes the follow-up at once, or keep
  the expected values next to the files they describe, in the adding agent's scope.
- Passing tests prove that something works or can be reached, not that it looks right. For
  anything the user will see, a brief's done line opens a screenshot of the real thing (not a
  hand-made fixture), and the reviewer's role says to do the same.
- Parallel agents running servers or browser tests collide on fixed ports. Make ports
  overridable (an environment variable) before running two such agents at once.
- The coordinator gates its own commits on the check: `npm run check && git commit …`, never
  `check; commit`.
- A change to something shared (e.g. an API schema used by a web client and a server) while another
  agent builds on it breaks that agent's work mid-task. Order such changes after the dependent
  work lands, and tell the dependent agent what is coming.
