---
name: start-session
description: Start one or more interactive coding sessions in Rex from briefs or opening prompts, then leave them with the user.
argument-hint: "[briefs or prompts] [optional CLI and Rex layout]"
---

# Start sessions

Read the **rex** skill. Open one tab per task unless the user wants a
new session, splits or another layout. Preserve the planning pane. Identify
the target explicitly when the caller's location is unknown.

Start in the project checkout. Pass these as separate arguments after
Rex's `--`. The launcher opens its own login shell.

```sh
start-session --brief fix-search
start-session '/pl-loopy-onboarding topic-and-requirements'
start-session --cli codex --brief fix-search
start-session --cli neon 'Brainstorm the next milestone. Leave the checkout unchanged.'
```

- Use `x` unless asked for Codex (`--cli codex`, via `cx`) or Neon
  (`--cli neon`). Quote the whole prompt. Codex gets a leading local
  skill as `$name`.
- `--brief` takes a slug, fragment or path. It places the worktree and
  passes the full pickup prompt without using the clipboard. A literal
  prompt stays in the chosen directory. Give concurrent writers separate
  checkouts.
- To inspect a pickup first, run the following in the project. This
  **places the worktree**. Pass `start-session --pickup "$file"` as the
  new command with the actual absolute filename, then remove the temporary
  file once the agent has started.

  ```sh
  file=$(mktemp) && echo "$file" &&
    ~/.local/bin/brief start --json -- "$slug" >"$file" &&
    jq '{dir, pointer, blocked_by}' "$file"
  ```

Verify the intended first turn in each returned pane. Check before retrying
to avoid duplicates. Report the layout and any failed pickups, dialogs or
uncertain deliveries. Stop there. Leave later turns to the user.
