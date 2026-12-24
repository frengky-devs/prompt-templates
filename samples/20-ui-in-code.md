# Sample 20 — UI in Code

- **Shape:** "turn a design into working screens in the app"
- **Core blocks:** B1 B2 B3 B4 B5 B8 B12 B13 B19 B25 B26 B27 B28
- **Often add:** B17 Environment · B20 Examples · B24 Recency
- **Examples:** build a screen from a Figma frame, turn a Claude Design prototype into app code,
  rebuild a screen from a screenshot, update an existing screen to a new design.

**The failure mode this shape always has:** it copies pixels instead of using parts. You get
hardcoded colors and sizes, home-made widgets that duplicate ones the component library already
has, and an HTML prototype's structure copied straight into app code. Things that can't be built
get quietly approximated, and the differences from the design go unreported.
The fix: **list what's in the design, map every element to a real part before writing code, stop
for approval on that map, build every state, and report every difference.**

**Comes after:** sample 19, when the design came from Claude Design. **Next:** sample 10 adds
screenshot tests for every state, and sample 02 reviews the change.

---

## Short version

A Vue web app needs a page that shows a greenhouse's sensors, and an HTML prototype of it exists.

```
Build the greenhouse sensor page from `design/sensors.html` — a working Vue page

Context: `design/sensors.html` is an exported prototype. Match its layout and values, not its HTML
structure. Copy the style of `src/pages/pumps/PumpsPage.vue`.
The prototype does not show an offline sensor, and several go offline every day.

Task: Map every element to an existing component, a standard control, or NEW COMPONENT. Show me the map
and wait for my go, because a wrong map wastes the build. Then build the page with a Storybook
story for each state: default, empty, loading, error, one sensor offline, 200 sensors, longest sensor name.
If the prototype lacks a state, use the app's usual pattern and list it as a DESIGN GAP.
This ends in uncommitted files under `src/pages/sensors/` and a list of the differences from the prototype.

Write only under `src/pages/sensors/`, because other apps share the code in `src/components/`.
Propose a new shared component in your report. Do not build it.
Do not hardcode a color, because dark mode reads every color from `src/theme/tokens.css`.

Done when `npm run build` and `npm run build-storybook` pass after your last change, all 7 states have a
story, and `grep -rnE '#[0-9a-fA-F]{6}' src/pages/sensors/` finds nothing.
If you are blocked on one state, finish the others. List what you skipped and why.
```

Swap the design source, the page to copy, the states, the shared folder that must not change, and the three
commands.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
Build <<REQUIRED: the screens — e.g. "the booking flow">> from the design below.
This ends in working screens with a preview for every state, plus a report of every difference from
the design.

<context>
App: <<REQUIRED: repo and module path>>
Built with: <<optional: only what the repo's own files don't say>>
House style: <<REQUIRED: 1-2 existing screens to match — e.g. `src/profile/ProfilePage.tsx`>>
Component library: <<only if you want one followed — e.g. Acme Design System (`acme-ui-kit`) —
  otherwise "none named">>
Theme: <<where colors, type, and spacing live — e.g. `src/theme/`>>
Render previews with: <<REQUIRED: command that renders the preview>>
Me: <<role>>. Skip the framework basics.
</context>

<input>
Design source — keep one, delete the others:
  - Figma: <<link or node id>>. Read it through the Figma MCP: the design context, the variables,
    and a screenshot of the node.
  - Claude Design export: <<path to the HTML or zip, or the handoff>>. Also read its design note and
    build table if they exist (sample 19 makes them).
  - Screenshot or sketch: <<path>>. Mark every measured value — spacing, colors, sizes — as ESTIMATED.
Screens in scope: <<the list, or "every frame in the source">>
</input>

<task>
Write only under <<feature paths>>.
Don't change the shared component library in this change. If you need a new component, propose it
(see <build-target>).
Don't commit.
</task>

