# Does it work?

On three small tasks, what the prompt said mattered more than how it was laid out. An engineer's
unstructured notes scored as well as this library's prompts, give or take half a point.

## What was measured

Three tasks on a small Python project with planted problems:

- **Review:** find 6 planted defects without reporting 3 pieces of correct code that look wrong.
- **Debug:** explain a test that fails only in some test orders, with a false lead nearby.
- **Build:** add a small command-line option that meets 4 acceptance criteria.

Each task was given in four prompt styles:

- **Unaided:** the two lines an engineer would type.
- **Notes:** what the engineer wants and knows, with no structure.
- **Long:** the library's earlier full-length prompts.
- **Short:** the library's short prompt. The review one also carried a self-check block.

Each style ran twice per task: 24 runs, each a separate Claude Sonnet agent on a fresh copy. Three
blind judges scored them against a hidden key.

## Results

| Task | Prompt style | Mean score (of 30) | Prompt lines | Mean answer words |
|---|---|---|---|---|
| Review | Unaided | 30 | 2 | 509 |
| Review | Notes | 29 | 17 | 891 |
| Review | Long | 29.5 | 113 | 1,636 |
| Review | Short | 29 | 24 | 939 |
| Debug | Unaided | 23 | 2 | 258 |
| Debug | Notes | 30 | 14 | 604 |
| Debug | Long | 30 | 109 | 1,300 |
| Debug | Short | 29.5 | 19 | 893 |
| Build | Unaided | 24 | 2 | 292 |
| Build | Notes | 30 | 17 | 365 |
| Build | Long | 30 | 111 | 739 |
| Build | Short | 30 | 20 | 404 |

## What it shows

1. **Missing context cost the most.** Both unaided debug runs applied a fix when a diagnosis was
   wanted. Both unaided build runs fell short on three criteria they were never given.
2. **Structure did not improve correctness here.** Every review run found all 6 defects and every debug run
   proved the root cause, whatever the prompt. The unaided review scored highest.
3. **Length bought extras here, not correctness.** Long prompts produced more valid extra findings and more
   tests, and the only false finding. Their answers were the longest, and in the review the hardest to
   act on: 3 of 5, against 4 for short and 5 for unaided.
4. **The short prompt had small misses.** Both short reviews ranked severity only partly well, as did
   both notes reviews. One short debug run never ruled out the false lead.
5. **The short prompt was tidier than notes in debug.** Both notes runs left scratch files beside
   the project; the short and long ones left none.

## What it does not show

This was one model, one small project, two runs per cell, and attended single-session tasks. Most
scores sit near the ceiling, and differences of a point are noise. Nothing here tests what the full
versions are for: long unattended runs, several agents, or actions that can't be undone.

## What it means for the library

The short prompt is the default, and blocks are add-ons. The guidance starts with what the repo
cannot tell the agent, because that is what earned points.

## Raw material

The prompts and scores are not published here: they are tied to a throwaway test project.
