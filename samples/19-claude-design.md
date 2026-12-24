# Sample 19 — Claude Design

- **Shape:** "make a visual design, a prototype, or a deck"
- **Core blocks:** B1 B2 B4 B7 B8 B10 B12 B13 B25 B26 B28
- **Often add:** B3 Boundary · B5 Grounding · B16 Audience · B20 Examples · B27 Build target
- **Examples:** a clickable prototype of a new flow, the screens for a feature, a redesign of one
  screen, a landing page, a pitch or review deck.

**The failure mode this shape always has:** the first screen looks polished, so it feels done. But
the look is generic, only the happy path exists, some details can't be built, and the feedback
rounds never end. On top of that, screens and features appear that nobody asked for.
The fix: **play the brief back first, pick a direction on purpose, design every state, check that
it can be built, and work in a fixed number of rounds.**

**Next:** sample 20 turns the design into app code, using this sample's design note and build table
as its input.

---

## Short version

A museum wants teachers to book school visits on its website instead of by phone.

```
Design the school-visit booking flow for a museum website — clickable prototype

Context: Teachers book from a desktop browser, often between two lessons. Today they phone to ask which
days have room for the class. The goal is a date booked in under two minutes. Five teachers will test it.

Task: In Claude Design, make one clickable prototype with four screens: pick a date, class details,
review, confirmation. Show these states too: a month with no free days, a class of 75 when the limit is
60, a date that fills up while the teacher types, and a calendar that fails to load.
This ends in the prototype and a one-page design note: assumptions, and where to see each state.

Look: calm, plain, exact. Take the large day grid from a paper wall calendar. Do not copy travel-booking
sites: no countdowns, no "2 places left".
Do not add screens, prices or accounts, because the museum has not decided on them.
Do not use placeholder text, because the teachers will judge the wording. Include a very long school name.

Done when a click path from the first screen reaches the other three, all four states can be opened, and
the note says where to find each one.
If you are blocked on one screen, finish the others. List what you skipped and why.
```

Swap the users and their goal, the screens, the states that really happen, and the look with its one
"do not"; keep one tool, one output and one direction.

## Full version

Use this when the run is unattended, the stakes are high, the prompt will be reused, or the short
version missed.

