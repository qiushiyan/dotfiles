---
name: start-session
description: Use when the user asks to start interactive coding sessions in Rex from briefs or prompts and leave them for the user to take over.
argument-hint: "[briefs or prompts] [optional CLI and Rex layout]"
---

# Start sessions

Read the **rex** skill. Use the selected recap lines as written.
Default to one named background tab per task. Honor requested layouts
and target explicitly.

For `brief start <slug>`, **place before opening**, serially per project.
From the project checkout:

```sh
file=$(mktemp) && echo "$file" &&
  ~/.local/bin/brief start --json -- "$slug" >"$file" &&
  rex window new "$name" -s "$session" -c "$PWD" --focus=false --json -- \
    start-session --pickup "$file"
```

Remove your temporary file after startup or confirmed failure. Continue
independent tasks after refusals.

Pass literal prompts as one argument in the requested checkout (default
main). Writers move to separate worktrees before building.

```sh
start-session '/pl-loopy-onboarding topic-and-requirements'
```

Default to `x`. Both forms accept `--cli codex` or `--cli neon`.

Once up, check `drive read "$block" --user` (no batch). Codex gets local
`/skill` as `$skill`. A prompt can appear before permission clears.
Check state and capture dialogs or ambiguous panes.

Report each tab's task, CLI, checkout and state. Flag uncertain deliveries
without resending. Leave subsequent turns to the user.
