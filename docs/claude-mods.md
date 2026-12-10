# Claude Code mods

A mod is a plugin of function hooks: a TypeScript module Claude Code keeps
loaded for the whole session, which can observe or rewrite events, keep state,
draw a band or pane, and register slash commands. Skills stay the home for
anything the model reads, and for anything Codex shares; a mod is for what the
harness itself should do or show. Authoring is the bundled `plugin-authoring`
skill's; this doc owns where mods live here and how they reach every account.

What a mod writes into the session the model can read, so a tool that must
tell the model nothing is not a mod. That is why "what has run in this
session" is the Rex steps sidecar (`prefix S`, `docs/rex.md` § What the
lab builds), which reads transcripts from outside.

## Where a mod lives and how it loads

```text
claude/.claude/mods/<name>/     tracked source, stowed as ~/.claude/mods
claude/.claude/settings.json    env.CLAUDE_CODE_PLUGIN_DIRS names each mod folder
```

`CLAUDE_CODE_PLUGIN_DIRS` loads each listed folder exactly as `--plugin-dir`
would, in every session, interactive or `claude -p`. Every account dir links
the same `settings.json` (`docs/claude-accounts.md` § Model — the filesystem is the registry), so the one line
is the whole multi-account story: no launcher, wrapper or per-account step
takes part. A second mod is a second path in the same value, separated by `:`.

The alternative this beats is a marketplace install. `plugins/` is per-account
runtime state, so an installed plugin has to be installed once per account and
again for each new one, while its `enabledPlugins` entry in the shared settings
claims it is on everywhere.

Interactive sessions watch the folder, so a saved edit reloads the mod in every
running session on every account.

The settings value replaces a `CLAUDE_CODE_PLUGIN_DIRS` set in the process
environment, so a mod not yet listed is tried with the flag, which adds to the
list: `claude --plugin-dir ~/.claude/mods/<name>`.

## Traps

- **A failing hook is skipped, and the chain continues without it.** Outside a
  session that hot-reloads the folder, the only sign is the debug log
  (`claude --debug`). A guard that must not fail open stays a settings hook;
  `block-dangerous-git.py` is one.
- **The engine writes into the mod folder at every load:**
  `.claude-plugin/types/`, which carries its own ignore-all `.gitignore`, and a
  `tsconfig.json` beside the manifest, which is tracked.
- **`$.store` belongs to the config dir, so it is per account.** A mod's
  shared defaults are constants in its source; what it stores is that
  account's override.
- **The mods switch is rolled out per account and cached.** An account that
  has not been used since the rollout can refuse on its first run with
  `hooks module not loaded: … the rollout switch served off` and load on the
  next.
- **The API is early access and moves between releases.** After a Claude Code
  update, run the checks below; the laid `.claude-plugin/types/` is the
  authority for the installed build.
- **A command cannot run another command from inside its `command.run` hook.**
  The engine refuses: it would wait on the turn the hook is holding. The hook
  answers, and a `$.clock.after(0, …)` callback runs the second command.
- **The dock shows one pane, and the engine's diff panel keeps it once a
  session has edits.** A mod's pane is then not visible, while the engine
  still reports it shown. A mod's always-on surface is the band, and a command
  that opens a pane also prints its content.
- **A `ui.key` hook has 50 ms to answer**, `$` calls included; past that the
  key goes on to the composer, where an ↑ recalls an old prompt. A hook that
  needs a read works from one made ahead and answers at once.
- **Keys that reach the terminal in one read raise no `ui.key`.** A sender
  sends one key per write, or a single key such as `alt+j`.
- **A mod moves the conversation only from the person's input.**
  `$.ui.scroll` to a transcript row is refused ("not person-initiated") unless
  called before a `ui.key` hook answers, or from a press or command; a timer
  or a watcher cannot.
- **The fullscreen view draws only the message rows near the viewport,** so a
  `UserMessage` render hook never sees most of a long or resumed session.
  `$.session.messages` lists them; its `uuid` is the row's `requestId`, which
  `$.ui.scroll` reaches whether or not the row was drawn.
- **A prompt sent while a turn runs is no message row.** The engine delivers
  it as a `queued_command` attachment, which `$.session.messages` omits and
  `session.append` does not raise; the view draws it as a prompt whose
  `requestId` is the attachment's uuid. Only the transcript file
  (`$.session.info().transcriptPath`) lists every one.

## Checks

Run from a scratch directory (`docs/testing.md`). The test kit runs each test
in the engine's own sandbox with no filesystem, network or process. `make test`
runs a mod's tests when the mod changes; each test file opens with the
`// covers:` header `docs/testing.md` describes.

```bash
claude plugin validate ~/.claude/mods/<name>   # manifest, hooked events, $ calls
claude plugin test ~/.claude/mods/<name>       # the mod's tests/*.test.ts
claude -p '/quota' < /dev/null                 # quota answers: the mod loaded here
```

To check another account, run the last line with `CLAUDE_CONFIG_DIR` set to
its dir; a refusal prints the reason on the first line.

