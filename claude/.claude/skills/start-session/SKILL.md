---
name: start-session
description: Use when the user asks to start interactive coding sessions in Rex from briefs or prompts and leave them for the user to take over.
argument-hint: "[briefs or prompts] [optional CLI and Rex layout]"
---

# Start sessions

Read the **rex** skill. Open a background tab per task unless asked for
a different layout. Target the intended session explicitly. Start literal
prompts in the requested checkout (default main). Writers move to separate
worktrees before building.

**Place briefs before opening panes**, one at a time per repository.
From the project checkout, for each slug or path:

```sh
file=$(mktemp) && echo "$file" &&
  ~/.local/bin/brief start --json -- "$slug" >"$file" &&
  rex window new "$name" -s "$session" -c "$PWD" --focus=false --json -- \
    start-session --pickup "$file"
```

Report refusals and continue independent tasks. Remove each temporary
file after startup or a confirmed failure. Placement leaves the clipboard
alone. From a terminal by hand, `start-session --brief "$slug"` combines both steps.

For a literal prompt, use one argument. Examples after Rex's `--`:

```sh
start-session '/pl-loopy-onboarding topic-and-requirements'
start-session --cli neon 'Brainstorm the next milestone. Leave the checkout unchanged.'
```

Default to `x`. Use `--cli codex` or `--cli neon` for either input.

Check each submitted prompt with `drive read "$block" --user` (no batch).
Capture the pane for dialogs or ambiguous reads. Report failures and
uncertain deliveries without resending. Leave subsequent turns to the user.
