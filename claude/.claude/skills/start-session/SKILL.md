---
name: start-session
description: Use when opening Rex coding sessions from briefs or prompts, launching a driver, or sending an approved reply to an attended tab.
argument-hint: "[briefs or prompts] [optional CLI and Rex layout]"
---

# Start sessions

Read **rex**. Target explicitly. Default to one named background tab per
task. Preserve recap lines.

Follow the plan (`~/dotfiles/docs/model-selection.md`). Default to Opus (`x`),
`--cli codex` for Astra (`astra --long`), `--cli neon` on request.

**Place briefs serially from each project checkout.** Astra example:

```sh
file=$(mktemp) && echo "$file" &&
  ~/.local/bin/brief start --json -- "$slug" >"$file" &&
  rex window new "$name" -s "$session" -c "$PWD" --focus=false --json -- \
    start-session --cli codex --pickup "$file"
```

Remove pickups after startup or confirmed failure. Continue independent tasks.

Quote literal prompts in the requested checkout (default main). Writers
build in separate worktrees.

Launch drivers with `x --effort medium`, including onboarding:

```sh
rex window new driver -s "$session" -c "$PWD" --focus=false --json -- \
  start-session --driver "$first_prompt"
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
