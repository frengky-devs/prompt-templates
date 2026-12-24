# Sample 14 — Transform / Port

- **Shape:** "convert X to Y and keep the behavior"
- **Core blocks:** B1 B2 B3 B4 B5 B7 B8 B12 B13
- **Often add:** B15 Glossary · B20 Examples · B24 Recency · B26 States & content
- **Examples:** JS → TypeScript, class components → hooks, Objective-C → Swift, imperative views →
  declarative UI, REST client → GraphQL client, one build tool → another, one design-system
  version → the next.

**The failure mode this shape always has:** semantic drift. The output compiles and looks idiomatic,
but it silently changed behavior — a default value, null handling, threading, lifecycle, an
accessibility label, a fired analytics event, an edge case. The opposite failure is a line-by-line
transliteration that isn't idiomatic Y at all.
The fix: **inventory the source's behaviors before writing anything**, map each one to the target,
and finish with an item-by-item equivalence check. Any "lost" item blocks completion.

---

## Short version

A published JavaScript feed parser moves to TypeScript, and the files are converted where they are.

```
Convert `src/parsers/` from JavaScript to TypeScript — in place, same behavior

Context: These 9 files parse RSS, Atom and JSON feeds for a published npm package. Its users depend on the
exact return values, odd ones included: a missing date returns `null`, a missing title returns `""`.
`tsconfig.json` is ready, with `strict` on. I am optimizing for unchanged behavior first, then exact types.

Task: Before you edit a file, list its defaults, null handling and thrown errors. Then rename it to `.ts`
and add the types. Edit only `src/parsers/`.
This ends in commits on `ts-parsers` and a table: Behavior, Before (file:line on `main`), After
(file:line), Status. Status is same, intentionally different, lost, or undetermined.

Do not fix a bug you find, because users may depend on it. List it instead.
Do not change a test, because the tests are the proof that behavior held.
Do not use `any`, because it hides the null cases this work must keep.

Done when `npx tsc --noEmit` and `npm test` pass after your last commit, the table has no "lost" row, and
`git diff --stat main..HEAD` lists only files under `src/parsers/`.
If you are blocked on one file, finish the others. List what you skipped and why.
```

Swap the path, the two languages, the odd behaviors that must survive, and the two commands; to keep the
source untouched, name a target path and take the side-by-side lines from the full version.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Port <<REQUIRED: source>> from <<REQUIRED: X>> to <<REQUIRED: Y>>.

<context>
Source: <<REQUIRED: path>>. House style for Y: <<point at an existing Y file to match>>
Versions of X and Y: <<optional: only what the repo's own files don't say>>
Consumers of the source: <<who calls it — they must not notice the switch>>
Must preserve: <<REQUIRED: behavior, public API, accessibility, analytics events, visual parity
  within <<N>>px, performance within <<N%>>, ...>>
Allowed to change: <<internal structure, private naming, file layout inside the module, ...>>
Me: <<REQUIRED: role>>. I know <<X | Y | both>>; explain only the differences that matter here.
</context>

<task>
Produce the Y version with equivalent behavior. This ends in the Y code plus an equivalence report.
<<keep one:
Side by side — write only under <<target path>>. Don't edit or delete the source, because I'll remove it
once parity is verified. |
In place — convert the files under <<source paths>> where they are, and commit on <<branch>>. Edit only
those paths. Don't change what a test asserts, because the tests are the proof. The source as it was
at <<base>> is the reference.>>
</task>

<phases>
Phase 0 — Behavior inventory of the source, before writing anything
  Inputs and their defaults · outputs, events, callbacks · states and transitions · error handling ·
  null and empty handling · threading, scheduling, lifecycle · side effects (analytics, logging,
  storage, navigation) · accessibility (labels, roles, focus order, touch targets) · theme and config
  dependencies · platform-specific branches.

Phase 1 — Mapping
  For each behavior, the Y construct that implements it. Where Y has no direct equivalent, name the
  gap and the approach you chose.

Phase 2 — Write idiomatic Y
  Idiomatic, not transliterated — but every inventory item must survive.

Phase 3 — Equivalence check (once)
  Walk the inventory item by item against the new code. Mark each one:
  same | intentionally different (why) | lost (a bug — fix it before finishing) |
  undetermined (couldn't be checked — name the probe that would settle it).
</phases>

<evidence>
Cite source file:line and target file:line for every inventory item. In place, the source line is the
one at <<base>> (`git show <<base>>:<<path>>`).
Wherever X and Y have different semantics that you rely on — default parameters, view lifecycle vs.
re-rendering, value vs. reference types, nullability, async vs. callback threading, JS
truthiness vs. TS types — name the difference and check it in the docs or source. If you can
only recall it, label it (recalled, unverified).
</evidence>

<output>
1. Behavior inventory.
2. | Behavior | Source (file:line) | Target (file:line) | Status | Note |
   Status is one of: same | intentionally different | lost | undetermined
3. The Y code (paths).
4. How to verify parity — the exact commands: tests, screenshot tests, a side-by-side run.
5. Preserved on purpose: things the source did badly that you kept for parity. Listed, not fixed.
6. Not covered: what you couldn't port or check, one line each.
</output>

<done>
Deliverable
- [ ] Every row of the behavior table is "same", "intentionally different" with a reason, or
      "undetermined" with the probe that would settle it. Zero "lost"
Evidence — run after your last change
- [ ] `<<build command>>` and `<<test suite command>>` pass. Show the last 20 lines of each
Scope held — keep the line for your mode
- [ ] <<side by side: `git status --short` shows only <<target path>>, so the source is untouched>>
- [ ] <<in place: `git diff --stat <<base>>..HEAD` shows only <<source paths>>>>
Left clean
- [ ] The new and converted files hold no debug output, commented-out code, or TODOs of yours
Honest record
- [ ] Each phase is DONE | DONE WITH CAVEATS | PARTIAL | BLOCKED | NOT STARTED
</done>

<rules>
Don't fix the source's bugs during the port. Preserve them and list them — parity first, fixes in a
separate change.
Don't add features.
Don't transliterate line by line when Y has an idiomatic construct with the same behavior.
If you're blocked on one part, finish every other part in full. List the blocked one in
section 6, with why, what you tried, and the command or access I'd need.
</rules>
```
