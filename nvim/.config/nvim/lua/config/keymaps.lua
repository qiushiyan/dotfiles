-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- local utils = require("utils")
vim.keymap.set("i", "jj", "<Esc>", { desc = "Exit insert mode" })
-- exit terminal mode
vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
-- Copy (Ctrl+C)
vim.keymap.set("n", "<C-c>", '"+yy', { desc = "Copy line to system clipboard", silent = true, noremap = true })
vim.keymap.set("v", "<C-c>", '"+y', { desc = "Copy selection to system clipboard" })
vim.keymap.set("i", "<C-c>", '<ESC>"+yi', { desc = "Copy line to system clipboard" })
-- Cut (Ctrl+X)
vim.keymap.set("n", "<C-x>", '"+dd', { desc = "Cut line to system clipboard" })
vim.keymap.set("v", "<C-x>", '"+x', { desc = "Cut selection to system clipboard" })
vim.keymap.set("i", "<C-x>", '<ESC>"+dda', { desc = "Cut line to system clipboard" })
-- Paste (Ctrl+V): image on the clipboard goes through img-clip, text pastes as before
local function image_aware_paste(image_keys, fallback)
  return function()
    local ok, clipboard = pcall(require, "img-clip.clipboard")
    if ok and clipboard.content_is_image() then
      return image_keys
    end
    return fallback
  end
end
-- Cmd+V does the same: the Rex app hands it to nvim as a key (<D-v>) rather
-- than a paste, which typed the literal text "<D-v>". Neovide maps it itself.
local paste_keys = vim.g.neovide and { "<C-v>" } or { "<C-v>", "<D-v>" }
for _, key in ipairs(paste_keys) do
  vim.keymap.set("n", key, image_aware_paste("<Cmd>PasteImage<CR>", '"+p'), { expr = true, desc = "Paste from system clipboard (image-aware)" })
  vim.keymap.set("v", key, image_aware_paste("<Esc><Cmd>PasteImage<CR>", '"+p'), { expr = true, desc = "Paste from system clipboard (image-aware)" })
  vim.keymap.set("i", key, image_aware_paste("<Cmd>PasteImage<CR>", '<ESC>"+pa'), { expr = true, desc = "Paste from system clipboard (image-aware)" })
end
if not vim.g.neovide then
  vim.keymap.set("c", "<D-v>", "<C-r>+", { desc = "Paste from system clipboard" })
  vim.keymap.set("t", "<D-v>", '<C-\\><C-n>"+pi', { desc = "Paste from system clipboard" })
end
-- Undo (Ctrl+Z)
vim.keymap.set("i", "<C-z>", "<ESC>ui", { desc = "Undo last change" })
vim.keymap.set("n", "<C-z>", "u", { desc = "Undo last change" })
vim.keymap.set("v", "<C-z>", "<ESC>u", { desc = "Undo last change" })

-- Save
vim.keymap.set("n", "<C-S-s>", "<cmd>wall<CR>", { desc = "Save all buffers" })

-- Delete buffer without closing the window (was bufdelete.nvim; snacks has the same)
vim.keymap.set("n", "Q", function()
  Snacks.bufdelete()
end, { desc = "Delete buffer" })

