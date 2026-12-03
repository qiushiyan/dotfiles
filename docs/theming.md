# Terminal theming

How one theme choice reaches every terminal-side tool on every machine —
shell colors, prompt, Claude statusline, tmux, Neovim, the Rex app, Ghostty, Pi —
and how switching works.

> Scope: the "scene" you see inside a terminal. GUI apps (Zed, etc.) manage
> their own appearance and are deliberately **out of scope** — this system stops
> at the terminal boundary.

## TL;DR

- One canonical name lives in **`~/.config/terminal-theme`** (e.g.
  `gruber_darker`). That file is the single source of truth, and it is the
  same on every machine.
- Each tool maps that name to its **own hand-tuned palette**. Palettes are
  authored per tool, not generated from a central spec.
- **`theme-set <name>`** writes the name and brings this machine's tools to
  it; **`prefix t`** in tmux is the picker that calls it. Another machine
  follows once **`twin files sync home`** (or twin's hourly run) carries the
  file there.
- **`theme-set --status`** says whether tmux, the Rex app and Pi show the file's
  theme; **`theme-set --apply`** brings them to it.
- The default when no selection exists is `gruber_darker`.
- The valid names are the `THEMES` array in `theme-set` (`theme-set` with no
  argument prints them); adding one is `/add-theme`.

## Model 1 — a name in a file, a palette per tool

`~/.config/terminal-theme` holds a single token. `$TERMINAL_THEME` (exported by
zsh at startup, re-read from the file on every shell launch so it can't go
stale — see Model 3) is just a cached copy of it for shell-side consumers. Every tool
resolves that name and looks up **its own** palette — there is no shared color
table.

| Consumer | reads the name via | palette lives in |
|---|---|---|
| zsh `ls`/completion colors | `$TERMINAL_THEME` → a `_THEME_SPEC` row | `zsh/.config/zsh/theme.zsh` |
| oh-my-posh prompt | palette `template` on `$TERMINAL_THEME` | `ohmyposh/.config/ohmyposh/zen.omp.json` |
| Claude Code statusline | reads the file each render | `claude/.claude/commands/statusline-palette.sh` |
| tmux | reads the file when the config loads | `tmux/.config/tmux/tmux.conf` + `tmux/.config/tmux/themes/<theme>_tmux.conf` |
| Neovim | reads file/env at startup, then watches the file | `nvim/.config/nvim/lua/config/theme.lua`, `colors/`, `lua/plugins/theme.lua` |
| Rex app | `rex-theme`, given the theme's Ghostty name | the app's own themes, imported from `ghostty/.config/ghostty/themes/` |
| Ghostty | a generated include file | `ghostty/.config/ghostty/auto/theme.ghostty` (+ `themes/`, `config`) |
| Pi | `pi-theme`, given the theme's Ghostty name | generated `~/.pi/agent/themes/terminal.json` derived from `ghostty/.config/ghostty/themes/` via Pi's `generateSystemThemeColors()` |

Per-tool palettes preserve hand-tuned contrast; a shared colour generator would
remove that control. Theme additions follow `/add-theme`.

## Model 2 — one choice, carried by file

**The theme is one choice for the person, not each machine's.** A Rex app
shows terminals from every machine in one window and paints each one's
background and ANSI colours in its own theme; Neovim, the prompt, the
statusline and tmux inside that terminal take their exact colours from the
file on the machine that runs them. A laptop app showing a mini's Neovim
therefore looks right only when both machines hold the same name.

**`theme-set` knows one machine, and the file is its whole interface.**
`scripts/.local/bin/theme-set` writes the name and brings the tools that cannot
read the file themselves (the Ghostty include, tmux, the Rex app) to it. It
names no sync tool. twin carries the file (`[home] carry` in
`twin/.config/twin/twin.toml`) when the person runs `twin files sync home` or
on the hub's hourly run, and on each machine the launchd agent
`com.qiushi.theme-watch` (`launchd-<machine>/`) runs `theme-set --apply` when
the file changes, however it changed. That was the person's design: it beat
`theme-set` sending the switch to each machine over ssh, and `theme-set`
running twin's sync itself, which coupled it to twin's output, synced every
other carried file on each switch, and froze tmux's `prefix t` on a slow
link. The cost accepted: with the mini (twin's hub) down, a switch stays on
its machine until twin next runs.

What must hold for that to converge:

- **Applying compares each tool with what it shows now** — tmux's
  `@terminal_theme`, which `tmux.conf` sets to the name it loaded; the Rex
  app's painted theme; the include's text — and leaves a match alone. So
  `--apply` is safe to repeat and repairs a push that failed, and nothing
  records "applied" that could drift from the truth. A failed push makes
  the exit 1: `rex-theme` exits 1 whenever Rex.app is installed and could not
  be brought to the theme. Guarded by `test-theme-set.sh` (T2, T3).
- **Applies take turns.** A switch wakes its own watcher, and two quick
  switches overlap; each apply holds a `lockf` lock and reads the file only
  once it has it, so an apply of an older name never lands after a newer one
  (T7).
- **A machine applies only a name its checkout lists.** A newer theme carried
  from another machine waits; the agent also watches the checkout's
  `theme-set`, which every new theme changes, so the pull that brings the
  name applies it. Until then the shells there print an unknown-theme line.
  This is also what a theme tried before its commit is pushed costs: the
  hourly sync carries it anyway.
- **Switching on two machines between syncs is a twin conflict,** which waits
  for `twin files resolve` (`docs/twin.md` § Carried files).
- **The Rex app's own theme picker changes the app alone.** `theme-set
  --status` shows what it left behind; `theme-set --apply` undoes it.

The picker is a native tmux `display-menu` bound to `prefix t` (overrides
clock-mode) — defined in `tmux.conf`. It opens with the current theme selected;
the palette loader maps the canonical theme name to `display-menu -C`'s row.

### Runbook

```bash
theme-set <name>            # here: the file, tmux, the Rex app
twin files sync home        # the other machines; each applies it as it lands
theme-set --status          # on any machine: exit 1 names what differs
theme-set --apply           # bring this machine's tools to the file again
twin dotfiles apply --load-agents   # a new machine: load com.qiushi.theme-watch
```

The agent logs each apply to `~/Library/Logs/theme-watch.log`.

## Model 3 — reload is not uniform

Switching the name is instant; making each tool *re-read* it is not. This matrix
is the load-bearing mental model:

| Tool | how it reloads | live? |
|---|---|---|
| tmux | `theme-set` re-sources the config when `@terminal_theme` differs | ✅ |
| Neovim | each instance polls the file and re-applies `:colorscheme` | ✅ (instances older than the watcher need a restart) |
| Claude statusline | re-renders constantly, reads the file each draw | ✅ |
| Rex app | `rex-theme` switches the running app by the theme's id, importing the theme file first if the app lacks it; a closed app gets the theme in the setting it opens with | ✅ with Remote Control on (Rex Settings > Rex Server); a closed app that lacks the theme waits until it is opened and `--apply` runs |
| Ghostty | include is rewritten, but **macOS has no external config reload** (the `SIGUSR2` reload is Linux-only) | ⚠️ press **⌘⇧,** |
| Pi | `pi-theme` atomically replaces `~/.pi/agent/themes/terminal.json` and sets `"theme": "terminal"` in `~/.pi/agent/settings.json`; Pi's built-in theme watcher hot-reloads the active file | ✅ |
| zsh prompt / `ls` colors | `_theme_sync` precmd re-reads the file before each prompt and re-applies on change | ✅ (next prompt; a shell held by a foreground command catches up when it returns) |
| another machine | twin carries the file, its agent runs `--apply` | ✅ at the next sync |

Consequences worth internalizing:

- **The statusline reads the file, not the env, on purpose.** A running Claude
  session inherited a now-stale `$TERMINAL_THEME` from its launching shell;
  reading the file each render lets it track switches anyway.
- **Inside tmux the file must still win — and it does, two ways.** A tmux
  server snapshots `TERMINAL_THEME` the first time it launches and seeds it
  into every pane it spawns, so a shell that trusted the inherited value would
  pin every pane to the theme active at server start. `theme.zsh` reads
  `~/.config/terminal-theme` **unconditionally**, and `theme-set` runs
  `tmux set-environment -g TERMINAL_THEME` so the server's env tracks the
  switch too; new or renamed themes need no extra work. A
  `-z "$TERMINAL_THEME"` guard around that read is the bug, and
  `zsh/.config/zsh/tests/theme-sync.test.zsh` pins the file beating an
  inherited value.
- **Ghostty can't be driven on macOS.** `theme-set` makes the *content* correct
  immediately; the *reload* is a manual keystroke. This is accepted, not a bug.
- **A running shell catches up on its own, but only at a prompt.**
  `theme.zsh`'s `_theme_sync` precmd re-applies everything the theme owns when
  the file's name changed, and runs ahead of oh-my-posh's precmd, so the very
  next prompt uses the new palette, including in a shell that a foreground
  `claude` held during the switch (the ordering is explained in `theme.zsh`).
  The hook is interactive-only; `zsh/.config/zsh/tests/theme-sync.test.zsh`
  pins it.

## The Rex app

The app owns what reaches the screen, and its themes are each machine's own
app setting (`com.superlogical.rex`), which twin does not carry. Its name for
a theme is the Ghostty theme file's name, which `theme-set` takes from the
`theme =` line of the theme's Ghostty block; every theme has its file in
`ghostty/.config/ghostty/themes/`, so an import never needs Ghostty.app
(`test-theme-set.sh` T9). The app paints the theme in its dark or light slot,
whichever its appearance setting selects; which slot a running app files a
light theme in is unverified, and `--status` reads the painted one. How
`rex-theme` finds the app and switches it is its header
(`rex/.local/bin/rex-theme`); Rex's colour model is `docs/rex.md` § Lessons.

## Ghostty: the include seam

`config-file = ?auto/theme.ghostty` pulls in a **switcher-owned, gitignored**
include. `theme-set` fully regenerates it on every switch; manual edits there
are disposable. Extend `ghostty_block()` for theme-specific settings.

The include is last, so its explicit settings override base settings. Settings
it omits inherit from the base config. Explicit colour overrides also take
precedence over colours supplied by a theme: a fixed `background` in the base
config persists across theme switches unless explicitly overridden. The base
background is intentionally tuned to Terminal's Moon appearance; inspect it
when another theme appears to retain the same background.

Font selection belongs to the base config → `docs/ghostty-fonts.md`.
`bold-color` belongs to each theme: dark backgrounds need brighter emphasis,
light backgrounds need deeper ink. A literal colour reaches default-foreground
bold text; `bright` alone only affects text carrying ANSI colours.

**Literal `bold-color` can override an explicit text colour equal to the default
foreground.** On light themes that includes tmux's `@thm_crust`. Avoid `bold`
on crust/foreground text over coloured selections; use `@thm_mode_bg` for a
selection colour with enough contrast. The palette loader resets that slot on
switching, so a theme-specific selection cannot leak into another theme.

## Comparing terminal colours

**RGB values only identify a colour together with their colour space.**
Ghostty uses sRGB here. Terminal profiles can store Apple Generic RGB colours:
the inspected Moon background's `#222436` converts through macOS to roughly
`#2d3146` in sRGB. Equal hex strings therefore do not establish a visual match;
switching Ghostty between P3 and sRGB alone barely changes this dark background.
Convert the profile's tagged colours into a common space before comparing them.
[Apple colour spaces](https://developer.apple.com/documentation/appkit/nscolorspace/genericrgb),
[Ghostty colour space](https://ghostty.org/docs/config/reference#window-colorspace).

Tab and divider styling belongs to each theme's tmux palette file
(`@thm_window_*` slots, divider geometry reset on each switch), not to shared
accents; keep the selected tab distinct in brightness as well as hue.

## Codex CLI syntax colors

Codex's `tui.theme` independently selects a `.tmTheme` under `~/.codex/themes`.
The Moon port matches the terminal palette. `theme-set` does not change this
selection: use `/theme`
in a running Codex CLI to preview and select it, or edit
`twin/.config/twin/codex/shared.toml`, run `twin dotfiles apply` and restart
(`docs/twin.md` § Codex config; a `/theme` pick made in the CLI is local drift
until it is moved there). It colors code blocks and diffs; terminal colors
still supply the surrounding UI. See [Codex CLI customization](https://learn.chatgpt.com/docs/cli-customization).

## Claude Code's own colors

Claude Code's interface theme is apart from the statusline: `theme-set` does
not change it. Its custom themes ship in the `themes` mod
(`docs/claude-mods.md` § themes), and the `/theme` pick is saved as `theme`
in the shared `claude/.claude/settings.json`. So one pick applies to every
account and, once committed and pulled, to every machine, where the
terminal theme travels as a file twin carries. The terminal still paints the
background.

## Pi

`scripts/.local/bin/pi-theme` takes the same Ghostty theme file name as
`rex-theme`, parses `background`, `foreground` and the 16 ANSI palette slots
from `~/.config/ghostty/themes/<name>`, and runs Pi's own
`generateSystemThemeColors()` to write a WCAG-contrast-checked 56-token theme
to `~/.pi/agent/themes/terminal.json` while ensuring `~/.pi/agent/settings.json`
sets `"theme": "terminal"`. Because Pi watches `~/.pi/agent/themes/` for
changes to the active custom theme, replacing `terminal.json` by atomic rename
updates every running Pi session live — inside tmux, Rex, or Ghostty, across
both dark/light and dark/dark switches — with no per-theme Pi JSON files to
maintain when adding a new theme via `/add-theme`. Changing Pi's theme manually
via `/settings` leaves drift that `theme-set --status` reports and
`theme-set --apply` repairs. On a machine without Pi or `~/.pi/agent`,
`pi-theme` is a no-op.

## Neovim specifics

- Colorschemes come from two places: **plugin themes** (catppuccin, gruvbox) and
  **hand-rolled files** in `colors/`, ported from a Zed or VS Code theme's UI
  and syntax tokens; a port's header names its source and the deviations it
  keeps on purpose.
- The plugin themes are **un-gated** (all installed; the active one eager, the
  rest lazy) so the watcher can swap *any* direction — lazy.nvim's
  `ColorSchemePre` autoloads the matching plugin on `:colorscheme`.
- `lua/config/theme.lua` owns the name: it reads the file, maps the name to a
  colorscheme and background, and holds the file watcher (`M.watch`, started
  from `lua/config/autocmds.lua`; polls, not `fs_event` — the latter goes stale
  on macOS atomic renames).
- The lualine band takes its colours from the active colorscheme:
  `StatusLine` bg, `Normal` fg, and `Comment` fg for secondary text. A
  hand-rolled scheme sets its band on its `StatusLine` line; a plugin scheme
  whose `StatusLine` reads as no band gets an entry in `lua/plugins/ui.lua`'s
  `band_override`. Lualine re-reads the colours on `ColorScheme`, so the band
  follows a live switch.
