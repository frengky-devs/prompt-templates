# Sample 22 — Diagram

- **Shape:** "draw diagrams that each answer one question"
- **Core blocks:** B1 B2 B3 B4 B5 B7 B8 B12 B13
- **Often add:** B14 Sources · B15 Glossary · B19 Checkpoints · B25 Visual direction
- **Examples:** how a request moves through the system, what the parts are and how they connect,
  the states an order goes through, the data model, what runs where.

**The failure mode this shape always has:** one giant diagram of everything. Boxes that don't match
anything real, arrows with no labels that mean different things in different places, a whole
service drawn next to a single class, crossing lines, tiny text, and colors that are only decoration.
The fix: **one question per diagram, one zoom level, a size budget, a real source for every box and
arrow, labeled arrows, and a legend.**

**Comes after:** sample 21 (its list of diagrams needed), or sample 07 when you're explaining a
system that already exists.

---

## Short version

On-call engineers need to see where a merged infrastructure change is on its way to the edge servers.

```
Draw how a merged config change reaches the edge servers — one Mermaid diagram

Context: On-call engineers open this when a change is merged but not live. They know Terraform. They do
not know that two queues sit between the merge and the servers. `docs/deploy.md` is out of date: it leaves
out the approval step. Trust `.github/workflows/apply.yml`, `terraform/edge/` and `scripts/rollout.sh`.

Task: Draw one sequence diagram that answers "Where is my merged change right now?" Use 8 participants and
15 arrows at most. Label every arrow. Add a legend. Under the diagram, name the log or the command that
shows whether each step has passed.
This ends in `docs/diagrams/edge-rollout.md`.

Write only that file, because another team owns `docs/deploy.md`.
Cite file:line for every participant and arrow, in a table under the diagram. Draw a step you cannot find
in the files as a dashed arrow with a note. Do not leave it out, because an engineer would look in the
wrong place.

Done when `mmdc -i docs/diagrams/edge-rollout.md -o "$(mktemp -d)/edge.svg"` exits 0 after your last
change (`mmdc` is installed), and every participant and arrow has a row in the table.
If you are blocked on one step, finish the others. List what you skipped and why.
```

Swap the question, the readers, the files to trust, the stale doc, and the output path.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Draw diagrams for <<REQUIRED: the system or topic>>.
This ends in diagrams that each answer one question, render cleanly, and give a source for every box.

<context>
Subject: <<REQUIRED: the system, a repo path, or a doc>>
Sources to read: <<REQUIRED: code paths, docs, a design doc from sample 21>>
Readers: <<who will look at these, and what they already know>>
Where they'll live: <<e.g. the README | docs/ | a slide>>
Me: <<REQUIRED: role, and how well I know this system>>.
</context>

<tool>
Draw with: <<pick one: Mermaid (default) | your own pipeline>>
<<If your own pipeline: its source format (e.g. JSON files in `diagrams/src/`) and its
check command (e.g. `make check`).>>
Write only the diagram files, at <<path>>. Don't change anything else.
</tool>

<diagram-questions>
The questions these diagrams must answer — one diagram per question:
1. <<e.g. "How does an uploaded file reach the search index?">>
2. <<...>>
<<Or: "Propose the questions from the sources, and show me the list before drawing.">>
</diagram-questions>

<diagram-rules>
- One question per diagram. The title is the question.
- Pick the type that fits the question: parts and connections → flowchart; steps in order →
  sequence; states → state diagram; data → ER diagram.
- One zoom level per diagram: the whole system, one service, or one component. Don't mix them.
- Size budget: about <<12>> boxes and <<15>> arrows. Over budget → split it into two diagrams.
- Every box and arrow is something real. Draw anything you're unsure of as dashed, with a note.
- Every arrow has a label. A legend says what each arrow style means — e.g. call, message, data.
- Labels are short (about 4 words) and use the same names as the code and the glossary.
- Choose the direction (left to right, or top to bottom) that avoids crossing lines. Group boxes by
  real boundaries: repo, process, or network.
- Use color only where it means something, and say what in the legend.
</diagram-rules>

<phases>
Phase 0 — The question list
  For each question: the diagram type and the zoom level.
  <<optional: Stop and show me the list before drawing.>>

Phase 1 — Inventory
  For each diagram: its boxes and arrows, each with its source (`file:line` or doc §).

Phase 2 — Draw
  Within the budget, with a legend.

Phase 3 — Render, then check your own work (once)
  It must parse: <<your pipeline's check command | `mmdc` if it's already installed — don't install
  tools without asking | a Markdown preview>>.
  Then look at the rendered result once, at normal zoom: crossing lines, overlaps, text you can't
  read. Fix what you find. Remove anything the title question doesn't need.
</phases>

<output>
For each diagram:
1. The title question
2. The diagram source: a Mermaid block, or your pipeline's file
3. | Box or arrow | What it is | Source (file:line or doc §) |
4. The legend
5. Assumptions: the dashed parts, and why
6. The facts this diagram depends on — what to check again when the code changes
After the last diagram: anything not covered, one line each.
</output>

<done>
Deliverable
- [ ] Every diagram's title is its question, and one sentence under it gives the answer it shows
- [ ] Every diagram's box and arrow count is within budget, or it was split, with the reason
Evidence — run after your last change
- [ ] `<<check command>>` renders every diagram. Show its last lines
- [ ] Every box and arrow has a row in table 3, with its source
Scope held
- [ ] `git status --short` shows only <<path>>
Left clean
- [ ] No test renders or unused diagram files are left in <<path>>
Honest record
- [ ] Each diagram is DONE | DONE WITH CAVEATS | PARTIAL | BLOCKED | NOT STARTED; unchecked: undetermined
</done>

<rules>
Don't draw one diagram of everything.
Don't draw boxes for things that don't exist.
Don't leave arrows unlabeled.
Don't use color just to decorate.
If you're blocked on one diagram, finish every other diagram in full. List the blocked one at the
end, with why, what you tried, and the command or access I'd need.
</rules>
```
