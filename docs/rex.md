# Rex

Rex is Superlogical's terminal multiplexer: a long-lived server that owns
every session, and clients (the macOS app, the `rex` CLI, scripts) that
connect to it, each rendering terminals with libghostty. **Rex is the
terminal and the multiplexer on every machine**: the desk machines work in
the Rex app, and the mini's sessions are reached as a Rex host
(§ Several machines). The Ghostty app is legacy, and its docs say so. The
`rex/` package, called the lab after its Lua config, carries the
tmux muscle memory into Rex and builds on what Rex makes possible for agent
work.

**Superlogical's docs are the reference:**
`https://www.superlogical.com/rex/docs.md`, every page also as `.md`, all of
them in one file at `https://www.superlogical.com/rex/docs/llms-full.txt`.
Read them before guessing at Rex, and above all
`https://www.superlogical.com/rex/docs/reference/lua.md`, which says what
each `rex.*` function does and where it works (init.lua at load, inside an
action, a `rex do` script).

This doc carries what working in Rex has taught, so the next agent builds on
it instead of re-deriving it: how Rex is shaped, where its truth lives, which of
its protocols carry agent work, how the machines meet in it, and the
traps. Each tool under `rex/` explains itself in its header. What is here was
last checked against server 1.0.2-preview.1 and app 1.0.1-preview.1 (build
2304).

**Rex's own features win.** When Rex does a job the lab does, the lab drops
its piece and composes with Rex's, even where ours did a little more: the gap
is closed with Rex's own means (a trust rule, a setting, a report through one
of its protocols) or reported to Superlogical, never by keeping a second
implementation beside Rex's. What the lab keeps is what Rex has no feature
for, built on Rex's protocols and API rather than around them. Rex moves
fast: after an update, restart the server, run `rex-doctor`, and read the
release notes for what Rex now does itself.

**The release notes are behind Discord sign-in,** in the community MCP
(`https://www.superlogical.com/rex/community-mcp`), registered as
`superlogical` on the `yqs@planlab.ai` account, on the laptop and mini2, for
sessions in `~/.cache/rex-changelog` alone: registered for every folder, its
instructions and 11 tool names rode in each of that account's sessions. Both
steps run from that folder on the laptop, in a Rex tab there (`rex -S mac run -- …` from
another machine): `claude mcp login superlogical` waits for the browser's
redirect on its own machine's localhost, so it runs where the browser is, and
a headless read over ssh cannot reach the keychain that holds the account's
login. The read is `claude -p "<list_changelog, read_changelog,
search_feedback …>" --allowedTools 'mcp__superlogical__*'` with that
account's `CLAUDE_CONFIG_DIR`.

## Where Rex's truth lives

Beside the official docs (above), the server describes itself, and both beat
any notes kept here:

- **Using Rex from an agent:** the `rex` skill, whose guide comes from the
  installed CLI (`rex skill show`), covers sessions, tabs, panes, running
  commands and reading their output. This doc starts where that guide stops.
- **The wire API:** the server serves a full reference for agents at
  `/llms.txt` on its socket: every method with schemas and examples, the
  terminal block's methods, the WebSocket control and data protocols, the
  error codes. Read it before guessing a payload:

  ```bash
  curl -s --unix-socket ~/Library/Application\ Support/rex/server.sock http://rex/llms.txt
  ```

- **The live surface:** `rex api list` and `rex api describe METHOD`; `rex
  actions` (init.lua's and the blocks'); `rex -C <app client> actions --json`
  (the app's own actions with argument schemas, and which ones `repeats`);
  `rex keymap` (the resolved key map, modes included); `rex block inspect`.
- **Probing the Lua** confirms what the reference says on the installed
  build: `rex do -e '<lua>'` prints what the chunk returns, and `rex config check
  FILE` loads a scratch file and names the field or option a call does not
  take. An action runs with less than a script (§ Lessons). What the probes
  found is under § The model and § Lessons.
- **A scratch server** tries config and times it without touching the live
  one: `HOME` set to a sandbox whose `.config/rex` links the working tree,
  then `rex server run`, and every `rex` command under that `HOME` talks to
  it. The `HOME` path must be short, since the socket's path under
  `Library/Application Support/rex` has to fit a Unix socket's ~104 bytes.
  From inside a Rex pane, the pane's `REX_SERVER` outranks `HOME` and every
  command reaches the live server, so each one runs under
  `env -u REX_SERVER -u REX_SESSION -u REX_BLOCK HOME=…`. Background it with
  `( exec env … rex server run ) &`: a shell function's `$!` names a subshell,
  and killing that orphans the server.
  The server log records every control request a client or script makes,
  with its duration, and `os.clock` is wall time in Rex's Lua, so a wrapper
  around `rex.action` can time each action and count its calls. `footprint
  PID` measures a Rex process's memory, and `vmmap --summary PID` separates
  what its allocator holds live from what it keeps free (§ Memory).
- **The app is unseen, and its log is thin.** No screen capture reaches it
  from here, and what the server holds is not always what the app paints
  (§ What the app does not show). A claim about what the user sees is verified
  by the user. The app logs a refused client step in the unified log
  (`log show --predicate 'subsystem BEGINSWITH "com.superlogical"'`), and the
  lab's actions log their failures, and their results on another host's
  session, to `~/.local/state/rex-lab/actions.log`.

## The model

- **The server owns the state:** sessions, each with windows (the tabs), each
  window with one tiled layer and any number of floating layers, and blocks
  (terminals) placed in layers or detached from all of them. It owns layout,
  focus, processes and every terminal's contents, and it outlives the app:
  quitting the app leaves every session running. Stopping the server ends
  every program on it, agents included; the server saves its sessions, tabs
  and block ids, and starts again each program a trust rule names
  (§ Restarting).
- **The app owns the experience:** what is painted, the colours, key handling
  and modes, the sidebar's order, and its own settings, which `twin` does not
  carry (§ Several machines). The server only checks a key map; the client
  decides which mode is active.
- **A control connection attaches to a session before it may call into it.**
  `rex.session.attach` in a script changes which events it hears, not what it
  may call.
- **Actions come from init.lua, block types and the client, and a key binding
  can name any:** the account's `~/.config/rex/init.lua` (`rex.action`, run
  on the server), a block type's methods (`com.superlogical.terminal.*`), and
  the client's own (`pane.*`, `client.tab.*`, `session.select`). A server
  action reaches the client with `rex.client.queue`, which the client that
  pressed the key performs after the action returns.
