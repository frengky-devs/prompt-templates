# Continue

Write the next prompt in a chain from what the last run left behind. The rules in `SKILL.md` hold here
too.

1. **Find the last run's traces:** the prompt it ran, its Run log, its report, progress file, or
   handoff, and the commits since that prompt's "Facts taken" date.
2. **Check its claims.** A run that says "done" isn't evidence. Run its done check again if that
   writes nothing, and compare the repo with the report. Tell the user in two short parts what the
   run produced and where things stand. Point out every line that differs from the run's own report.
3. **Log the last run.** Add a row to that prompt's **Run log**, from what step 2 found. If a line in
   the prompt let something go wrong, name it, and tighten that line in the same edit. If the prompt
   was only in chat, there is no log: put the result in your report.
4. **Choose the next step yourself.** Use the run's own "Next" if the evidence supports it.
   Otherwise use the chain it belongs to, in the Hybrids table in `README.md`. A decision only the
   user can make stays open: list it under "Check before sending", with your default.
5. **Write the next prompt** with Build steps 1–7: a short prompt, unless a trigger is true. Its
   context line names the last run's report or progress file and says that the repo wins where the two
   disagree.
6. **Add only the block that answers the logged failure.** The run stopped to ask what the code
   answers: B29. It called unchecked work done: B13. It lost its place between sessions: B21. For
   anything else, use the trigger table in `blocks.md`. No failure in the log: no block.
7. **Save it beside the last prompt** if that one is a saved file, with a "Where it fits" line that
   names it. Otherwise give it in chat.