-- Move lines up and down
-- NOTE: for the option key to work in iterm2, see https://www.redait.com/r/zellij/comments/13twru4/if_you_have_problems_with_alt_option_key_on_macos/
vim.keymap.set("n", "<A-Up>", ":m .-2<CR>==", { desc = "Move line up" })
vim.keymap.set("n", "<A-Down>", ":m .+1<CR>==", { desc = "Move line down" })
vim.keymap.set("v", "<A-Up>", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })
vim.keymap.set("v", "<A-Down>", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
vim.keymap.set("i", "<A-Up>", "<Esc>:m .-2<CR>==gi", { desc = "Move line up" })
vim.keymap.set("i", "<A-Down>", "<Esc>:m .+1<CR>==gi", { desc = "Move line down" })

-- Code Actions
-- NOTE: ctrl + shift keymaps does not work in kitty, see https://github.com/kovidgoyal/kitty/issues/1629
vim.keymap.set({ "n", "v" }, "<C-S-f>", vim.lsp.buf.code_action, { desc = "Code actions" })
vim.keymap.set("n", "<C-S-d>", vim.diagnostic.open_float, { desc = "Show line diagnostics" })

-- yank the current line's diagnostic message(s) to the system clipboard,
-- prefixed with file:line, the text the diagnostic covers, and its source, e.g.
--   src/app.ts:42 `user.name` (typescript 2339)
--   Property 'name' does not exist on type 'User'.
vim.keymap.set("n", "<leader>cy", function()
  local diagnostics = vim.diagnostic.get(0, { lnum = vim.api.nvim_win_get_cursor(0)[1] - 1 })
  if #diagnostics == 0 then
    vim.notify("No diagnostics on this line", vim.log.levels.WARN)
    return
  end
  local file = vim.fn.expand("%:~:.")
  local chunks = {}
  for _, d in ipairs(diagnostics) do
    local header = file .. ":" .. (d.lnum + 1)
    if d.end_lnum == d.lnum and d.end_col and d.end_col > d.col then
      local line = vim.api.nvim_buf_get_lines(0, d.lnum, d.lnum + 1, false)[1] or ""
      local symbol = vim.trim(line:sub(d.col + 1, d.end_col))
      if symbol ~= "" and #symbol <= 60 then
        header = header .. " `" .. symbol .. "`"
      end
    end
    local origin = d.source or ""
    if d.code then
      origin = origin .. (origin ~= "" and " " or "") .. d.code
    end
    if origin ~= "" then
      header = header .. " (" .. origin .. ")"
    end
    table.insert(chunks, header .. "\n" .. d.message)
  end
  vim.fn.setreg("+", table.concat(chunks, "\n\n"))
  vim.notify("Yanked " .. #chunks .. " diagnostic" .. (#chunks > 1 and "s" or ""))
end, { desc = "Yank line diagnostics" })

-- By default, CTRL-U and CTRL-D scroll by half a screen (50% of the window height)
-- Scroll by 35% of the window height and keep the cursor centered
local scroll_percentage = 0.4
-- Scroll by a percentage of the window height and keep the cursor centered
vim.keymap.set("n", "<C-d>", function()
  local lines = math.floor(vim.api.nvim_win_get_height(0) * scroll_percentage)
  vim.cmd("normal! " .. lines .. "jzz")
end, { noremap = true, silent = true })
vim.keymap.set("n", "<C-u>", function()
  local lines = math.floor(vim.api.nvim_win_get_height(0) * scroll_percentage)
  vim.cmd("normal! " .. lines .. "kzz")
end, { noremap = true, silent = true })

-- run current buffer, supported
-- bash, go
vim.keymap.set("n", "<leader>cg", function()
  local file = vim.fn.expand("%") -- Get the current file name
  local first_line = vim.fn.getline(1) -- Get the first line of the file
  local file_dir = vim.fn.expand("%:p:h") -- Get the directory of the current file
  if string.match(file, "%.go$") then -- Check if the file is a .go file
    local command_to_run = "go run ."
    local cmd = "silent !tmux split-window -h -l 60 'cd "
      .. file_dir
      .. ' && echo "'
      .. command_to_run
      .. '\\n" && bash -c "'
      .. command_to_run
      .. "; echo; echo Press enter to exit...; read _\"'"
    vim.cmd(cmd)
  elseif string.match(file, "%.py$") then -- Check if the file is a .py file
    local command_to_run = "python3 " .. file -- Use absolute path
    local cmd = "silent !tmux split-window -h -l 60 'cd "
      .. file_dir
      .. ' && echo "'
      .. command_to_run
      .. '\\n" && bash -c "'
      .. command_to_run
      .. "; echo; echo Press enter to exit...; read _\"'"
    vim.cmd(cmd)
  elseif string.match(first_line, "^#!/") then -- If first line contains shebang
    local escaped_file = vim.fn.shellescape(file) -- Properly escape the file name for shell commands
    vim.cmd("!chmod +x " .. escaped_file) -- Make the file executable
    vim.cmd("vsplit") -- Split the window vertically
    vim.cmd("terminal " .. escaped_file) -- Open terminal and execute the file
    vim.cmd("startinsert") -- Enter insert mode, recommended by echasnovski on Reddit
  else
    vim.cmd("echo 'Not a recognized buffer (Go, Bash, Python)'")
  end
end, { desc = "Execute current buffer in a right tmux pane" })

-- Function to open current file in Finder or ForkLift
local function open_in_file_manager()
  local file_path = vim.fn.expand("%:p")
  if file_path ~= "" then
    -- -- Open in Finder or in ForkLift
    local command = "open -R " .. vim.fn.shellescape(file_path)
    -- local command = "open -a ForkLift " .. vim.fn.shellescape(file_path)
    vim.fn.system(command)
    print("Opened file in ForkLift: " .. file_path)
  else
    print("No file is currently open")
  end
end

-- open current file using finder
vim.keymap.set({ "n", "v", "i" }, "<M-f>", open_in_file_manager, { desc = "Open with file explorer" })
vim.keymap.set("n", "<leader>fO", open_in_file_manager, { desc = "Open with file explorer" })

-- folding

-- <leader>uw: a reading view. Wrap on and the gutter gone, so wrapped prose gets
-- every column of the window; pressed again, the window gets back what it had.
-- It tracks the view rather than 'wrap', since markdown already opens wrapped.
local reading = {
  wrap = true,
  number = false,
  relativenumber = false,
  signcolumn = "no",
  foldcolumn = "0",
  statuscolumn = "",
}
Snacks.toggle
  .new({
    name = "Reading view",
    get = function()
      return vim.w.reading_saved ~= nil
    end,
    set = function(on)
      if on then
        local saved = {}
        for name, value in pairs(reading) do
          saved[name] = vim.wo[name]
          vim.wo[name] = value
        end
        vim.w.reading_saved = saved
      else
        for name, value in pairs(vim.w.reading_saved or {}) do
          vim.wo[name] = value
        end
        vim.w.reading_saved = nil
      end
    end,
  })
  :map("<leader>uw")
-- comfy-line-numbers sets every window's 'statuscolumn' again on these events,
-- which would bring the gutter back into a reading view; clear it after it runs.
vim.api.nvim_create_autocmd({ "WinNew", "BufWinEnter", "BufEnter", "TermOpen", "InsertEnter", "InsertLeave", "FileType" }, {
  group = vim.api.nvim_create_augroup("ReadingView", { clear = true }),
  callback = vim.schedule_wrap(function()
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if vim.w[win].reading_saved and vim.wo[win].statuscolumn ~= "" then
        vim.wo[win].statuscolumn = ""
      end
    end
  end),
})
