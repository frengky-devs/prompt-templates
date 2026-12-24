# prompt-builder

A Claude Code skill that writes a prompt from this library when you say "write a prompt for …". By
default the prompt is short and arrives in chat. It writes prompts; it doesn't run them.

## Install as a plugin

In your shell:

```bash
claude plugin marketplace add frengky-devs/prompt-templates
claude plugin install prompt-templates@prompt-templates
```

Or inside a Claude Code session:

```
/plugin marketplace add frengky-devs/prompt-templates
/plugin install prompt-templates@prompt-templates
```

Start a new session, or run `/reload-plugins`. Call the skill as `/prompt-templates:prompt-builder`,
or ask for a prompt in your own words.

The plugin holds the whole library. Its folder is replaced on update, so the skill saves the prompts
you keep in your own project.

## Or link it from a clone

Use this if you edit the library: the link points at your clone, so your changes apply at once. From
the library root:

```bash
mkdir -p ~/.claude/skills && ln -sfn "$PWD/skills/prompt-builder" ~/.claude/skills/prompt-builder
```

Call it as `/prompt-builder`. Use one install or the other. With both, the skill is listed twice.
