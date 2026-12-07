# tmux workflow guide

**Status: legacy.** Rex is the terminal and the multiplexer on every machine
(`docs/rex.md`), and its keys (`docs/rex.md` § Keys) carry this setup's muscle
memory. This guide and the design docs it names describe the tmux setup as it
stands, for a tmux session still running and as the source the Rex keys port;
a question about a key or a workflow is about Rex unless it names tmux.
Unbuilt tmux ideas are in `roadmap.md`.

How this setup is meant to be *used*, organized around everyday scenarios rather
than a wall of keys. A grouped cheat sheet lives at the very bottom for quick
lookup once the workflows are familiar.

**Prefix = `C-a`** (or `C-b`). "`prefix X`" means press the prefix, release, then `X`.

## The mental model (read this first)

Everything is three nested levels, and most of what you do is moving between them:

- **Session = a project.** It survives closing the terminal; you attach/detach to it.
- **Window = a task within the project** (often one git worktree). Like a tab — you see one at a time; the status bar lists them.
- **Pane = a tool inside the task** — a coding agent, a `pnpm dev` server, a scratch shell — all visible at once via splits.

So: *which project?* → session. *which task/branch?* → window. *which tool?* → pane.

---

## Sitting down: jump into a project (sessions)

You open the terminal and want to get into something.

- **`prefix T`** opens the **sesh** picker — fuzzy-find a project, recent dir, or config and jump straight in (creating the session if needed). Inside the picker: `C-a` all · `C-t` tmux sessions · `C-g` configs · `C-x` zoxide dirs · `C-f` find dirs under `~` · `C-d` kill the highlighted session · `Tab`/`S-Tab` move.
- **`prefix BTab`** flips to the **last session** — the fast toggle between, say, work and a personal project.
- **`prefix C-f`** jumps to a session by name; **`prefix C-c`** starts a fresh empty one — name it with `prefix $` (below) so `prefix T` finds it later.

At the end of the day, **`prefix d`** detaches — every pane keeps running in the background. Reopen the terminal (or `tmux attach`) and it's exactly as you left it: dev servers still up, agents intact. Done with a project entirely? **`prefix Q`** kills every *other* session, leaving just this one.

## Keeping things findable (renaming)

The picker and status bar are only as useful as your names.

