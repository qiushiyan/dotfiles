-- Reader view: a markdown buffer shown with its hard line breaks taken out, so
-- soft wrap fits each paragraph to the window instead of leaving the end of
-- every source line on a row of its own. It is a read-only copy in the same
-- window: prettier rewrites the text with --prose-wrap never, and q goes back
-- to the file at the place you were reading. The file is never touched.
local M = {}

-- Set with :setlocal while the copy is in the window, so they belong to the
-- copy alone; the file gets its own options back when it returns to the window.
local view_options = {
  wrap = true,
  linebreak = true,
  breakindent = true,
  breakindentopt = "list:-1",
  number = false,
  relativenumber = false,
  signcolumn = "no",
  foldcolumn = "0",
  statuscolumn = "",
  spell = false,
  list = false,
}

local function prettier()
  local bin = vim.fn.exepath("prettier")
  if bin == "" then
    bin = vim.fn.stdpath("data") .. "/mason/bin/prettier"
  end
  return vim.fn.executable(bin) == 1 and bin or nil
end

-- Positions move between the file and the copy by counting words. Prettier
-- only joins lines, so the words are the same on both sides; tokens with no
-- letter or digit (table pipes, quote markers, rules) are left out of the
-- count because prettier adds and drops those.
local function words_before(lines, row, col)
  local count = 0
  for i = 1, row do
    for start, token in lines[i]:gmatch("()(%S+)") do
      if i == row and start + #token - 1 > col then -- the cursor's word and on
        return count
      end
      if token:find("%w") then
        count = count + 1
      end
    end
  end
  return count
end

local function position_of_word(lines, n)
  local count = 0
  for i, line in ipairs(lines) do
    for start, token in line:gmatch("()(%S+)") do
      if token:find("%w") then
        if count == n then
          return { i, start - 1 }
        end
        count = count + 1
      end
    end
  end
  return { #lines, 0 }
end

local function map_cursor(from_lines, to_lines, cursor)
  return position_of_word(to_lines, words_before(from_lines, cursor[1], cursor[2]))
end

local function close(reader)
  local state = vim.b[reader].reader_view
  local win = vim.api.nvim_get_current_win()
  if not state or not vim.api.nvim_buf_is_valid(state.source) then
    vim.cmd("bwipeout")
    return
  end
  local cursor = map_cursor(vim.api.nvim_buf_get_lines(reader, 0, -1, false), state.lines, vim.api.nvim_win_get_cursor(win))
  vim.api.nvim_win_set_buf(win, state.source)
  pcall(vim.api.nvim_win_set_cursor, win, cursor)
  vim.cmd("normal! zz")
end

local function open()
  local source = vim.api.nvim_get_current_buf()
  local win = vim.api.nvim_get_current_win()
  if not vim.bo[source].filetype:match("^markdown") then
    vim.notify("Reader view is for markdown buffers", vim.log.levels.WARN)
    return
  end
  local bin = prettier()
  if not bin then
    vim.notify("Reader view needs prettier (:MasonInstall prettier)", vim.log.levels.ERROR)
    return
  end

  local lines = vim.api.nvim_buf_get_lines(source, 0, -1, false)
  local result = vim
    .system({ bin, "--parser", "markdown", "--prose-wrap", "never", "--no-config", "--no-editorconfig" }, {
      stdin = table.concat(lines, "\n") .. "\n",
      text = true,
    })
    :wait(10000)
  if result.code ~= 0 then
    vim.notify("Reader view: prettier failed\n" .. (result.stderr or ""), vim.log.levels.ERROR)
    return
  end
  local text = vim.split(result.stdout:gsub("\n$", ""), "\n", { plain = true })

  local reader = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(reader, 0, -1, false, text)
  vim.bo[reader].bufhidden = "wipe"
  vim.bo[reader].modifiable = false
  vim.b[reader].reader_view = { source = source, lines = lines }
  pcall(vim.api.nvim_buf_set_name, reader, "reader://" .. vim.api.nvim_buf_get_name(source))

  local cursor = map_cursor(lines, text, vim.api.nvim_win_get_cursor(win))
  vim.api.nvim_win_set_buf(win, reader)
  vim.bo[reader].filetype = "markdown"
  for name, value in pairs(view_options) do
    vim.wo[win][0][name] = value
  end
  pcall(vim.api.nvim_win_set_cursor, win, cursor)
  vim.cmd("normal! zz")

  vim.keymap.set("n", "q", function()
    close(reader)
  end, { buffer = reader, desc = "Close reader view" })
end

function M.toggle()
  local buf = vim.api.nvim_get_current_buf()
  if vim.b[buf].reader_view then
    close(buf)
  else
    open()
  end
end

return M
