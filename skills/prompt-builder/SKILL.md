---
name: prompt-builder
description: >-
  Writes a ready-to-run prompt from the prompt template library this skill belongs to: a short
  prompt by default, filled with facts checked in the project, and a longer one when the run needs
  it. Use whenever the user wants a prompt written, drafted, improved, or continued for Claude Code
  or another agent — "write a prompt for…", "make a prompt to audit / review / debug / build /
  migrate / design…", "turn this into a prompt", "the prompt for the next session", "next-step
  prompt", "improve this prompt", "use my templates", "/prompt-builder" — even when they don't
  mention the templates. Also use when a long run ends and the user wants a follow-up prompt, and
  when the user asks for written briefs for several agents. It only writes prompts and briefs. It
  does not carry out the task a prompt describes, and it does not start agents.
---

# Prompt builder

Turns a task into a short prompt, ready to paste into a fresh session. It checks the facts first
and puts them in.

**Library root**, written `<library>` below: the folder two levels above this skill's own folder.
Find it once, at the start, and use the full path for every library file and script:

```bash
cd -P "${CLAUDE_SKILL_DIR}/../.." && pwd -P && ls blocks.md
```

`-P` follows the link when the skill is installed as one. If that variable isn't filled in, use the
folder this file was loaded from. If `blocks.md` isn't there, ask the user for the library's path.

**The library is the data, and this skill is the steps.** Read the library files each time. Don't
work from what you remember of them.

## Four modes

Pick one from the request. Don't ask which. For every mode but Build, read its file next to this
one first. Don't read the others.

| Mode | The user has | You produce | Read |
|---|---|---|---|
| **Build** | a task in words | a new prompt | this file |
| **Improve** | an existing prompt (pasted, or a path) | a diagnosis and a rewrite | `improve.md` |
| **Continue** | a run that just ended | Log the last run, then write the next prompt | `continue.md` |
| **Delegate** | one job to split across agents | a role file and a brief per agent; then you stop | `delegate.md` |

A message for a session that is *still running* ("tell the running session that…") is Build with
shape 23, course-correct.

## Rules for every mode

- **Don't interview.** Probe before you ask: the repo, git, the files the user named, the project's
  `CLAUDE.md`, earlier prompts. Ask only when probes can't find a fact *and* a wrong guess would make
  the prompt useless. Ask everything in one message, with your default for each question.
- **Every fact comes from one of three places:** the user's words, a probe you ran today, or a
  library default. Never make one up: the run will trust an invented path, command, version, or
  count. Where a fact is missing, use the choice that is cheapest to undo and list it under "Check
  before sending".
- **Probes are read-only.** No edits, commits, installs, or builds that write files. The only files
  you write are prompts, their Run logs, and in Delegate mode role files and briefs. Leave them
  uncommitted.
- **Short is the default.** Use a shape's full version only when a trigger is plainly true or the
  user asks for it:
  - the run is unattended
  - an action in it can't be undone
  - several agents share the work
  - the prompt will be reused

  Say which trigger applied, in one line: "Full version, because the run is unattended." A big task
  is not a trigger. Neither is a guess that the run might go wrong.
- **Add a block only for a named failure:** one the user's request describes, or one in the prompt's
  Run log. Add that block and no other.

## Build

1. **Size it first.** Check the four triggers. None is true: write a short prompt. One is true: say
   which, then read `full-version.md`, next to this file, and follow it where it adds to these steps.
2. **Pick one shape** from the Shapes table in the library's `README.md`. If the task has two "this
   ends in…" lines, write one prompt per stage and give them in order.
3. **Read two things:** the short prompt section of `prompt-template.md`, with its wording rules, and
   the "Short version" in the shape's file in `samples/`. Skip the rest of both files.
4. **Probe the project, only for the facts that change the prompt's shape** or fill one of its lines:
   - the target exists, and where
   - the branch and the working tree (`git status --short`, `git log --oneline -10`)
   - the build and test commands, from `CLAUDE.md`, `Makefile`, `package.json`, or the like
   - earlier prompts, reports, and progress files about the same task

   Aim for ten calls or fewer. Don't look for the bugs yourself: the run reads the code again anyway.
5. **Write it.** 10–15 lines, 20 at most, in the order the short prompt section gives. Leave out
   what the agent can read in the repo. Leave no `<<…>>` marker in.
6. **Trim once.** Delete every line that nobody could score the output against, unless it is context
   the agent can't find in the repo.
7. **Deliver it in chat**, in one code fence, with no header and no file. Under it, put a "Check
   before sending" line for each assumption, or nothing if you made none. Save it only when the user
   asks to keep it, or when it is a full version.
8. **Don't run it** unless the user asks. If they say "run it here", the run ends at the prompt's own
   done line. If the prompt is a saved file, add the run's row to its Run log.

### Example

````
Request: "Write a prompt to make `seedbank import` skip bad rows instead of dying.
Curators load 50,000-row files, so a partial import beats a crash."

Probes: `git status --short` → clean, on `main`. `grep -rn "def import_rows"` →
`seedbank/importer.py:88`. `Makefile` → `make test`. `README.md` → "other tools read these columns".

```
Make `seedbank import` skip bad rows — one commit

Context: one malformed row aborts the whole import, in `import_rows` (`seedbank/importer.py`).
Curators load 50,000-row files, so a partial import beats a crash.
Task: skip each bad row, and print its line number and the reason to stderr.
This ends in one commit on a new branch, `import-skip-bad-rows`.
Do not change the CSV column names, because other tools read them.
Done when `make test` passes with a new test that imports 5 rows, 2 of them bad, and keeps 3.
If you are blocked on one part, finish the rest. List what you skipped and why.
```

Check before sending: I assumed a commit on a new branch, not on `main`.
````

## Saving a prompt

Save in the project the prompt is for. Take the first that applies:

1. the place the user names, or the place the project's `CLAUDE.md` names for prompts, briefs, or plans
2. the project's existing prompts folder, at its root or in its notes folder
3. `prompts/` at the project root. Create it on first use, and say in the report that it is new and
   not committed.

If there is no project, ask where to save.

**Never save inside `<library>`** when its path is under a plugin cache (a `plugins/cache/` folder), or
when it isn't the git work tree the user is working in. An update replaces a plugin's folder, and
the saved prompts go with it.

Name the file `<what-it-does>.md`. If the name is taken, add `-2`. Use the format in the saved file
section of `prompt-template.md`: the title, the header, the "How to run" line, the prompt in a fence,
and the Run log. Keep the field names as they are, and leave out a header line that
doesn't apply. For a short prompt, "Made from" says "sample NN, short version".

Then run `bash <library>/scripts/lint-prompt.sh <full path of the file>`. Fix every FAIL. Fix each
WARN unless it is deliberate. Report the path, the shape, and the "Check before sending" list, in 15
lines at most.
