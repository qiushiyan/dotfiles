-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
--
-- Default splitting will cause your main splits to jump when opening an edgebar.
-- To prevent this, set `splitkeep` to either `screen` or `topline`.
vim.opt.splitkeep = "screen"
vim.opt.showtabline = 0
vim.opt.laststatus = 3
vim.opt.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp", "folds" }
vim.opt.swapfile = false
-- always show markdown symbols (backticks, stars, etc)
vim.opt.conceallevel = 0

-- Over SSH to a macOS host (the office mini), and in any Rex pane, y must
-- reach the screen you are at and p must read what the host's own tools
-- copied, such as `brief start`'s pointer. Copy therefore writes both OSC 52
-- (the terminal's clipboard; Rex hands it to the app showing the session) and
-- the host's pbcopy; paste reads pbpaste, so no OSC 52 read prompt and yy/p
-- still round-trips. LazyVim leaves 'clipboard' empty whenever SSH_CONNECTION
-- is set, which made p paste a stale register instead; unnamedplus matches the
-- laptop. A Rex pane's SSH variables are those of the shell that started its
-- server, so they cannot decide this there.
if vim.env.SSH_CONNECTION or vim.env.REX_BLOCK then
  if vim.fn.executable("pbcopy") == 1 then
    local osc52 = require("vim.ui.clipboard.osc52")
    local function copy(reg)
      local send = osc52.copy(reg)
      return function(lines)
        send(lines)
        vim.system({ "pbcopy" }, { stdin = table.concat(lines, "\n") }):wait()
      end
    end
    vim.g.clipboard = {
      name = "osc52+pbcopy",
      copy = { ["+"] = copy("+"), ["*"] = copy("*") },
      paste = { ["+"] = { "pbpaste" }, ["*"] = { "pbpaste" } },
    }
    vim.opt.clipboard = "unnamedplus"
  else
    vim.g.clipboard = "osc52"
  end
end

-- LazyVim temporarily clears 'clipboard' until VeryLazy. Restore the chosen
-- value before queued startup keys: an immediate p in Claude's Ctrl+G editor
-- must not paste a stale Vim register.
local clipboard = vim.opt.clipboard:get()
vim.api.nvim_create_autocmd("VimEnter", {
  group = vim.api.nvim_create_augroup("ClipboardBeforeInput", { clear = true }),
  once = true,
  callback = function()
    vim.opt.clipboard = clipboard
  end,
})

-- Inside Rex, ctrl+v reaches Neovim only while this file exists: Rex's paste
-- action (rex/.config/rex/lua/lab/tools.lua) sends the key here, to the
-- image-aware paste in config/keymaps.lua, and gives every other program the
-- app's own paste. Nothing else can tell Rex that Neovim is in front, since in
-- Claude Code's Ctrl+G editor the pane's front process is Claude's. Written
-- here, not with the autocmds (VeryLazy), so a ctrl+v pressed as the editor
-- opens finds it; removed synchronously, as the yank-path file is.
if vim.env.REX_BLOCK then
  local mark = vim.fn.stdpath("state"):gsub("/nvim$", "") .. "/rex-lab/nvim/" .. vim.env.REX_BLOCK:gsub(":", "_")
  local function set_mark()
    vim.fn.mkdir(vim.fs.dirname(mark), "p")
    vim.fn.writefile({ tostring(vim.fn.getpid()) }, mark)
  end
  set_mark()
  local group = vim.api.nvim_create_augroup("RexNvimMark", { clear = true })
  vim.api.nvim_create_autocmd("VimResume", { group = group, callback = set_mark })
  vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
    group = group,
    callback = function()
      os.remove(mark)
    end,
  })
end

-- TypeScript LSP: tsgo (typescript-go native port; global install via pnpm,
-- @typescript/native-preview). LazyVim's typescript extra wires it up and
-- disables vtsls/tsserver.
vim.g.lazyvim_ts_lsp = "tsgo"

-- No plugin needs the Python provider and no machine has pynvim; disabling it
-- skips the startup probe and the checkhealth warning.
vim.g.loaded_python3_provider = 0

