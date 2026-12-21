# Starting attended coding sessions

After a recap, ask for “start 1 and 3 side by side, and 5 in its own tab”.
The [start-session skill](../claude/.claude/skills/start-session/SKILL.md)
opens those tasks, checks their first turns and hands them back. A request
to supervise later turns belongs to
[drive-session](../claude/.claude/skills/drive-session/SKILL.md).

## Which part owns what

- The caller chooses tasks and layout using the Rex skill. Keep the full
  pane IDs Rex returns. A tab name can change and focus can move between
  commands.
- [Brief](handoff.md#the-next-sessions-first-prompt) places the worktree
  and supplies the entire opening prompt, including the pickup gate.
  Place one brief at a time per repository **before** opening its pane.
  This keeps competing worktree creations apart and gives the planner any
  refusal or repair instructions directly.
- [The launcher](../scripts/.local/bin/start-session) runs in one terminal.
  It gives the prompt as one argument to the usual interactive launcher.
  This preserves account and project setup and avoids typing into a startup
  dialog. Codex gets a leading installed skill as a dollar mention.
- [`reply-to-tab`](../claude/.claude/skills/start-session/scripts/reply-to-tab)
  sends a reply the user approved to a tab they drive by hand. `drive send`
  does this only for tabs in a batch, so the two keep the same care: a tab
  that moved on, or whose box is not free, gets no key. The keys themselves
  are `rex-submit`'s, so a long `/skill` prompt runs (`docs/rex.md` §
  Lessons).
- Drive can read an unowned pane. Opening through Drive would also assign
  the work to a batch. Revisit sharing code if attended launches need
  Drive's delivery or recovery guarantees.

## Composing a launch

By hand, run `start-session --brief <slug>` in the project. For automation,
use the skill's [place and launch example](../claude/.claude/skills/start-session/SKILL.md).
The JSON file is a short-lived receipt for a placement that already happened.
Inspect it with `jq '{dir, branch, pointer, blocked_by}' "$file"`. Keep it
on the launch host until the child has read it. A saved pickup checks the
branch again but never refreshes the brief. For a later pickup, place afresh.

Choose the role at launch. A driver can start with ordinary onboarding,
so the prompt alone cannot identify it. Keep Claude builders on workspace
effort and use the [Codex wrapper](agent-clis.md#codex-launchers) for Astra.
The same options work for a literal prompt, `--brief` or `--pickup`.

```sh
start-session --cli codex --pickup "$file"        # astra --long
start-session --cli codex --effort high "$prompt"
start-session --driver "$first_prompt"           # x --effort medium
```

Keep pickups on this path even when overriding a model or effort. A
hand-written launcher that just reads the directory and pointer can
silently put a writer on a branch switched since placement.

A literal prompt stays in its starting directory. For example, to compare
designs in a new Rex session, run this from the project checkout.

```sh
created=$(rex new Designs --window Compare -c "$PWD" --json -- \
  start-session 'Suggest a simplification for the latest commit. Read only.') &&
session=$(jq -er '.session_id' <<<"$created") &&
left=$(jq -er '.initial_windows[0].block_ids[0]' <<<"$created") &&
rex split -s "$session" -b "$left" --split=right -c "$PWD" --json -- \
  start-session --cli neon 'Find a failure case in the latest commit. Read only.'
```

When the launcher starts the terminal, quitting the agent leaves a shell
in the selected checkout. From an existing shell it returns the agent's
exit status. A shell prompt alone can also mean startup failed.

## What proves a start

Check `drive read "$block" --user` once the TUI appears. Match both the
prompt and the state. Neon can record a prompt while still asking whether
to trust the directory. A missing final newline on the displayed pointer
is harmless. For a new window, take `block` from `.block_ids[0]` in its JSON.
For a dialog or an ambiguous Codex thread, inspect the pane
with `rex capture -s "$session" -b "$block" --trim --unwrap`. Report
uncertainty without resending. A second launch can put another writer in
the same worktree.

When changing this boundary, run `make test T="start_session reply_to_tab rex_submit"`.
The suites check arguments, shell behavior and what a reply may type into,
with stand-ins. For a live check,
use a disposable Rex session and a read-only task. Try a multiline literal,
a slash skill whose reply proves its body loaded, and a pickup in a linked
worktree. Use the same project identity for placement and the agent's
`brief drift`. Cancel the turns, verify the panes returned to shells and
close only the disposable session. Compare with the [Neon launch checks](../claude/.claude/skills/start-session/EVIDENCE.md).