What a headless run cannot show is checked in an interactive session on its
own tmux server, driven with `send-keys` and `capture-pane`
(`env -u REX_BLOCK -u REX_SERVER -u TERM_PROGRAM tmux -L <name> -f /dev/null`,
so the session's hooks and statusline cannot reach the Rex pane it started
from): a band or pane as drawn, a toast, and `/cd`, which a `claude -p`
session does not have.

## quota

`claude/.claude/mods/quota` says what the Rex chip cannot
(`docs/claude-statusline.md`). The chip draws each window's
fill and is stateless; the mod keeps a session's readings, which arrive pushed
whenever a window moves a whole point.

- **A window is announced once per threshold,** 75% and 90%, as a toast. The
  90% one also stays as a transcript line and names the account with the most
  room, read from `headroom limits`, which reads its cache from disk and
  spends no request.
- **A pace is given only when it matters:** when, at the rate of the last 45
  minutes, the window fills before it resets.
- **A session that starts on a nearly spent lane says so** at its first
  reading. Usage only rises inside a window, so a lower reading starts the
  window's history and alerts over.
- **`/quota`:** this session's windows with reset and pace, then the board
  (`headroom accounts --compact`, a live read). No model is called.

## worktree

`claude/.claude/mods/worktree` puts a session in the worktree it works in. A
session that creates one is followed, driven or not: its shell enters the new
checkout at once, so the turn goes on there, and `/cd` lands when the turn ends
for a resume and drive to read.

- **What is followed:** one new checkout on a branch under `gwt path`, made by
  the main loop of a session whose project is the main checkout. A detached or
  scratch checkout, a subagent's, another repository's (even after a `cd`
  there), and one made from a linked worktree stay put. A session that makes a worktree for another session is followed too,
  since nothing says whose work it is; drive's steps have each session make its
  own.
- **What the shell move needs:** `~/dev/.worktrees` in the shared settings'
  `additionalDirectories`, and `CLAUDE_BASH_MAINTAIN_PROJECT_WORKING_DIR` unset,
  since it silently resets the shell after every call.
- **`rules/worktrees.md` names gwt.** Without it a session runs
  `git worktree add` and lands outside gwt's slots, where nothing follows it.
  `block-dangerous-git.py` refuses that form, a new branch at a real path, and
  points at gwt; a detached or temp checkout passes.
- **`EnterWorktree` is denied in the shared settings.** It moves a session in
  one call but isolates it: `git add`, `sed`, `pnpm` and anything aimed at the
  main checkout are refused, as is every Bash call once its worktree is
  removed.

`/wt` makes a worktree without a turn of the main model. A fork of the session
picks the branch from the conversation and the repository's recent branch
names, `gwt` creates it, `/cd` moves the session, and the instruction typed
with `/wt` is then submitted as the person's next prompt, so the work starts in
the worktree at once.

- **`/wt <instruction>`:** "create a worktree and go fix it". The fork also
  says whether the instruction asks for anything beyond the worktree; only
  then is it submitted.
- **`/wt <branch> [base]`:** a branch typed out, recognised by its slash, is
  taken as written and no model is asked.
- **A failure is reported and nothing is forced:** no usable branch from the
  fork, a `gwt` refusal, or a refused move each print what happened and what
  to type.

## jump

`claude/.claude/mods/jump` lists the person's own prompts in the band above
the composer: `ctrl+x j` or `alt+j` opens it, Rex's `cmd+j` sends `alt+j`
(`docs/rex.md` § Keys). ↑↓ scroll the conversation to each prompt as the
cursor moves, typing filters, Enter stays, Esc returns to the bottom.

- **The band, driven from the prompt's keys, over a pane or Rex's palette.**
  A pane loses the keyboard while the composer holds a draft, and Rex's
  palette can only scroll on Enter, since each scroll needs a key the mod
  answers; the band follows the cursor and leaves the draft alone.
- **Prompts are addressed by message uuid,** never by counting transcript
  mode's `{`, which also stops on interrupt rows.
- **Prompts sent mid-turn come from the transcript file,** read on from the
  last offset: each `queued_command` attachment is placed after the user row
  its attachment chain reaches, and one that reaches none of the rows read
  (compacted, rewound) is left out.
- **Read ahead, at load and as each main turn starts and ends,** so opening
  scrolls inside the key's 50 ms; a fresh read lands in the open list after.
- **A prompt before a compaction can be out of the view;** the list says so
  when its scroll is refused.

## themes

`claude/.claude/mods/themes` has no hooks module: it ships `/theme` color
themes as `themes/<slug>.json`, found through `experimental.themes` in its
manifest. A theme is a built-in `base` plus `overrides` keyed by color token
([terminal-config](https://code.claude.com/docs/en/terminal-config.md#create-a-custom-theme));
a misspelled token is ignored without an error. It is a plugin, not
`~/.claude/themes/`, because that folder belongs to one config dir and so
reaches one account. A pick is stored as `custom:themes:<slug>`, so the
file's name is the reference the shared settings hold.

## Sessions already running

`CLAUDE_CODE_PLUGIN_DIRS` is read when a process starts, so a session that
was running before the line or a mod's folder arrived loads nothing until it
restarts; resuming it (`x --resume`) keeps the conversation.

`~/.claude/mods` is one link to the package's `mods/` directory, made on each
machine by its restow (`make restow`, or `twin dotfiles apply`).