<visual-direction>
The design source is the direction. Match it.
<<If a component library is named above: build only from that library's components and the theme's
values. Where the design uses something the library doesn't have, flag it as MISSING. Don't build a
lookalike inside the feature.>>
</visual-direction>

<phases>
Phase 0 — Read the design
  For each screen: list its elements, and the colors, type, and spacing it uses. Give the source of
  each — a Figma node id, an export file and line, or an image region.

Phase 1 — Map, then stop
  Follow <build-target>. Show me the mapping table and wait for my go before writing any code.

Phase 2 — Build
  One screen at a time. Build every state in <states>. If the design has no version of a state,
  use the library's standard pattern for it and list it as a DESIGN GAP.

Phase 3 — Compare with the design (once per round)
  Render each preview with the command in <context>, and put it next to the design. Compare values,
  not just looks: spacing, sizes, colors, type.
  Mark each difference: intentional (and why) | bug.
</phases>

<build-target>
Every element maps to one of:
  - an existing component: its name and path
  - a standard platform control
  - NEW COMPONENT: a one-line spec. Propose it; don't build it in the shared library here.
Every color, font, and spacing value maps to a theme value: its path and name. If nothing matches,
give the nearest theme value and the difference.
Hard or costly here: <<e.g. blur, complex motion>>. Flag any element that needs one, with options.

| Element | Screen | Maps to | Source (design) | Notes |
</build-target>

<states>
For every screen: default · empty · loading · error · partial data · long text · many items ·
offline · first use. Mark any that don't apply as "n/a", with the reason.
Preview each state with realistic data: the longest name, the largest number, and text in
<<a language that runs longer than English, e.g. German>>.
Sizes: the smallest supported screen (<<e.g. 360 × 640>>) and the largest (<<e.g. tablet>>).
</states>

<evidence>
Give the source of every design value you use: Figma node, export file, or image region.
Give the path of every component and theme value you use. Don't invent component names or
parameters. Read them from the code.
If a value can't be read from the design, mark it ESTIMATED.
</evidence>

<rounds>
Round budget: <<3>>. After each round, give me the Phase 3 comparison list.
I'll number my feedback. Answer each number: done | not done (why) | question.
Change only what the feedback is about.
Sign-off: every line in <done> is true, and every difference is marked. Then say "ready for sign-off"
and stop proposing changes.
</rounds>

<output>
1. Files changed.
2. | Element | Screen | Maps to | Source (design) | Notes |
3. | Screen | State | Built? | Preview? | Notes |
4. Differences from the design: | Screen | What | Intentional (why) or bug |
5. DESIGN GAPs: states or details the design didn't cover, and what you used instead.
6. NEW COMPONENT proposals, with a one-line spec each.
7. Open questions, and anything not covered.
</output>

<done>
Deliverable
- [ ] Every state has a preview or a reasoned "n/a" (table 3); every element has a mapping row (table 2)
Evidence — run after your last change
- [ ] `<<build command, e.g. npm run build>>` passes. Show its last 20 lines
- [ ] The preview command renders every state marked "Preview" in table 3. Show its last lines
- [ ] No hardcoded colors or sizes outside the theme: `<<search, e.g. rg -n "#[0-9a-fA-F]{6}" src/>>`
      finds nothing, or each hit is explained
Scope held
- [ ] `git status --short` shows only <<feature paths>>, and nothing in the shared component library
Left clean
- [ ] `git diff` and the new files hold no debug output, commented-out code, or TODOs of yours
Honest record
- [ ] Each screen is DONE | DONE WITH CAVEATS | PARTIAL | BLOCKED | NOT STARTED; unchecked: undetermined
</done>

<rules>
Don't copy the HTML prototype's structure into app code. Build it the way the app builds screens.
Don't hardcode a color or size that the theme already has.
Don't build a new widget inside the feature when the library already has one.
Don't change the shared component library in this change.
Don't invent how a missing state looks without listing it as a DESIGN GAP.
If you're blocked on one part, finish every other part in full. List the blocked one in
section 7, with why, what you tried, and the command or access I'd need.
</rules>
```
