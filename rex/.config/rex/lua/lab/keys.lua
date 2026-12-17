-- lab.keys: every key binding, in one place. `rex keymap` is the authority
-- on what each key does; docs/rex.md § Keys has the shape. A binding names
-- an action of lab.* (checked against its args schema when Rex resolves the
-- keymap), the app's own (pane.*, client.*, session.*), or a block method.

local function bind_all(mode, list)
  local prefix = mode and (mode .. "/") or ""
  for _, b in ipairs(list) do rex.bind(prefix .. b[1], b[2], b[3]) end
end

local HJKL = { left = "h", down = "j", up = "k", right = "l" }
local DIRECTIONS = { "left", "down", "up", "right" }

-- Without the prefix ----------------------------------------------------------------

local root = {
  -- ctrl+shift+down / up: the next or previous tab in the sidebar, crossing
  -- sessions and hosts (the laptop's and the mini's) and wrapping at the
  -- ends. The app's own actions, since only the app knows the sidebar: a
  -- server action sees one host's sessions, and the app cannot select
  -- another host's session for it.
  { "ctrl+shift+down", "client.tab.next" }, { "ctrl+shift+up", "client.tab.previous" },
  -- shift+up / shift+down slide the tab, as tmux's swap-window binding did
  -- with shift+left/right: up and down, since the tabs are a vertical list.
  { "shift+up", "client.tab.move.backward" }, { "shift+down", "client.tab.move.forward" },
  { "cmd+shift+s", "steps_sidecar" },
  -- cmd+j: in a Claude Code pane, the list of your own prompts (lab.agents).
  { "cmd+j", "prompt_jump" },
  -- alt+cmd+.: the focused agent's floating status chip, beside the app's own
  -- cmd+. (Toggle Activity); shift+cmd+. is its Dismiss Notice.
  { "alt+cmd+.", "chip_toggle" },
  -- ctrl+`: Rex's quick terminal, a shell over any app; the same key hides it.
  -- prefix Z floats a new pane over the tab instead (pane.new_floating).
  { "ctrl+`", "client.quick_terminal.toggle" },
  -- ctrl+v: the app's own paste, as cmd+v, which also uploads copied files
  -- and screenshots to a pane on another host and types their paths; to
  -- Neovim, where it is in front, its own image-aware paste (lab.tools).
  { "ctrl+v", "paste" },
  -- cmd+up / cmd+down: send ctrl+home / ctrl+end to the focused pane (for
  -- jumping to top/bottom in fullscreen Claude Code on a laptop keyboard
  -- without Home/End keys). Overrides Rex's default prompt-jump bindings.
  { "cmd+up", "pane.send_key", { key = "ctrl+home" } },
  { "cmd+down", "pane.send_key", { key = "ctrl+end" } },
}
-- ctrl+h/j/k/l: pane focus that passes the key to nvim and fzf (lab.panes nav).
for _, dir in ipairs(DIRECTIONS) do root[#root + 1] = { "ctrl+" .. HJKL[dir], "nav", { direction = dir } } end
bind_all(nil, root)

-- Hyper (Caps Lock, which karabiner.json turns into cmd+ctrl+alt+shift) never
-- reaches a terminal. Raycast takes the Hyper chords it has hotkeys for before
-- Rex sees them; any other one would arrive as its ctrl key, so Caps+Z
-- suspended the program and Caps+D would end the shell and close its pane. A
-- function that returns true is a handled key that does nothing.
local HYPER_KEYS = "abcdefghijklmnopqrstuvwxyz0123456789-=[]\\;',./`"
local function swallow() return true end
for i = 1, #HYPER_KEYS do rex.bind("cmd+ctrl+alt+shift+" .. HYPER_KEYS:sub(i, i), swallow) end

-- Pane mode (prefix p) ------------------------------------------------------------------

rex.mode("panes", { exclusive = true })
local panes = {
  -- Two ways out, not three: each binding is a row of the mode's key panel,
  -- which Rex cuts off when it runs long.
  { "escape", "client.mode.exit" }, { "q", "client.mode.exit" },
  { "g", "pane_hold" }, { "p", "pane_put" }, { "shift+g", "pane_release" }, { "w", "pane.move_to_tab" },
  { "b", "pane.move_to_new_tab" }, { "e", "pane.balance" }, { "z", "pane.zoom" },
  { "space", "layout_toggle" },
}
for _, dir in ipairs(DIRECTIONS) do
  panes[#panes + 1] = { HJKL[dir], "pane.move", { direction = dir } }
  panes[#panes + 1] = { "shift+" .. HJKL[dir], "pane.resize", { direction = dir } }
  panes[#panes + 1] = { dir, "pane.focus", { direction = dir } }
end
bind_all("panes", panes)

-- Closing a tab asks first (prefix x) ---------------------------------------------------

-- A mode, so the app's panel of its keys is the prompt: y closes the tab, n or
-- escape keeps it. Exclusive, so any other key does nothing and the prompt
-- stays until answered; entered once, so either answer leaves it.
rex.mode("close-tab", { exclusive = true })
bind_all("close-tab", {
  { "y", "client.tab.close" },
  { "n", "client.mode.exit" }, { "escape", "client.mode.exit" },
})

-- The prefix --------------------------------------------------------------------------

-- The tmux prefix, as a Rex mode: ctrl+a enters it for one key, as tmux's
-- prefix does, and Escape leaves it. Exclusive, so a key it does not bind
-- does nothing rather than reach the shell. ctrl+a twice sends a literal
-- ctrl+a.
rex.mode("prefix", { exclusive = true })
rex.bind("ctrl+a", "client.mode.enter", { name = "prefix", once = true })
local prefix = {
  { "escape", "client.mode.exit" },
  { "ctrl+a", "pane.send_key", { key = "ctrl+a" } },
  -- panes
  { "shift+\\", "split_here", { direction = "right" } }, { "\\", "split_here", { direction = "right" } },
  { "-", "split_here", { direction = "down" } },
  { "h", "pane.focus.left" }, { "j", "pane.focus.down" }, { "k", "pane.focus.up" }, { "l", "pane.focus.right" },
  { "z", "pane.zoom" }, { "shift+x", "pane.close" }, { "space", "layout_toggle" },
  { "b", "pane.move_to_new_tab" }, { "p", "client.mode.enter", { name = "panes" } },
  { "shift+z", "pane.new_floating" }, { "shift+m", "label_pane" }, { "ctrl+k", "clear_all" },
  -- tabs (tmux windows) and sessions; ctrl+shift+up/down also step through
  -- every tab in the sidebar, across sessions and hosts
  { "c", "client.tab.new" }, { "n", "client.tab.new" }, { "shift+n", "window_new_here" },
  { "ctrl+h", "window_cycle", { step = -1 } }, { "ctrl+l", "window_cycle", { step = 1 } },
  { "ctrl+p", "window_cycle", { step = -1 } }, { "ctrl+n", "window_cycle", { step = 1 } },
  -- Tab and S-Tab: back and forward through where you were, pane by pane,
  -- across tabs and sessions (the app's Navigate Back and Forward).
  { "tab", "client.navigate.back" }, { "shift+tab", "client.navigate.forward" },
  { "x", "client.mode.enter", { name = "close-tab", once = true } }, { "m", "client.tab.rename" }, { "shift+4", "session.rename" },
  { "shift+t", "session.switch" }, { "shift+9", "session.previous" }, { "shift+0", "session.next" },
  -- tools
  { "y", "copy_path" }, { "shift+y", "copy_path", { rel = true } },
  { "d", "drive_page" }, { "shift+d", "drive_page", { other = true } },
  { "g", "gopen" }, { "u", "urls" }, { "e", "export_pane" }, { "shift+s", "steps_sidecar" },
  { "i", "chip_toggle" }, { "a", "snippet_browser" }, { ";", "snippet_browser" },
  { "t", "client.theme.change" }, { "r", "client.config.reload" }, { "/", "client.find.open" },
}
for _, dir in ipairs(DIRECTIONS) do
  prefix[#prefix + 1] = { "shift+" .. HJKL[dir], "pane.resize", { direction = dir } }
end
for i = 1, 9 do prefix[#prefix + 1] = { tostring(i), "window_goto", { index = i } } end
bind_all("prefix", prefix)