- **`prefix m`** renames the **current window**.
- **`prefix M`** renames the **current pane** in a popup text field, prefilled with its existing label; the label is taken verbatim. `Enter` applies, **`Esc` cancels**, and submitting it **empty** (`C-u` wipes the line) clears it. The label shows on the pane's **border**, and the program inside (Claude Code's `✳ …`) can't repaint over it; clearing hands the title back to the app, and the border row stays only while another pane in the window still shows something there.
- **`prefix $`** renames the **current session** (tmux's built-in). Do it when a session's default name (`0`, `1`) is meaningless, so `prefix T` reads well.
- For a pane *other* than the current one, use the command prompt: **`prefix :`** then **`rename-pane "label"`** / **`unname-pane`**, which tab-complete like native commands.

The worktree popup names windows after their branch automatically; rename ad-hoc windows (`prefix m`) so browsing with `prefix C-h`/`C-l` makes sense.

## The Claude context chip

A Claude pane shows **account · model:effort · 5-hour · 7-day · model-weekly ·
context** on the top-right border
(`yan opus-5[1m]:high 5h:23 7d:41 Fable:15 ✳ 37%`). Each percentage turns
yellow, then red, as it becomes urgent; while calm the 5-hour and 7-day pair
is a quiet blue and the model-weekly quota is muted. The order is the
priority: as a pane narrows it loses the model-weekly quota first (a
half-width pane already hides it), then the 5-hour and 7-day pair, then the
model, then the account. Context remains at every width.

The account is the quota lane, not a generic process label. The model-weekly
number comes from headroom because Claude's payload lacks the model-scoped limit.
Mechanics, cache freshness, responsive thresholds, and cleanup ownership:
`scripts/context-chip.md`.

## What has run in each session (the board)

Several agents are running and you can't remember whether this one was reviewed, or whether the docs pass came before or after the last commits. Don't ask the session: that costs it a turn.

- **`prefix S`** opens the board: one row per pane running Claude, starting on the pane you pressed it in. Each step column (review, verify, docs, …) shows **when it last ran** (`11m`, `2d`) and **`+N` commits since**, bold when there are any; `read` in front means the skill's file was only read, `named` that a prompt only named it, `·` that nothing matches. **`no collect`** dates the newest round dispatched with no collect seen. The row ends with the session's PRs and your latest note; `!` before a title means its transcript was read with something missing.
- The **preview** is that session, newest first: each step's latest run and the commits since, the rounds with no collect seen, your notes, then its **steps**, which are what ran under a step column and your notes, with the commits between as a count.
- **`tab`** flips the preview to the session's whole history: every skill, round, commit with its subject, PR and compaction.
- **`enter`** switches to the pane. **`ctrl-n`** writes a **note** for that session (free text; it follows the session across resumes). `ctrl-d`/`ctrl-u` scroll the preview.
- In a Claude pane's shell: `claude-steps show` (`--all` for the history), `claude-steps note <pane or session> <text>`.

The board reads the sessions' transcript files and tells the sessions nothing. The columns and their colours are in `~/.config/claude-steps/config.toml`.

## Codex status surfaces

Codex keeps **branch · PR** in its footer. In tmux, the top border shows
**compact workspace path │ context · 5-hour · weekly · model/reasoning/priority**,
ordered so narrow panes lose the rarely changed model group first. Paths use
the same convention as Claude (`~/dev/.worktrees/main/feat/x` →
`planlab/main`). The ordered native fields live in `[tui]` in
`~/.codex/config.toml`; implementation details stay with the code.

## Starting a new task on its own branch (worktrees)

You want to work on a feature without disturbing `main` or another agent — give it an isolated checkout.

- **`prefix W`** opens the worktree popup for the current repo (`»` marks the one you're in, `*` marks dirty; preview shows each one's git status + recent commits, `ctrl-d`/`ctrl-u` scrolls it).
- Type a branch name and press **`ctrl-n`** → it creates `~/dev/.worktrees/<repo>/<branch>`, opens a window named after the branch, seeds gitignored files (`.env*` …) from the main worktree, puts the new path on the clipboard, and runs the Node install (by lockfile) chained with the post-create command — default `x`, so the agent is already starting when you land. (`@worktree_auto_install off` / `@worktree_post_create_cmd off` to disable.)
- Press **`enter`** on a listed worktree to jump to its window (created if it doesn't exist yet).
- Press **`ctrl-y`** to copy the highlighted worktree's path and close — `prefix y` for a worktree you're not in. With rows marked (`tab`, `ctrl-a` for all), it copies every marked path, one per line. The list opens at once; the `*` and `· merged` marks fill in a moment later.
- Mark several with **`tab`** (or all with **`ctrl-a`**) and press **`ctrl-x`** to remove them as one confirmed batch — deletion is instant, dirty ones need an extra explicit discard, and branch deletion is offered in aggregate.
- Press **`ctrl-g`** to *reap*: batch-remove every clean worktree whose content has reached the trunk, including squash and rebase merges — end-of-week cleanup in three keystrokes.
- Press **`ctrl-p`** to pick an open GitHub PR and check it out into a fresh worktree (`ctrl-o` opens it in the browser instead).

One worktree per window keeps parallel agents from stepping on each other. (See `scripts/worktree.md` for the design.)

## Organizing a project's windows (windows = tabs)

Within a project you'll have a few windows — worktrees, a notes window, a long-running process.

- **Create:** `prefix c` (at the end) or **`prefix N`** (right after the current one).
- **Move:** `prefix C-h` / `prefix C-l` for previous/next (`prefix C-p` / `C-n` also work), **`prefix Tab`** for the last window, **`prefix 1`–`9`** to jump straight to one by number.
- **Reorder:** `Shift-Left` / `Shift-Right` (no prefix) slide the current window left/right.
- **Rename:** `prefix m`. **Close:** `prefix x` (asks to confirm — it's a whole task).

When the terminal narrows past `@window_collapse_width` (default 80 cols),
inactive tabs **collapse to just their number badge** so a row of worktrees
stops crowding the bar; the current window keeps its full name. They expand as
you widen — live, without reload. Tune with
`tmux set -g @window_collapse_width <cols>` (`0` disables).

## Seeing tools side by side (panes = splits)

A typical task window: agent on one side, dev server on the other, a scratch shell below.

- **Split:** **`prefix |`** side by side, **`prefix -`** stacked — both open in the current pane's directory.
- **Move between panes:** `prefix h/j/k/l`, or **`Ctrl+h/j/k/l` with no prefix** (these also hop in and out of Neovim splits seamlessly).
- **Focus one:** **`prefix z`** maximizes the pane into a **floating overlay** — the rest of the window stays visible *and live* behind it, so a build or another agent keeps scrolling while you read. `prefix z` again puts it back exactly where it was. (Stock fullscreen zoom is `prefix C-z`.)
- **Quick shell:** **`prefix Z`** pops up a **throwaway shell at the current pane's directory** — check `git status` or an `ls` next to a running agent without splitting a pane off. `C-d` closes and disposes of it; it's smaller than the float and rounded-bordered so the two never look alike (in a float, `C-d` would kill your real process).
- **Rearrange:** **`prefix p`** — see below. **Close:** just exit its shell (`C-d`); `prefix X` force-kills a stuck pane. In a window's **only** pane, `C-d` on an empty line is refused so a stray keystroke can't take the whole window with it — type `exit`, or `prefix x` (which confirms). The guard lives in `zsh/.zshrc`.

**Clicks stop working** — tab and pane clicks do nothing, except now and then
when the mouse had not moved. After losing a right-button release, Ghostty
reports every motion as a right-button drag (SGR `34` instead of `35`), so
tmux reads the next left press as an unbound `MouseDragEnd1` and hands it to
the pane.
**Fix: right-click once in any pane** (Esc any menu that opens); ⌘Q Ghostty if
that fails. To confirm: `kill -USR2 <tmux pid>` toggles
`~/tmux-server-<pid>.log` (`mouse input (SGR)`, `mouse key is …`); it grows by
hundreds of MB a minute with Claude panes open, so toggle it off within seconds.

### Rearranging panes (`prefix p`)

One key instead of five you can't remember. `prefix p` enters a **sticky** mode
— it stays until you leave, so you nudge, look, nudge again — and the row under
the status bar turns into the cheat sheet while you're in it. Any unbound key
drops you out, so you can't get stuck.

The one rule for `h/j/k/l`: **push the pane that way — if something's there,
trade places; if nothing is, become the wall.** So in a stacked split, `l` on
the bottom pane makes it the full-height right-hand column; side by side, `h`
on the right pane swaps the two. Same key, both behaviours, nothing to
remember.

| In pane mode | |
|--|--|
| `h/j/k/l` | push the pane (swap, or move to that edge) |
| `H/J/K/L` | resize · arrow keys move the *cursor* between panes |
| `g` / `p` / `G` | hold this pane (leaves the mode, so you can walk to any window or session) / put the held pane here / release the hold |
| `w` | pick another window of this session from a popup with a preview; `Enter` moves this pane there |
| `u` | undo the last push · `e` spread evenly · `Space` toggle row/column |
| `z` | float it · `b` break it into its own window |
| `Esc` | done |

**Inside a float** only `prefix z` (close), `prefix d`, and `prefix [` (copy
mode) work — the rest of the prefix keys are deliberately switched off so a
stray `prefix x` can't kill something behind the overlay.

While a pane is held, the row under the status bar says **✋ HOLDING** and what
it is, through ordinary window navigation; `prefix p p` puts it down as the
full-height right column of the window you're in, and you stay in pane mode to
place it with `h/j/k/l`.

Float and restore design: `scripts/float-pane.md`. Directional push, undo, and
hold/put/pick: `scripts/pane-mode.md`.

## Reading back & copying output (copy mode)

### Copy a command and its output

- **`cout`** or **`cout 1`**: copy the latest completed command and its output.
- **`cout N`**: copy the Nth most recent command; `cout 2` selects the previous one.
- **`cout --print N`**: write the same text to stdout instead of the clipboard,
  e.g. to hand an agent a failing run; `--pane %3` reads another pane.
- **`prefix o`**: copy the latest command from the selected pane. This overrides
  tmux's stock next-pane shortcut; use `prefix h/j/k/l` for pane navigation.

Run `cout` as a standalone command. Copies, empty prompts, and cancelled input
do not count toward the index, so repeated copies return the same result. A
successful copy prints **`Copied "<command preview>"`**, truncated to 40 characters;
the shortcut shows that notice in the status line. Pasted text is a Markdown
code block: `# run from <directory>`, the directory the command was started
in, then `$ <command>`, then terminal output with colors removed and wraps
joined. Zsh's visible `%` marker is retained when output lacks a final newline.

Indexes belong to the current shell. A nested Zsh gets a separate index;
exiting restores the parent's. The parent's `zsh` or `ssh` entry contains the
whole interaction. `zshreload` starts a fresh index. Full-screen applications,
oversized output, and missing or incomplete recordings leave the clipboard
unchanged. A pane using another output logger cannot start a `cout` recorder.
Design, byte limits, and recovery: `docs/zsh.md` § Copying a command and its output.

### Retention and cleanup

Scrollback retains **10,000 lines per pane**. `cout` independently retains up to
**50 completed commands per pane**, shared across its shell sessions. Clearing
scrollback with **`prefix C-k`** leaves those recordings available; clean pane
closure removes them. Let these limits expire old output and close finished
panes or sessions as work ends; routine full-server resets are unnecessary.

For a changed scrollback limit, reload the tmux config with **`prefix r`**, then
open new panes. New panes also pick up changed recording limits. `zshreload`
refreshes shell hooks but reuses the running recorder, so it does not apply
recorder-limit changes. After opening a new pane or enabling the hooks, run the
command you want to capture; earlier output cannot be recovered by `cout`.

### Browse and select scrollback

- Enter with **`prefix [`**; leave with `q` or a quick **double-`Esc`** (a single `Esc` won't exit — see below).
- Scroll: `C-u`/`C-d` (10 lines), `j`/`k` (one line), `gg`/`G` (top/bottom), `/` to search forward.
- Select + copy: `v` start selection, `C-v` rectangle, `H`/`L` to line start/end, `y` to copy and exit.
- Botched a selection? Tap **`Esc`** once — it clears the selection but *stays* in copy mode at the same scroll spot, so you just re-`v`. A lone `Esc` never tears down copy mode and dumps you at the bottom the way stock tmux does. To actually exit via `Esc`, double-tap it within ~0.4s (tunable: the `sleep 0.4` on the binding in `tmux.conf`).

## Browsing past copies (`prefix =`)

Copy-mode `y` puts text in the macOS clipboard (tmux forwards it to Ghostty as OSC 52) **and** in a **tmux paste buffer**. The buffers stack up to 50 deep, so the last 50 things you copied are all still there — `prefix ]` only ever gives back the newest one.

**`prefix =`** opens the full stack as a zoomed, searchable list:

- **`Enter`** — paste the selected buffer into the current pane.
- **`/`** — search by name *or content*, so you can find a copy by a phrase inside it; `n`/`N` step through matches. (`C-s` does the same, and `f` filters by format instead.)
- **`d`** — delete the selected buffer. Stock tmux deletes with `prefix -`; that key is a stacked split here.
- **`e`** — open the buffer in `$EDITOR`. Useful for trimming a long agent response down before pasting it somewhere.
- **`v`** — toggle the preview pane, for when one line of each buffer isn't enough to tell them apart.
- **`q`** — exit.

`prefix #` also lists buffers, but as read-only output you can't act on — `prefix =` is the one worth remembering.

## Jumping to a string on screen (flash-style)

When you can *see* the word you want — a path, a SHA, a function name — `prefix s` gets the cursor there without scrolling or stepping through `/` matches.

- **`prefix s`** dims the pane; start typing the target and every match gets a letter label *live as you type*. Press a label to jump the copy-mode cursor onto that match (it starts a selection, so `y` copies). The nearest match is tinted differently and is also reachable with **`Enter`**. Type more to narrow; **`Esc`** cancels. If your typing leaves a single match, it jumps automatically.
- **`C-s`** does the same from *inside* copy mode, so it composes with `prefix [`.

A vendored, flash.nvim-style tool in `scripts/easyjump/` (see its `DESIGN.md`) — distinct from `prefix u`, which only grabs URLs.

## Quick helpers

- **`prefix u`** — fuzzy-pick any URL from the visible scrollback and open it in the browser. (`Cmd+Shift+click` opens one directly — Cmd-click is Ghostty's link click, and Shift bypasses tmux's mouse capture.)
- **`prefix y`** — copy "this pane's path" to the clipboard: when the pane is running Neovim, the **absolute path of the focused file**; otherwise the pane's **working directory** (read from the foreground process, so it's right even mid-session inside an agent or build — no need to interrupt what's running). **`prefix Y`** is the same but copies the file path **relative to nvim's cwd**. Neovim publishes the paths into pane-scoped `@yank_path`/`@yank_path_rel` options (the `TmuxYankPath` block in nvim's `autocmds.lua`) and withdraws them when the focused buffer isn't a copyable file — dashboards, pickers, terminals, `.git/` edit files, Claude's Ctrl+G prompt files all fall back to the cwd. The path belongs to the machine running tmux; `toclip` sends it to the laptop clipboard when the keypress comes over SSH (`mini`), and keeps it in a tmux buffer.
- **`prefix g`** — open this pane's repo on **GitHub**: the PR thread when the branch has one, otherwise the branch's file tree (a detached HEAD opens its commit). Resolution is the `gopen` CLI's (`~/dev/gopen`; its README owns the rules), read from the same live cwd `prefix y`'s fallback uses — so a pane sitting in a worktree opens *that* worktree's branch, and it works without interrupting whatever is running in the pane. On a branch GitHub has never seen it asks first, then pushes `-u` and opens the PR-create page.
- **`prefix b`** — **dev-server preview**: prompts for a URL (pre-filled `localhost:3000`; a bare port works) and opens it in a [terminal-browser](https://github.com/zenbu-labs/terminal-browser) pane — real Chromium rendered pixel-accurately in the terminal via the kitty graphics protocol. First press opens a split to the right; pressing again while that browser is open adds the URL as a *tab* in it rather than another split. Close it like any pane, or `terminal-browser shutdown` to kill the shared browser process.
- **`prefix t`** — **theme picker**: pick a terminal theme and it switches everywhere at once — shell colors, prompt, this status bar, and Neovim (Ghostty needs a manual `⌘⇧,` reload on macOS). See `docs/theming.md`.
- **`Ctrl+L`** — clear the screen like normal; if there's a pane to the right with nothing to clear, it jumps there instead. **`prefix C-k`** clears the screen *and* wipes scrollback.
- **`prefix r`** — reload the tmux config after editing it.

## Surviving reboots (resurrect + continuum)

Sessions, windows, panes, and layout auto-save every ~15 min and auto-restore when the tmux server starts — so a reboot doesn't lose your workspace. Manual control: **`prefix C-s`** to save now, **`prefix C-r`** to restore.

When the server dies outright, `docs/recovery.md` § A dead tmux server restores it and resumes each pane's Claude session.

Workspace save/restore is independent of scrollback and `cout` recordings.
Clearing pane output leaves saved workspace layouts intact.

Each save first puts any floated pane (`prefix z`) back in its window; a save that can't is skipped with a message, keeping the last good snapshot. Why: `scripts/float-pane.md` § Why resurrect saves go through a wrapper.

---

## Cheat sheet (by operation)

**Switch / navigate**

| | Key |
|--|--|
| project (session) | `prefix T` picker · `prefix BTab` last · `prefix C-f` by name |
| window | `prefix C-h`/`C-l` prev/next · `prefix Tab` last · `prefix 1`–`9` by number |
| pane | `prefix h/j/k/l` · `Ctrl+h/j/k/l` (no prefix, vim-aware) |

**Create**

| | Key |
|--|--|
| session | `prefix C-c` |
| window | `prefix c` (end) · `prefix N` (after current) |
| split | `prefix \|` side-by-side · `prefix -` stacked |
| worktree | `prefix W` → type name → `ctrl-n` |

**Sessions** — `prefix S` board of every Claude pane: when each step (review, verify, docs, …) last ran and the commits since, rounds with no collect, PRs, notes (`Enter` switch · `Tab` history · `ctrl-n` note · `Esc` close)

**Rename** — window `prefix m` · pane `prefix M` popup (`Enter` apply · empty = clear · `Esc` cancel) · session `prefix $`

**Close / remove** — window `prefix x` (confirms) · pane `prefix X` or `C-d` (refused in a window's only pane: `exit`) · other sessions `prefix Q` · worktree `prefix W` → `ctrl-x`

**Reorder** — windows `Shift-Left`/`Shift-Right` · panes: float `prefix z` · scratch shell `prefix Z` (stock zoom `prefix C-z`), everything else in **`prefix p`** pane mode (table above)

**Copy mode** — enter `prefix [` · `v` select · `C-v` rectangle · `y` copy · `/` search · `gg`/`G` top/bottom · `Esc` clear selection (stays in copy mode) · `q` or double-`Esc` exit

**Copy command + output** — `prefix o` or `cout` for latest · `cout N` for Nth most recent → clipboard of the machine you sit at

**Paste buffers** — browse `prefix =` · `Enter` paste · `/` search name/content · `d` delete · `e` edit · `v` preview · `q` exit · newest only `prefix ]`

**Jump (flash-style)** — `prefix s` (or `C-s` in copy mode) → type to search · label to jump · `Enter` nearest · `Esc` cancel

**Misc** — detach `prefix d` · reload `prefix r` · theme picker `prefix t` · clear `Ctrl+L` / `prefix C-k` · URL picker `prefix u` · browser preview `prefix b` · copy path `prefix y`/`Y` · open repo on GitHub `prefix g` · save/restore `prefix C-s`/`prefix C-r`

**From outside tmux**

```bash
tmux ls                        # list sessions
tmux attach -t <name>          # attach to a session
tmux new -s <name>             # new named session
tmux kill-session -t <name>    # kill one session
```