- **A key press tells an action where it came from:** `ctx` carries `origin =
  "key"`, `session_id`, `block_id`, `client_id`, and `server` when the session
  is another host's. Run from `rex do`, `ctx` is only `origin = "api"`, so an
  action meant to be scripted takes the session and block as arguments too.
- **The app does not say which session it shows.** It stays attached to every
  session it has opened. The lab keeps its own record of where you are
  (`rexkit.state`'s `here`): the session of the last key an action took, or of the
  tab rexd saw you switch to.
- **Events are the integration seam.** Block events carry a terminal's program
  status, title, foreground process, bell, clipboard writes and notifications;
  session events carry windows opening, closing, being renamed, and any layout
  change. Only a running `rex do` script hears them; init.lua is never sent
  events. Anything always-on is therefore a long-running
  script, and a detached block (owned by a session, placed in no layout, shown
  nowhere) is the place to host one.
- **Every terminal knows where it is, not who is looking at it:**
  `REX_BLOCK`, `REX_SERVER` and `TERM_PROGRAM=rex`, as `$TMUX_PANE` does in
  tmux. The block's session is not in the environment. The CLI scopes a call
  from a pane to the session holding `REX_BLOCK` (an explicit `REX_SESSION`
  or `-s` outranks it), so a call from a pane reads a block in another
  session as not found; a tool that acts across sessions drops them, as drive
  does. An API call names the session beside the block, so a tool that makes
  one asks the server which session holds it: `rex whoami --json` with
  `REX_BLOCK` naming the block (`rex-chip`, `rex-steps`, `rex-toast`), or
  `cout setup`'s own lookup. Both machines' apps stay attached to both
  servers' sessions and no client reports its input, so nothing in Rex says
  which screen the person is at; tmux's `client_activity` has no counterpart.

## Protocols that carry agent work

These are Rex's, not ours, and they are what make Rex better than tmux for
agents; a new integration should reach for them first.

- **Program status, OSC 7501.** A program reports its own state to its
  terminal; Rex keeps one record per `id` on the block, draws it on the tab,
  lists it in the Activity sidebar (⌘.) by urgency, raises the app's own
  notification for one that finishes or blocks out of view, answers
  `program_status`, and emits `program_status_changed` with the record and the
  process that reported it. So the lab draws no board and sends no
  notification of its own.
  The grammar is Superlogical's spec
  (`https://www.superlogical.com/rex/docs/build/program-status.md`).
  Claude Code's hooks publish through it (`id=claude`), and so does every
  interactive shell for a command that runs ten seconds or more (`id=shell`,
  `zsh/.config/zsh/rex.zsh`), so a finished build is found as an agent is.
  Rex silently discards a whole report whose `title` or `msg` is not base64
  of one line of UTF-8 within its limits (title 192 bytes, msg 2048): a
  prompt with a `\r` or a multi-line command would leave the badge stale. Both
  emitters make the text one line, every control character a space, and cut
  it to fit before encoding.
- **Copy and paste cross machines in the app.** A copy written to a
  terminal (OSC 52) lands on the clipboard of the Mac you look from, whatever
  host the pane is on. The app's paste (Cmd+V, `pane.paste`) types text, and
  for a copied screenshot or file it saves the file and types its path: on
  this Mac a temporary file, in a pane on another host one it uploads there
  first. Since a pane cannot say where you are, the copy tools copy through
  the terminal in every Rex pane, and also onto the pane host's own
  pasteboard, which is what Neovim's `p` reads there: `toclip` and Neovim's
  `y`. A copy made on one host reaches another host's `p` only through the
  Mac you look from, by pasting. `docs/qiushi-mini.md` § Clipboard owns the
  routing.
- **The foreground process and its cwd** come from the OS through the
  `process` block method, right while nvim or Claude runs: tmux's
  `pane_current_path`. Claude's Ctrl+G editor shares Claude's process group,
  so `process` reports Claude while it is open.
- **A terminal's whole scrollback** comes back as text, HTML (palette slots as
  CSS variables) or VT from `rex capture`, in parts past one control reply
  (§ Lessons). The URL picker and the pane export read it.