-- handle github pattern when opening links
local open = vim.ui.open
vim.ui.open = function(uri) ---@diagnostic disable-line: duplicate-set-field
  if not string.match(uri, "[a-z]*://[^ >,;]*") and string.match(uri, "[%w%p\\-]*/[%w%p\\-]*") then
    uri = string.format("https://github.com/%s", uri)
  end
  open(uri)
end

-- wrapping
vim.opt.textwidth = 100
-- When wrap is on, wrapped rows keep the line's indent, two columns further in
-- as a formatter would continue a long statement; markdown lines a list
-- item's rows up under its text instead (after/ftplugin/markdown.lua).
vim.opt.breakindent = true
vim.opt.breakindentopt = "shift:2"

-- Markdown: no auto-wrap, but continue bullets on Enter
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function()
    vim.opt_local.textwidth = 0 -- disable auto-wrap
    vim.opt_local.formatoptions:remove("t") -- don't auto-wrap text
    vim.opt_local.formatoptions:append("ro") -- continue bullets on Enter/o/O
    vim.opt_local.comments = "b:- [ ],b:- [x],b:-,b:*,b:>"
  end,
})
-- vim.opt.colorcolumn = "85"
-- vim.cmd([[highlight ColorColumn ctermbg=lightgrey guibg=lightgrey]])

-- cursor line
-- vim.api.nvim_set_hl(0, "CursorLineNr", { fg = "yellow", bg = "#292e42" })

-- neovide specific
if vim.g.neovide then
  vim.keymap.set("n", "<D-s>", ":w<CR>") -- Save
  vim.keymap.set("v", "<D-c>", '"+y') -- Copy
  vim.keymap.set("n", "<D-v>", '"+P') -- Paste normal mode
  vim.keymap.set("v", "<D-v>", '"+P') -- Paste visual mode
  vim.keymap.set("c", "<D-v>", "<C-R>+") -- Paste command mode
  vim.keymap.set("i", "<D-v>", '<ESC>l"+Pli') -- Paste insert mode

  -- This allows me to use cmd+v to paste stuff into neovide
  vim.keymap.set("", "<D-v>", "+p<CR>", { noremap = true, silent = true })
  vim.keymap.set("!", "<D-v>", "<C-R>+", { noremap = true, silent = true })
  vim.keymap.set("t", "<D-v>", "<C-R>+", { noremap = true, silent = true })
  vim.keymap.set("v", "<D-v>", "<C-R>+", { noremap = true, silent = true })

  -- Specify the font used by Neovide
  vim.o.guifont = "JetBrainsMono Nerd Font:h18"
  -- This is limited by the refresh rate of your physical hardware, but can be
  -- lowered to increase battery life
  -- This setting is only effective when not using vsync,
  -- for example by passing --no-vsync on the commandline.
  --
  -- NOTE: vsync is configured in the neovide/config.toml file, I disabled it and set
  -- this to 120 even though my monitor is 75Hz, had a similar case in wezterm,
  -- see: https://github.com/wez/wezterm/issues/6334
  vim.g.neovide_refresh_rate = 120
  -- This is how fast the cursor animation "moves", default 0.06
  vim.g.neovide_cursor_animation_length = 0.04
  -- Default 0.7
  vim.g.neovide_cursor_trail_size = 0.7

  -- produce particles behind the cursor, if want to disable them, set it to ""
  -- vim.g.neovide_cursor_vfx_mode = "railgun"
  -- vim.g.neovide_cursor_vfx_mode = "torpedo"
  -- vim.g.neovide_cursor_vfx_mode = "pixiedust"
  vim.g.neovide_cursor_vfx_mode = "sonicboom"
  -- vim.g.neovide_cursor_vfx_mode = "ripple"
  -- vim.g.neovide_cursor_vfx_mode = "wireframe"

  -- Really weird issue in which my winbar would be drawn multiple times as I
  -- scrolled down the file, this fixed it, found in:
  -- https://github.com/neovide/neovide/issues/1550
  vim.g.neovide_scroll_animation_length = 0

  -- This allows me to use the right "alt" key in macOS, because I have some
  -- neovim keymaps that use alt, like alt+t for the terminal
  -- https://youtu.be/33gQ9p-Zp0I
  vim.g.neovide_input_macos_option_key_is_meta = "only_right"
end

-- Apply the terminal theme mode before LazyVim loads its colorscheme.
vim.o.background = require("config.theme").background
