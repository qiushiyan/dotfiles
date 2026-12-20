---
name: start-session
description: Use when the user asks to start interactive coding sessions in Rex from briefs or prompts for them to take over, or approves a reply to such a tab.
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

Default to `x`, or the plan's model
(`~/dotfiles/docs/model-selection.md`). Both forms accept `--cli codex` or
`--cli neon`.

Once up, check `drive read "$block" --user` (no batch). Codex gets local
`/skill` as `$skill`. A prompt can appear before permission clears.
Check state and capture dialogs or ambiguous panes.

Report each tab's task, CLI, checkout and state. Flag uncertain deliveries
without resending. Leave subsequent turns to the user.

## Reply to a tab the user drives

On the user's word, send the reply from a file with this skill's script:

```sh
~/.claude/skills/start-session/scripts/reply-to-tab "$block" "$view" "$file"
```

`$view` is what `drive read "$block"` printed when you wrote the reply. A
refusal types nothing and says what to do. `--driven` sends past a driver,
when the user asks for that. On exit 3, read the tab before sending again.

## Ask a tab

A question of your own (what a tab decided, what a number rests on, what
it waits for) needs no word from the user. Send it by the same script, the
file opening `From the planning session, not the owner:`, since a tab takes
a bare message for the user's. Ask; decide and direct nothing. A refused
question goes to the user.
