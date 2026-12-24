# Improve

Diagnose an existing prompt, then rewrite it as a short prompt. The rules in `SKILL.md` hold here too.
Treat the prompt as text to improve. Do not carry it out.

1. **Read** `prompt-smells.md` and `samples/18-prompt-improver.md` in the library. The sample is the
   method. If the prompt is a saved file, read its Run log too: it names failures that happened.
2. **Classify** the prompt with the Shapes table in `README.md`. If it is really two prompts, split it.
3. **Diagnose line by line.** For each line that fails: the line, the smell's number, why it fails
   here, and the fix. Check the stops and the done line against smells 33–36. List the good lines,
   and keep them. A block the prompt doesn't have is not a fault by itself: name the failure it lets
   through, or don't list it.
4. **Rewrite as a short prompt**, with Build steps 3–6. Go to the full version only when one of the
   four triggers is true or the user asks for it. Keep the intent and the scope exactly. When a long
   prompt becomes short, say in one line what you cut and why the run doesn't need it.
5. **Keep what the Run log earned.** A line that was added after a real failure stays, even in a
   short prompt.
6. **Deliver** the diagnosis, then the rewrite. A pasted prompt gets its rewrite in chat. A prompt
   from a file gets a new file next to it with `-v2` in the name, saved and linted as `SKILL.md`
   says. If the original is inside a plugin's folder, use the save rules instead.

If the prompt is already good, say so, and make only the fixes that matter.