- **A block's raw bytes** come from the data protocol (`/api/data`,
  `rex.data.terminal.v1`): a ticket from `data.connect` on a control
  connection attached to the session, then HELLO (`0x01` and the ticket's 16
  bytes) and a WELCOME whose first byte is `0x81`. The stream opens with a
  binary snapshot of the terminal (libghostty's `GHOSTSNP`), then carries
  the terminal's bytes verbatim, with Rex's own events in band as `ESC _
  rex1 ; <stream> ; <json> ESC \` (`resize`, `child_exited`); a closed
  block ends it with close code 4000. `rex attach` is the CLI's own data
  client, the one to watch when re-probing. `cout` records blocks this way
  (`~/dev/cout` README § Recording a Rex block; its `internal/rex` keeps the
  rest of what probing found).
- **Program Resume, OSC 7577.** A program reports the command that starts it
  again; Rex keeps the record on its block, runs the command after a server
  restart when a trust rule in init.lua names it, and shows the records
  (`program_resume_records`) and what each rule keeps (`rex config check`).
  The grammar is Superlogical's spec
  (`https://www.superlogical.com/rex/docs/build/program-resume.md`). Claude
  Code reports through the SessionStart hook `rex skill setup` installs, and
  the steps sidecar reports itself (`rexkit.resume`). What the probes found:
  a report must name the process that will be running, so a wrapper reports
  its target and then `exec`s it; a resumed program runs without its
  wrapper, so it reports again itself or does not come back after the next
  restart; and a rule's path is checked after symbolic links are followed,
  so rule and report both name the real path. A resumed program runs as a
  job of the pane's shell, which is left behind when the program ends.
  Guard: `test-rex-restore.sh` S1.
- **A block's Claude session:** for code that can ask Rex, the status record
  names the Claude process that reported, and Claude writes
  `<config dir>/sessions/<pid>.json` with its session id and directory, which
  the steps sidecar takes (`rexkit.agents`). claude-steps reads files and
  starts no process, so `rex-agent` copies the session Rex's resume record
  names into `~/.local/state/rex-lab/panes/<block>.json` for it
  (`~/dev/claude-steps/docs/design.md` § Contracts other repositories depend
  on): only the Claude Code Rex counts as the pane's program names it, never
  a `claude -p` in its tool shell. Guard: `test-rex-agent.sh` R15–R17.

## Several machines

Each machine runs its own Rex server, and the app on a desk machine shows
the other machines' sessions beside its own in one sidebar.

- **Each mini's server serves its API over Tailscale** as
  `qiushi-mini-rex.tailf7adf1.ts.net` and `qiushi-mini-2-rex.tailf7adf1.ts.net`,
  admitting only the account that enrolled it. The app starts it that way
  from two settings (Settings → Rex Server), which a shell can write too, and
  `tailscale on` serves at once without a restart; a first enrollment prints a
  sign-in link for the owner to approve:

  ```bash
  defaults write com.superlogical.rex rex.server.tailnet-enabled -bool true
  defaults write com.superlogical.rex rex.server.tailnet-hostname -string qiushi-mini-2-rex
  rex server tailscale on --hostname qiushi-mini-2-rex && rex server tailscale login
  ```

  A server started from a shell needs `--tailscale --tailscale-hostname
  <name>`, or it comes back without the address. The node's identity lives in
  `~/Library/Application Support/rex/tsnet`, so a restart keeps the address.
  The first connection after one, or after the first enrollment, takes up to
  20 seconds while the certificate is issued, and the app reports the host
  unreachable until then.
- **The sidebar lists hosts in the order they were added**, and a host
  cannot be dragged: remove it and add it again to move it to the end.
- **The app's hosts are the server's.** **Add Host…** writes to the server's
  list, which is what `rex -S <label>`, `rex do` scripts and the sidebar use.
  The app writes its hosts back the moment `rex hosts remove` takes one away, so
  a stored host is removed in the app, and a config `rex.host` with a stored
  label only earns a warning on each reload. A machine with no screen takes
  `rex hosts add LABEL ENDPOINT`.
- **A key in another host's session runs the config of the app's own
  machine.** The action sees `ctx.server`, and its `rex.call`s travel through
  the app to that host, but its files, processes, `$HOME`, clipboard and `open`
  are the laptop's. `rexkit.host` carries the guards: `run_there` runs a
  command on the session's host through Rex's `rex.exec.session`,
  `read_state` reads the lab's state there, `copy` copies on the app's
  machine; `rexkit.shell`'s `bin` names a tool for a pane by the pane host's
  `$HOME`.
- **Those calls speak the app's API revision, not the host's.** The laptop's
  app on 1.0.1-preview.1 reaches the minis on revision 34, so a method newer
  than that fails there with "needs API revision" while it works on the
  host's own app; `prompt_jump` uses the terminal's `write`, not `input`
  (revision 35), for that reason.
- **Ctrl+V is the app's paste, except to Neovim.** Elsewhere it is Cmd+V
  (§ Protocols that carry agent work). Neovim pastes an image itself
  (img-clip: a file under `/tmp/img-clip`, and in Markdown its link), so
  while Neovim is in front the key goes to it. Rex cannot see that in Claude
  Code's Ctrl+G editor, whose front process is Claude's, so Neovim keeps a
  file named for its block while it runs and the `paste` action reads it
  (`rex/.config/rex/lua/lab/tools.lua`). A pane on another host keeps its
  file there, so it gets the app's paste, whose path img-clip turns into the
  same link (`docs/neovim-image-handling.md`).
- **Rex opens a pane's links on the Mac you look from.** ⌘-click downloads a
  file from the pane's host into Downloads › Rex and opens it, forwards a port
  for a localhost link, and ⌘Y previews every link on screen. `rex open`, run
  in a pane, does the same from the command line, on the app that owns the
  pane: the one showing it. `prefix u` is the keyboard picker over the pane's
  scrollback, which hands the pick to `rex open`; it reaches what is off
  screen. `browser-clip`, the minis' `BROWSER`, is `rex open` in a Rex pane.
  Fullscreen Claude Code's capture is its current screen, broken mid-word by
  its renderer, so scroll to the path first; the picker rejoins a path only
  if the result exists.
- **The app cannot be sent to another host's session.** `session.select`
  queued by an action waits five seconds and gives up ("no host lists it" in
  the app's log). Moving between tabs is therefore the app's own
  `client.tab.next` / `previous`, repeated, which walk the sidebar across
  sessions and hosts; a jump to another host's agent becomes a notice instead.
- **The app's settings are per machine.** The look (theme, vertical tabs, pane
  headers, font) was copied from the mini as `com.superlogical.rex`'s
  `Workspace.*` defaults, which the app reads when it launches. "Prefer
  generated titles" stays off on both, or pane headers show the program's
  name and folder instead of the title it sets.

## Restarting

The server saves its sessions. A restart, an update or a reboot brings back
every session, window and block id, with their labels and layout, each block
running a shell in its directory and, in it, the program the block last
reported, when a trust rule names its command (Program Resume, § Protocols
that carry agent work). Program status starts empty.

- **An update has two steps:** the app's updater replaces the app, and the
  server keeps the old build until `Restart Server…`
  (`client.server.restart`) or a reboot. Every app follows the preview
  channel (`client.update.set_channel`; Settings › Server › Server Version
  chooses the server's apart from the app's): the lab needs what reaches the
  preview channel first, such as `rex.exec.session` (1.0.2-preview.1), on the
  server bundled with each desk Mac's app, since that server runs every key's
  action. `rex-doctor` names a server too old for a call the lab makes.
- **From another machine,** `rex -C <app> do client.server.restart` works
  with Remote Control on, unless the app did not start the running server
  ("isn't available here right now"); AppleScript over ssh waits on a
  permission nobody can grant. Then stop the server and start the app's
  bundled build with the flags the running one shows in `ps` (Tailscale is a
  saved setting). The app reconnects, but never restarts a server stopped
  under it:

  ```bash
  rex --autostart=false server stop
  S="$HOME/Library/Application Support/com.superlogical.rex/RexServer/Versions/<build>/Rex Server.app/Contents/MacOS/rex"
  nohup "$S" server run --listen "unix://$HOME/Library/Application%20Support/rex/server.sock" \
    --websocket-origin-pattern https://rex.superlogical.com --log-max-size 50MiB --max-sessions 64 \
    --max-blocks 1024 --max-windows 64 --max-panes 64 --log-format text </dev/null >/dev/null 2>&1 & disown
  ```

- **An app that stopped updating is replaced by hand** from the newest item
  of its `SUFeedURL` feed, after `codesign --verify --deep --strict`, the
  installed app's `TeamIdentifier`, and `spctl --assess` saying Notarized
  Developer ID: stop the server, quit the app, swap the bundle under its
  installed name, `open` it.
- **Rex brings Claude Code back, on its account.** Its built-in claude rule
  resumes the conversation the SessionStart hook reported, with the flags it
  keeps and `CLAUDE_CONFIG_DIR`, so on the conversation's account: every
  account shares `~/.claude/projects`, and without the variable the
  conversation would resume on whatever account `~/.claude` is logged in to.
  This replaced the lab's own resume, by the rule this doc opens with; `rex
  block call -b <block> program_resume_records` shows what a restart would
  run, and `rex server logs` what it did.
- **What does not come back:** a program its person quit (Rex drops its
  record once it exits), a `claude -p`, a program Rex already tried once, one
  under a wrapper that is not a shell. A conversation quit by mistake comes
  back with Claude Code's own picker (`x --resume`, Ctrl+A for every
  project); a pane or tab closed by mistake, with the app's Undo Close within
  about a minute.
- **The steps sidecar comes back too,** by the command it reported, and finds
  its agent by its own label; with its agent gone it closes its pane, since a
  resumed program leaves the pane's shell behind (`steps.lua`).
- **A pane killed under a running server is not restored,** and its record
  goes with its block: `x --resume` in its directory brings the conversation
  back. The server log records no block's close; its connection losses at
  that second date it, and `docs/recovery.md` § Finding when and why finds
  what killed it.
- **A restart interrupts what is mid-turn,** and nothing waits for a quiet
  moment. Pick it while batches run; `drive status` shows what is working. A
  driven session wakes `interrupted` (`~/dev/drive/docs/batches.md` § When Rex
  restarts); any other shows its interrupted turn on resuming.
- **A restored pane's first shell can be the account's real one** (preview.21
  starts it through login(1), which resets `HOME`), so a scratch server's
  restored panes read the real `~/.zshrc` and resume their programs under the
  real `HOME`. `steps.lua` loads the lab's Lua from beside its script for
  that reason, which keeps `test-rex-restore.sh` on the working tree's.

## Memory

Measured on the mini with `footprint` on a live server and a scratch one.
Rex's resident cost is the app, the scrollback the server holds, and every
long-running script; the layout and idle blocks are nearly free.

- **The server** starts near 16 MB, and an idle block adds about 0.4 MB. A
  working day's session of a dozen blocks sat at about 75 MB.
- **Scrollback is the server's variable cost, and its limit counts cells, not
  lines:** about 7.7 million per block, so some 96,000 rows at 80 columns and
  31,000 at 250. A full scrollback of incompressible text costs about 16 MB;
  repetitive output costs a fraction of that.
- **The server's footprint is a high-water mark.** Closing blocks frees their
  memory to the server's allocator, which keeps it for the next block rather
  than returning it to the system, so the number falls only on a restart. A
  footprint that stays up after blocks closed is not a leak; one that climbs
  past what the open blocks' scrollback can hold is.
- **Each `rex do` script is a whole `rex` process, about 22 MB,** a third of a
  server. `rexd` and each `claude-steps` sidecar's watcher run one, which
  makes the lab's scripts together outweigh the server they serve; a new
  always-on script is weighed against that.
- **The app** sat near 340 MB, a third of it the GPU surfaces it draws into.
- **`cout` keeps a recorder per recorded block,** a Go process of about
  5 MB holding a control and a data connection to the server, and ending
  with the block.

## Lessons

Each is a trap the Rex environment does not reveal; the guard is named where
one exists.

- **A server must not run from the app bundle.** It starts every terminal
  through its own executable, so one `rex server start` ran from the bundle's
  CLI fails each split and new tab (`posix_spawn … no such file or
  directory`) once an update replaces the bundle. The app runs its server
  from its own copy under
  `~/Library/Application Support/com.superlogical.rex/RexServer/Versions/<build>`,
  as § Restarting does. `rex/.local/bin/rex` finds the CLI wherever an update
  moved it, a pane's `REX_BIN_DIR` first.
- **Any `rex` call with no server running starts one.** `--autostart`
  defaults to true and no setting turns it off. The server keeps only a short
  list of the caller's variables (`PATH`, `HOME`, `SHELL`, the locale, the
  user), so a Claude Code tool shell's `NO_COLOR=1` never reaches its panes.
  A tool that only looks passes `--autostart=false`, as drive does on every
  call.
- **A command the API starts with `shell: none` runs under login(1) unless
  `login` is false,** and that root-owned `login` is then what `process`
  reports in front, hiding the program and its Claude Code registry entry.
  `rex run --shell none` sets it; a layout built for `session.create` or
  `session.new_window` must.

- **`rex.call` returns `nil, message`; it never raises.** A call that is not
  checked fails later and elsewhere. `rexkit.api`'s `call` raises on the paths
  that must not continue.
- **Attachment belongs to the connection, and init.lua outlives the
  connection an action runs on.** A remembered "already attached" goes stale,
  and the next call is refused. Guard: `rexkit.api` remembers nothing; a call
  refused as not attached attaches and retries. Inside an action the refusal
  is a bare "stream is not attached to session …", while a `rex do` script's
  ends with `code=conflict`, so the guard matches both.
- **Actions run the code loaded at the last `rex config reload`.** A `rex do`
  test loads everything fresh, so it passes while a key press still runs the
  old code. Reload after editing anything init.lua requires, on each machine;
  the reload reads the required modules again.
- **Cmd+V can reach a program as the key `super+v`, not a paste.** Neovim
  then typed the literal `<D-v>`; it maps `<D-v>` to its clipboard paste
  (`nvim/.config/nvim/lua/config/keymaps.lua`, pinned by
  `test-clipboard.sh`), so it reads its host's pasteboard rather than the
  app's clipboard. A real paste arrives as a `paste` block event, bracketed.
- **One long paste into Claude Code is not typed text.** It folds a paste of
  over 800 characters or three newlines (fewer in a pane of about ten rows)
  and gives it to the model as pasted content, where a slash command never
  runs and `claude/.claude/hooks/pasted-command-check.py` stops the message.
  So `rex/.local/bin/rex` hands `rex send --submit`, however it is written,
  to `rex-submit`, which sends a Claude Code pane the same text in pieces
  that do not fold; other panes get Rex's own paste. A call that names Rex's
  binary by path is not covered. drive needs none of this: it types one line
  of at most 500 bytes and attaches the rest as a file. Text sent this way
  carries no mark that an agent wrote it, so a session writing in its own
  name says so in the first line.
- **`rex send-key` is not the app's keyboard.** It encodes a chord itself:
  Hyper+Z reached a program as `ESC z` from `send-key` and as `ctrl+z` from
  the app. What a key does in a pane is
  tested by pressing it.
- **An action has no `rex.sleep`, `rex.wait` or `rex.stop`;** those are a
  `rex do` script's. An action that waits uses a shell sleep
  (`rexkit.shell`'s `pause`), and one that waits on a block polls it, since
  it hears no events.
- **A key's action holds the keys after it until it returns,** so slow work
  in one freezes the tab (an 18 s `gwt list` retired the worktree picker).
  Slow work runs detached (`rexkit.shell`'s `spawn`) or in a pane.
- **A fork costs an action about 5 ms, more than all the API calls of a key
  press together.** The hot keys (pane focus, the tab keys) fork nothing:
  `rexkit.state` makes the state directory once, at load, and reads and
  writes its files in Lua. A new helper that shells out stays off those paths.
- **A binding's args are checked against its action's `args` JSON Schema**
  when Rex resolves the keymap. The warnings show in `rex keymap` (the
  `client.keymap` diagnostics), not in `rex config check`, and a call from
  `rex do` is not checked at all.
- **Actions, and panes the server starts, get the server's bare system
  PATH.** Homebrew and `~/.local/bin` tools are missing unless the action or
  script sets PATH itself (`rexkit.shell`'s `PATH`, or `rex.exec`'s `env`,
  which also finds the program on it).
- **The `rex` CLI probes any terminal its stderr is attached to,** and the
  terminal's reply arrives on stdin as phantom input. A script that reads keys
  and calls `rex` sends rex's stderr elsewhere.
- **Client actions from outside the app need Remote Control** (Rex Settings →
  Rex Server); from a key press they need nothing. A CLI test of an action
  that queues a client step exercises only the server half.
  `rex api call client.action` with `server` set runs an action as another
  host's key would, on a session of the server it calls.
- **A question goes to the command palette** (`rex.ui.input`,
  `rex.ui.pick`, server API revision 17), never to a picker in a split. Rex
  refuses one inside `pcall` or `xpcall`, which is how `lab.action` runs an
  action to log its failure, so an action asks in its unprotected `ask` step
  and also takes the answer as an arg, for `rex do` and the tests
  (`rex/.config/rex/lua/lab/action.lua`).
- **The app's history is Navigate Back and Forward** (⌥⌘[ and ⌥⌘]), across
  panes, tabs, sessions and hosts; `session.recent` and the recent-pane
  actions the docs list answer "isn't available here right now". `prefix
  Tab` and `S-Tab` bind them.
- **A client step runs after the action returns, and the app learns of a new
  window later still.** A tab step queued right after `session.new_window`
  lands one tab too far, in the next session. On this host the action selects
  the new tab instead; on another host's it waits half a second for the app.
- **The app's `client.tab.goto` counts every session's tabs in the sidebar.**
  Per-session numbers, as tmux keeps them, step from the current tab with
  `client.tab.next` / `previous`; `session.focus_next_window` does not wrap.
- **A mode shows a panel of its keys while it is active, and so does a key
  sequence (`ctrl+a>x`).** Both swallow a key nothing binds; `exclusive` is
  `rex.mode`'s one option, and `rex.unbind("mode/key")` blocks a key in a
  mode. The prefix is a mode, with `escape` to leave it. The panel cuts off
  its right column when rows run long (unreported), so a mode keeps its rows
  few and its action titles short.
- **The app evens out a new split when "Balance splits on creation" is on,**
  after the action that made it returns, and no pane is shorter than two rows.
  A pane meant to be small sizes itself once it has started.
- **Events reach a `rex do` script only once its top level has returned.** A
  loop that also polls is `rex.wait(event, timeout)`, which hands over the
  events that arrive meanwhile.
- **A `rex do` script's `rex.block_id` is its pane's block only without
  `-s`;** with `-s` it is nil. A script that closes its own pane, as
  `steps.lua` does, closes nothing when started with `-s`, and its pane
  closes with it only because nothing else runs there.
- **Rex's Lua forks only through `rex.exec`:**
  `os.execute` and `io.popen` raise. A module that raises while init.lua
  loads leaves the server with no key bound, so `ctrl+a` reaches the shell as
  `^A`; `rex config check ~/.config/rex/init.lua` names the line. A command
  is stopped when the action or script that started it returns, unless
  `rex.exec.start` started it detached. Guard: `rexkit.shell` is the one
  place that forks, but for `rex.exec.session`, which runs a command on the
  session's host, through that host's server, with the login `PATH`; its
  `output` carries stderr too, and it takes `cwd`, `env` and `timeout`.
- **A control reply carries at most 1 MiB.** A `format` call past it is a
  `too_large` error, reached by the HTML long before the text. `rex capture`
  reads in parts, so anything reading a whole scrollback uses it, as `rex-urls`
  and `rex-export` do.
- **A data stream lasts only as long as the control connection that asked
  for its ticket:** closing that connection cancels the stream (close code
  1001). A reader keeps both open and drains the control side's session
  events, or they back up until the server closes it (`cout`'s
  `internal/rex`).
- **A server started with `rex server run` leaves `REX_SERVER` unset in its
  blocks,** where the live server sets it. A tool that finds its server from
  a block falls back to `~/Library/Application Support/rex/server.sock`, as
  the `rex` CLI does (`cout setup`). So a scratch pane with no command, the
  account's real login shell, reaches the live server through `rex.zsh`'s
  `rexd`: give every scratch pane a command with `login = false`.
- **Rex drops a payload key it does not know, with no error,** so a renamed
  key makes a call succeed and do something else. Guard: `rex-doctor` checks
  every call the Lua and the tools make against each known server's schemas,
  reading only, and `test-rex-lab.sh` presses the actions on a scratch
  server of the build the app bundles, the one the next restart runs.
- **The app owns the colours.** It pushes its theme to every terminal on the
  server, so a server-side `set_theme` is overwritten (it only sets what
  programs see when they query colours). Following our theme means switching
  the app's theme, which knows Ghostty themes only once imported. The import
  is each machine's app setting, made on its local app client:
  `rex do -C <client> client.theme.import path=<ghostty theme file>`, the
  client found as `rex-theme` finds it. A switch names the theme by its id:
  `client.theme.change` fuzzy-matches a name and can land on a neighbour.
  The change refuses while the app has no window (the mini's, often); a
  closed app reads its settings when it opens, so a theme it already has can
  be written there. `docs/theming.md` § The Rex app.
- **A Rex terminal does not inherit the Claude account choice.** Launch
  Claude with the `x` launchers or an explicit `CLAUDE_CONFIG_DIR`.
- **Claude reports SessionStart before it writes its sessions file,** so a
  lookup made on that first report retries for a moment.
- **A Claude Code hook has no terminal.** Claude Code runs each hook in a
  session of its own with no controlling tty, so `/dev/tty` fails, and its
  `terminalSequence` hook output refuses any OSC but 0, 1, 2, 9, 99 and 777.
  `rex-agent` writes to the tty of the process `CLAUDE_PID` names (set for
  hooks, undocumented); a Claude Code with no terminal, headless or driven,
  gets no report. Only a caller without the variable walks its ancestors, at
  5–20 ms a `ps` that every hook waits on. Text crosses into bash already
  encoded, since jq's `@tsv` escapes a backslash and `read -r` keeps it.
  Guard: `scripts/.local/share/dotfiles/tests/test-rex-agent.sh`.
- **Nothing in a pane's environment says where its viewer is.** Its
  environment is the server's. Opening goes through `rex open`, which asks
  the server which app owns the pane; a copy tool tests `REX_BLOCK` and
  copies through the terminal: `toclip` and Neovim's clipboard gate, pinned by
  `scripts/.local/share/dotfiles/tests/test-toclip.sh` and
  `nvim/.config/nvim/tests/test-clipboard.sh`.
- **Claude Code does not recognise `TERM_PROGRAM=rex`** and prints URLs as
  plain text unless `FORCE_HYPERLINK` says the terminal takes OSC 8 links.
  `rex.zsh` sets it in every Rex shell, and `.zshenv` takes it back out of
  Claude Code's tool shells (`docs/zsh.md` § Lessons learned). The app opens
  those links on ⌘-click, as it does plain-text URLs. The links tab of
  `rex-demo` is the check, worth repeating after a Rex update.

## What the app does not show

Each of these reaches the server and never the screen, or was not seen
there, so nothing essential depends on them:

- **Toasts:** floating layers are painted (floating panes show), but the
  lab's toasts (`rexkit.feedback`'s `LAYER_TOASTS`) stay off, untried since.
  An action reports through the app instead: a raised error, or the palette.
- **Names set through the API:** a block or window label changed by
  `set_block_label` / `set_window_label` did not reach the pane header or the
  sidebar, though rexd's tab numbers, set the same way when a tab opens, do.
  Untested since generated titles were turned off.
- **The pane header** draws the terminal's title as plain text, with no
  colour, so a styled status belongs in Claude's own statusline.
- **Block types of our own** load and work on the server but cannot be drawn
  (§ Block plugins).
- **The web client** (`session.open_on_web`) sits behind Superlogical's own
  sign-in.

## Block plugins

A block type of our own was built and loaded on a scratch server. Findings,
for whoever tries again after a Rex update:

- **Loading:** every executable in `~/Library/Application Support/rex/blocks`
  (or `--block-dir`) starts with the server, and only at its start. It serves
  the control protocol over HTTP at an address it writes to fd 3
  (`REX_BLOCKSERVER_INFO_FD`), and its methods, actions and events join the
  API like the terminal's.
- **Drawing:** `data.connect` on its block fails ("block data provider not
  found"), Rex never asks a plugin for data, and the app draws an
  "Unsupported block" card for any creator but the terminal. The probe after
  an update: does `data.connect` on a plugin block succeed?
- **Removing a plugin takes a server restart:** with its executable deleted
  and its process stopped, the creator stays listed, its methods dead.
- **Two hazards on a live server:** a creator name with an underscore loads,
  then makes every `session.create` fail; a plugin may claim
  `com.superlogical.terminal` and silently replace the terminal.

## What the lab builds

The package is `rex/`; `rex-demo` builds an `agents-demo` session that shows
the agent pieces working without spending Claude turns. Its Lua splits in two
under `rex/.config/rex/lua/`: `rexkit/`, the library the actions, the `rex do`
scripts and the tools share, one module per concern (calls to a server,
agents, layout geometry, which host does the work, feedback, shell, state);
and `lab/`, the config itself, one module of actions per domain defined
through `lab/action.lua`, which notes where each key was pressed and logs
failures. `init.lua` only loads them, and its header maps them.

- **The tmux keys** (§ Keys), on Rex's own API: pane focus that passes
  `ctrl+h/j/k/l` through to nvim and fzf, per-session tab numbers kept by a
  watcher (`rexd`, in a detached block a Rex shell starts), a split in the
  directory the pane works in, pane mode's hold and put across tabs, rename
  in the palette, and a URL picker and pane export over the block's
  scrollback. Where Rex has its own action the key binds it, as pane mode's
  push and pick, the floating shell and the way back do.
- **Agent status:** every Claude in Rex publishes its state over OSC 7501
  (`rex-agent`, from the hooks), which the app draws on the tab and in its
  Activity sidebar and notifies (§ Protocols that carry agent work). It is only what a hook
  reported: its hooks do not see a deny, an interrupt, a typed `/compact`, a
  queued turn or a held message from another session, so the badge can read
  working or blocked for a session idle at its prompt. Code that must know
  reads Claude Code's own registry status (`sessions/<pid>.json`), as
  `~/dev/drive` does (its `docs/sessions.md` § Where a turn stands).
- **claude-steps beside the agent:** a split that runs `claude-steps show` for
  the agent next to it, redraws on each of its status events, and closes with
  it.
- **Restores through Rex:** Claude Code and the steps sidecar come back after
  a restart by Rex's Program Resume (§ Restarting), and `rex-agent` keeps the
  block's session file for claude-steps from Rex's record. An agent that runs
  a command for the human to watch uses `rex run --wait` and `rex capture`,
  which Rex's own skill teaches.
- **The status chip** is a Claude pane's label (`rex-chip`). A restored pane
  keeps its label, so it can come back wearing the last session's chip, which
  `rex-chip` and `rexd` take for no name (`test-rex-chip.sh` K12).
- **Theme:** `rex-theme`, run by `theme-set` on each machine, makes the app
  paint the terminal theme (`docs/theming.md`).
- **Default file handler (`rex-edit`, `rex-edit-install`):** `rex-edit-install`
  builds `~/Applications/Neovim.app` and sets macOS default file handlers via
  `duti` on each desk machine (`mac`, `mini2`; `--status` verifies) so Finder
  and `open` open text, Markdown, config and source files in a new Rex tab
  through `rex-edit`, falling back to a standalone Ghostty window when Rex is
  closed. Two traps stay pinned in the tools: macOS refuses `dyn.*` UTIs with
  `-50`, so `Neovim.app` declares `UTImportedTypeDeclarations` for extensions
  macOS leaves dynamic (and waits briefly for `lsregister`/`duti` to commit
  asynchronously through `lsd`); and `ghostty/.config/ghostty/config` sets
  `wait-after-command = true`, so the fallback passes
  `--wait-after-command=false` beside `-e` so `:q` closes the window.

It reaches into other packages, which is where a change to them can break it:
the Claude hooks in `claude/.claude/settings.json` (each guarded by
`$REX_BLOCK`, so a no-op outside Rex), the Rex step of
`scripts/.local/bin/theme-set`'s `reconcile`, `zsh/.config/zsh/rex.zsh`, the yank-path block
in `nvim/.config/nvim/lua/config/autocmds.lua`, the clipboard gate and the
Rex mark in `nvim/.config/nvim/lua/config/options.lua`, img-clip's
insert-mode paste in `nvim/.config/nvim/lua/plugins/img-clip.lua`, the Rex route in
`scripts/.local/bin/toclip`, the jump mod's `alt+j` that `cmd+j` writes
(`claude/.claude/mods/jump`), and `~/.config/rex` as a real directory
(`docs/stow-layout.md`).

## Keys

`rex keymap` is the authority, and `rex/.config/rex/lua/lab/keys.lua` holds
every binding. The shape:

- **`ctrl+a`** enters the `prefix` mode for one key, as tmux's prefix does;
  `escape` leaves it, and `ctrl+a` again sends a literal `ctrl+a`.
- **Panes after the prefix** follow tmux: `|` `-` split, `hjkl` focus, `HJKL`
  resize, `z` zoom, `X` close, `space` side by side or stacked, `b` to a new
  tab, `Z` a new floating pane, `M` rename, `C-k` clear with scrollback, `p`
  pane mode (`hjkl` move the pane, `HJKL` resize, `space` as above, `e`
  balance, `g` hold, `p` put, `G` release, `w` move it to a tab, `Esc` or `q`
  leave).
- **Tabs and sessions after the prefix:** `1`–`9` this session's tab N, `C-h`
  `C-l` (`C-p` `C-n`) previous and next, `Tab` and `S-Tab` back and forward
  through where you were (§ Lessons), `c` new tab, `N` new tab here, `x` close after asking
  (`y` closes, `n` or `escape` keeps it), `m` rename, `T` `(` `)` sessions, `$`
  rename the session.
- **Snippet browser.** Press `ctrl+a` then `;` or choose **Browse TabType
  Snippets** in the palette. The viewing Mac needs a running TabType with
  **Browse Rex Snippets** in its menu while Rex is frontmost. The key sends
  only a local notification. TabType owns the panel and resolves this pane's
  overrides even on another host. A second terminal would change the focus
  it reads. Type immediately to search keys, titles and text. Press `Tab`
  to browse, `Space` to expand and `/` to return to search. Use `Cmd+C` to
  copy the template or `Return` to accept. See `~/dev/tabtype/docs/popup-ui.md` for the focus contract.
- **Drive decisions.** After the prefix, `d` opens the focused driver's
  live batch on the session host. Drive identifies the conversation running
  in that pane, so a reused tab doesn't inherit the previous driver's link.
  If the lookup is unavailable or finds no driver, `d` opens All.
  `D` always opens All on the other host (laptop or Mini 2).
  The pages read existing records. An unavailable host says nothing about
  its pending decisions. When the app cannot open a local browser the
  action copies the link to the remote client. The headless mini has no
  page. See [reporting](../claude/.claude/skills/drive-session/REPORTING.md)
  for direct links.
- **Tools after the prefix:** `y`/`Y` copy path, `g` gopen, `G` my open planlab PRs, `u` URLs and
  files, `e` export, `S` steps sidecar, `i` the floating status chip.
- **Without the prefix:** `ctrl+h/j/k/l` pane focus, `` ctrl+` `` the quick
  terminal, `ctrl+v` paste
  (§ Several machines), `cmd+up/down` send `ctrl+home`/`ctrl+end` to the pane,
  `ctrl+shift+up/down` every tab in sidebar order
  across sessions and hosts, `shift+up/down` move the tab, ⌘⇧S the steps
  sidecar, `cmd+j` in a Claude Code pane the list of your prompts (the jump
  mod, `docs/claude-mods.md`); the app's own ⌘. for Activity.
- **Hyper never reaches a terminal.** Caps Lock is Hyper through Karabiner,
  and Raycast takes the Hyper chords it has hotkeys for before Rex sees them.
  Rex passes any other one to the pane, where Caps+Z arrived as ctrl+z and
  suspended the program (Caps+D would end the shell), so `keys.lua`
  binds every Hyper chord to a handled no-op. A Rex binding on a Hyper chord
  goes above that key's no-op. No test holds the rule.

## Open questions

- **Display:** whether API-set names reach the pane header and the sidebar,
  and whether the lab's toasts paint now that floating layers do
  (§ What the app does not show).
- **The app's share of scrollback:** whether the app keeps its own copy of
  each block's scrollback, doubling § Memory's per-block cost; the probe is
  the app's footprint while a pane it shows fills its scrollback.
- **The stray `^b` after a paste in Neovim:** seen sometimes before Ctrl+V
  went to Neovim's own paste there; whether the app's paste or something else
  typed it was never probed.
- **Copying a command from Rex:** no key copies the latest command
  (`prefix o` is free). An action would run `cout --print
  --pane <block>` and hand the text to `rexkit.host.copy`; on another host's
  session `host.run_there` trims trailing space, so the text would travel
  base64-encoded.
