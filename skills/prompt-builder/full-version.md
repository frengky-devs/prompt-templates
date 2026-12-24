# The full version

Read this when a trigger in `SKILL.md` is true, or the user asked for the full version. It adds to
the Build steps; it doesn't replace them.

## Assemble

1. **Read** the "Full version" in the shape's sample, the trigger table in `blocks.md`, and the full
   text of each block the trigger calls for:

   | Trigger | Blocks to read |
   |---|---|
   | The run is unattended | B29, B21, and B17 for the commands it may run |
   | An action can't be undone | B19, with a stop before that action |
   | Several agents share the work | B21, and `<parallelism>` in sample 17 |
   | The prompt will be reused | B8, and B20 if the format must not drift |

   Add another block only for a failure the request or the Run log names.
2. **Probe a little more:** the remotes, and how many files or items the task covers. Note the
   commands you ran and today's date (`date +%F`) for the header. Stop at about 20 calls.
3. **Start from the sample's text**, not a blank page. Fill each placeholder from a probe or the
   user's words. Delete the `<<optional>>` lines you don't need, and write each one you keep as a
   plain instruction. Keep each rule next to what it governs.
4. **Trim once.** Delete each section that neither the trigger nor a named failure calls for, even
   when the sample has it.
5. **Save it**, as "Saving a prompt" in `SKILL.md` says. Go through the pre-send checklist in
   `prompt-template.md` once. The report also names the trigger, the blocks, and each stop with its
   reason.

A chain goes in one file, as Part 1 and Part 2. Put a stop between them only where the user's
decision changes the next part.

## Defaults

`blocks.md` has the full text of each block.

- **Done (B13), always.** Every line names its own check: a command, a count, or a file to open. The
  evidence comes from after the last change. If you can't say how a line would fail, rewrite it.
- **Phases (B4):** give the goal and the constraints. Write phases only where one stage must finish
  before the next starts.
- **Self-check (B7):** for review, audit, and decide shapes. Not for build tasks, where the tests are
  the check. A finding without a failure scenario is downgraded, not dropped. Drop only what the run
  disproved.
- **Uncertain facts (B5, B9):** uncited claims are labelled `(recalled, unverified)` or
  `undetermined`, never stated as fact.
- **Stops (B19, B29):** only before a step that can't be undone or that leaves the machine, or where
  the choice is the user's to make. Two at most by default. Keep only the stops that apply to this
  task, and make every other checkpoint a report.
- **Autonomy (B29)** for an unattended run. Then leave out B10, because B29 already parks questions
  with a default. The "How to run" line names the commands to allow before starting. Otherwise the
  first permission prompt stops the run.
- **Continuity (B21)** when the work spans sessions. The handoff names the next step and the sample
  and input files for its prompt.
- **Improvement passes (B30)** only when the user asks for them, and never on a read-only task.
