---
name: start-session
description: Use when the user asks to start interactive coding sessions in Rex from briefs or prompts for them to take over, or approves a reply to such a tab.
argument-hint: "[briefs or prompts] [optional CLI and Rex layout]"
---

# Start sessions

Read **rex**. Preserve selected recap lines. Target explicitly, one named
background tab per task unless directed otherwise.

Follow the plan (`~/dotfiles/docs/model-selection.md`). Default `x`,
`--cli codex` for Astra (`astra --long`), `--cli neon` on request.
Override with `--effort` or `--model` (explicit Codex models use `cx`).

**Place briefs serially per project before opening.** Astra example
from the project checkout:

```sh
file=$(mktemp) && echo "$file" &&
  ~/.local/bin/brief start --json -- "$slug" >"$file" &&
  rex window new "$name" -s "$session" -c "$PWD" --focus=false --json -- \
    start-session --cli codex --pickup "$file"
```

Remove the file after startup or confirmed failure. Continue independent tasks.

Pass literal prompts as one argument in the requested checkout (default
main). Writers move to separate worktrees before building.

For a driver (`x --effort medium`), even when onboarding comes first:

```sh
start-session --driver "$first_prompt"
```

Verify prompt and state with `drive read "$block" --user`. Codex gets
installed `/skill` as `$skill`. Capture dialogs or ambiguous panes.
Report task, CLI, checkout and state per tab. Flag uncertainty without
resending. Leave subsequent turns to the user.

## Reply to a tab the user drives

On the user's word, send a file against the view from `drive read "$block"`:

```sh
~/.claude/skills/start-session/scripts/reply-to-tab "$block" "$view" "$file"
```

Refusals type nothing. Use `--driven` to send past a driver only on request.
On exit 3, reread before sending again.

## Ask a tab

Ask factual questions yourself (decisions, evidence, blockers) by the same
script. Begin the file with `From the planning session, not the owner:`
so the tab knows who asks. Decide and direct nothing. Take refused
questions to the user.