```
<<Before sending: keep one "Runs in", one "Make", and one direction mode. Delete the other options,
every part marked for them, and this line.>>
Design <<REQUIRED: what — e.g. "the booking flow for a clinic scheduling app">>.
This ends in a design that passes the sign-off checklist, plus a short design note.

<where>
Runs in: <<keep one: Claude Design (web) | Claude Code — design in codebase>>
Make: <<keep one: a clickable prototype | a set of static screens | a deck>>
</where>

<context>
Product: <<REQUIRED: what the product is, in one line>>
Users: <<REQUIRED: who uses this, where, and what they're trying to do>>
Goal of this design: <<REQUIRED: what it must achieve — e.g. "a patient books a visit in
  under a minute">>
In scope: <<REQUIRED: the screens or slides — or "propose the list in Phase 0">>
Out of scope: <<what not to design>>
What it's for: <<optional: a stakeholder review | testing with users | handing off to engineering>>
Me: <<REQUIRED: role, e.g. product manager | designer | engineer>>.
</context>

<facts>
Design only what this brief describes. Don't invent features, screens, data, or business rules.
If you need something the brief doesn't give, make a sensible assumption, mark it ASSUMED in the
design note, and keep going.

<<Claude Code (design in codebase) only — delete for Claude Design (web):
Write design files only under <<path, e.g. design/<<feature>>/>>. Don't touch the app's source
code. Turning the design into app code is a separate step (sample 20).
When you reuse a component from the repo, give its path. Don't invent component names or options.
Follow the repo's own components only if <visual-direction> names them.>>
</facts>

<visual-direction>
Mode: <<keep one: described | design system | recommend>>

If described:
  Mood: <<3-5 words>>
  Audience: <<who, and where>>
  Like: <<1-3 references, and what to take from each>>
  Not like: <<one anti-reference, and what to avoid about it>>
  Platform feel: <<iOS | Android | web | neutral>>

If design system:
  Use <<name>>, from <<a Claude Design design-system project | a Figma file | code at <<path>>>>.
  Use only its parts. If something is missing, flag it as MISSING. Don't invent a lookalike.

If recommend:
  Propose 2-3 directions that are really different. For each: a name, a one-line idea, why it fits
  the goal, and one key screen shown in it.
</visual-direction>

<phases>
Phase 0 — Play the brief back (10 lines at most)
  The goal, the users, the list of screens or slides, and your assumptions. Put your questions in
  one list, each with the answer you'll assume. Stop only if a question blocks the work.

Phase 1 — Direction
  Follow <visual-direction>. <<recommend: Show the directions, then stop and wait for my pick. |
  described, design system: Say in 3 lines how you read the direction, then keep going.>>

Phase 2 — Design
  Everything in scope, default state first. In a prototype, the clicks between screens work.
  Follow <<screens or prototype: <states> | deck: <deck>>>.
  <<if it will be built: Follow <build-target> too.>>

Phase 3 — Check your own work (once)
  Go through the sign-off checklist. Fix what's missing. List anything you couldn't fix.
</phases>

<states>
<<Delete this block if "Make" is a deck.>>
For every screen: default · empty · loading · error · partial data · long text · many items ·
offline · first use. Mark any that don't apply as "n/a", with the reason.
Realistic text and numbers, never placeholder text. Include the worst cases: the longest name, the
largest number, and text in <<a language that runs longer than English, e.g. German>>.
Sizes: the smallest screen (<<e.g. 360 × 640>>) and the largest (<<e.g. tablet>>).
<<optional: dark mode | large system font>>
</states>

<build-target>
<<Delete this block if the design won't be built.>>
Built with: <<platform + framework>>
Component library: <<only if you name one — otherwise "none named">>
Hard or costly here: <<e.g. blur, complex motion, custom gestures>>
Every element maps to an existing component, a standard platform control, or NEW COMPONENT with a
one-line spec. No custom UI without a flag.
</build-target>

<deck>
<<Delete this block unless "Make" is a deck.>>
One message per slide. The slide title says it as a full sentence.
Real numbers only, each with its source. Mark estimates as estimates.
Speaker notes for every slide: what to say, in 2-4 lines.
At most <<N>> slides.
</deck>

<rounds>
Round budget: <<3>> — 1 direction and structure · 2 layout and states · 3 polish.
I'll number my feedback. Answer each number: done | not done (why) | question.
Change only what the feedback is about. Start each round with a short "what changed" note.
If we're not done after the last round, stop and list what's left.

Sign-off checklist:
  - Every screen (or slide) in scope exists
  - <<not a deck: every screen's state row is filled in>>
  - All content is realistic
  - The look matches the chosen direction mode
  - <<if it will be built: every element maps to a component>>
When every item passes, say "ready for sign-off" and stop proposing changes.
</rounds>

<output>
1. The design itself. Export: <<e.g. standalone HTML | zip | PDF for a deck — whatever Claude
   Design offers that you need>>.
2. A design note:
   - The list of screens or slides
   - The direction you used, and why
   - <<not a deck: the table of screens × states>>
   - <<if it will be built: | Element | Maps to | Notes |>>
   - Everything marked ASSUMED
   - Open questions
   - What you deliberately did NOT design
</output>

<done>
Deliverable
- [ ] The export exists at <<file or link>> and opens, and the design note is beside it
Evidence — taken after your last change
- [ ] Every item of the sign-off checklist passes, shown as a table: | Item | Pass? | Where to look |
Scope held
- [ ] Every screen or slide made is on the brief's list. Compare the two lists; extras found: 0
Honest record
- [ ] Every ASSUMED item is listed in the design note; what you couldn't check is marked undetermined
</done>

<rules>
No placeholder text, anywhere.
Don't design only the first screen. Everything in scope<<not a deck: , in every state>>.
Don't add screens or features that aren't in the brief. Suggest them in the design note instead.
When feedback is about one thing, don't restyle everything else.
Don't borrow any brand's look unless I ask for it.
If you're blocked on one part, finish every other part in full. List the blocked one in
the design note's open questions, with why, what you tried, and the command or access I'd need.
</rules>
```
