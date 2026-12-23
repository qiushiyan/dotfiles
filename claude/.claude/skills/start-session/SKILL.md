---
name: start-session
description: Open or message an agent session in another Rex tab. Use when starting one from a prompt or brief, launching a driver, or trading ideas or reviews with neighbouring panes.
argument-hint: "[briefs or prompts] [optional CLI and Rex layout]"
---

# Start sessions

Read **rex**. Target explicitly. Default to one named background tab per
task. Preserve recap lines.

Choose one model per tab from the plan (`~/dotfiles/docs/model-selection.md`).
Run `models` for the flags that open it. One outside its `build` line needs
the user's yes.

```sh
start-session --pickup "$file"              # x
start-session --cli codex --pickup "$file"  # astra --long
```

**Place briefs serially per project from its checkout.** Example:

```sh
file=$(mktemp) && echo "$file" &&
  ~/.local/bin/brief start --json -- "$slug" >"$file" &&
  rex window new "$name" -s "$session" -c "$PWD" --focus=false --json -- \
    start-session --cli codex --pickup "$file"
```

Delete pickups after startup or confirmed failure. Continue independent tasks.

Quote literal prompts in the requested checkout (default main). Writers
build in separate worktrees.

Driver, including onboarding:

```sh
rex window new driver -s "$session" -c "$PWD" --focus=false --json -- \
  start-session --driver "$first_prompt"  # x --effort medium
```

Set `block` from `.block_ids[0]`. Verify prompt and state with
`drive read "$block" --user`. Codex gets installed `/skill` as `$skill`.
Capture dialogs or ambiguous panes.
Report task, CLI, checkout and state per tab. Flag uncertainty without
resending. Leave later turns to the user unless finishing an approved
`driver-handoff` after onboarding.

## Reply to a tab the user drives

With approval, use the view from `drive read "$block"`:

```sh
~/.claude/skills/start-session/scripts/reply-to-tab "$block" "$view" "$file"
```

Use `--driven` only on request. On exit 3, inspect the tab without resending.

## Ask a tab

Ask factual questions yourself (decisions, evidence, blockers) by the same
script. Begin the file with `From the planning session, not the owner:`.
Decide and direct nothing. Take refused questions to the user.
