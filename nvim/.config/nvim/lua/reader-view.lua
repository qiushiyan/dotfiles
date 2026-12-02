-- Reader view: a markdown buffer shown with its hard line breaks taken out, so
-- soft wrap fits each paragraph to the window instead of leaving the end of
-- every source line on a row of its own. It is a read-only copy in the same
-- window; q (or Q, or the toggle key) goes back to the file at the place you
-- were reading. The file is never touched.
--
-- Only paragraphs are joined, found with the markdown treesitter parser;
-- every other line (tables, code, headings, front matter, HTML) is copied
-- verbatim. The join records where each piece of text came from, so cursor
-- positions map exactly between the copy and the file in both directions.
-- A formatter (prettier, oxfmt with prose wrap off) was the first engine and
-- lost on both counts: it rewrote tables, emphasis and code blocks, and left
-- the cursor to a word-count guess that drifted on tables and CJK.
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

-- reader buffer -> { source, tick, to_out, to_src }; source buffer -> reader
local states, readers = {}, {}

-- Paragraph text ranges as { first, last, col } (0-based rows, first-line
-- byte column), for paragraphs that span more than one line. The paragraph's
-- inline child is used because its range stops before a nested list.
local function paragraphs(lines)
  local parser = vim.treesitter.get_string_parser(table.concat(lines, "\n") .. "\n", "markdown")
  local found = {}
  local function walk(node)
    if node:type() == "paragraph" then
      for child in node:iter_children() do
        if child:type() == "inline" then
          local sr, sc, er, ec = child:range()
          local last = (ec == 0 and er > sr) and er - 1 or er
          if last > sr then
            found[sr] = { first = sr, last = last, col = sc }
          end
        end
      end
      return
    end
    for child in node:iter_children() do
      walk(child)
    end
  end
  walk(parser:parse()[1]:root())
  return found
end

local function wide(char)
  return char ~= "" and vim.fn.strdisplaywidth(char) == 2
end

-- Joins each paragraph's lines. Returns the joined lines and two maps:
-- to_out[source row] = { row, ostart, sstart } and to_src[out row] = a list
-- of { srow, ostart, oend, sstart } segments (rows 1-based, columns 0-based
-- bytes).
local function join(lines)
  local paras = paragraphs(lines)
  local out, to_out, to_src = {}, {}, {}
  local i = 0
  while i < #lines do
    local p = paras[i]
    if not p then
      out[#out + 1] = lines[i + 1]
      to_out[i + 1] = { row = #out, ostart = 0, sstart = 0 }
      to_src[#out] = { { srow = i + 1, ostart = 0, oend = #lines[i + 1], sstart = 0 } }
      i = i + 1
    else
      local _, quotes = lines[p.first + 1]:sub(1, p.col):gsub(">", "")
      local parts, segs, len = {}, {}, 0
      local function flush()
        out[#out + 1] = table.concat(parts)
        to_src[#out] = segs
        parts, segs, len = {}, {}, 0
      end
      for r = p.first, p.last do
        local line = lines[r + 1]
        local start = 1
        if #parts > 0 then
          -- a continuation line: drop its quote markers and indent
          local pos = 1
          for _ = 1, quotes do
            local _, e = line:find("^%s*>%s?", pos)
            if not e then
              break
            end
            pos = e + 1
          end
          start = select(2, line:find("^%s*", pos)) + 1
        end
        local seg = line:sub(start)
        local hard = seg:match("  $") or (seg:match("\\$") and not seg:match("\\\\$"))
        if not hard and r < p.last then
          seg = seg:gsub("%s+$", "")
        end
        if #parts > 0 then
          local prev = parts[#parts]
          local last_char = vim.fn.strcharpart(prev, vim.fn.strchars(prev) - 1)
          -- CJK text runs on without a space where a line broke it
          if not (wide(last_char) and wide(vim.fn.strcharpart(seg, 0, 1))) then
            parts[#parts + 1] = " "
            len = len + 1
          end
        end
        local ostart = len
        parts[#parts + 1] = seg
        len = len + #seg
        segs[#segs + 1] = { srow = r + 1, ostart = ostart, oend = len, sstart = start - 1 }
        to_out[r + 1] = { row = #out + 1, ostart = ostart, sstart = start - 1 }
        if hard and r < p.last then
          flush()
        end
      end
      flush()
      i = p.last + 1
    end
  end
  return out, to_out, to_src
end

-- (row, col) in the file -> (row, col) in the copy, and back
local function to_reader(state, pos)
  local m = state.to_out[pos[1]]
  if not m then
    return { #state.to_src, 0 }
  end
  return { m.row, m.ostart + math.max(0, pos[2] - m.sstart) }
end

local function to_file(state, pos)
  local segs = state.to_src[pos[1]]
  if not segs then
    return { 1, 0 }
  end
  -- the last piece starting at or before the column; the space between two
  -- pieces belongs to the end of the first
  local hit = segs[1]
  for _, s in ipairs(segs) do
    if s.ostart <= pos[2] then
      hit = s
    end
  end
  return { hit.srow, hit.sstart + math.max(0, math.min(pos[2], hit.oend) - hit.ostart) }
end

local function set_cursor(win, pos)
  pcall(vim.api.nvim_win_set_cursor, win, pos)
end

-- Fills the copy from the file as it is now, keeping every window on the copy
-- at the same place in the text.
local function render(reader)
  local state = states[reader]
  local lines = vim.api.nvim_buf_get_lines(state.source, 0, -1, false)
  local out, to_out, to_src = join(lines)
  local places = {}
  if state.to_src then
    for _, win in ipairs(vim.fn.win_findbuf(reader)) do
      places[win] = to_file(state, vim.api.nvim_win_get_cursor(win))
    end
  end
  vim.bo[reader].modifiable = true
  vim.api.nvim_buf_set_lines(reader, 0, -1, false, out)
  vim.bo[reader].modifiable = false
  vim.bo[reader].modified = false
  state.to_out, state.to_src = to_out, to_src
  state.tick = vim.api.nvim_buf_get_changedtick(state.source)
  for win, pos in pairs(places) do
    set_cursor(win, to_reader(state, pos))
  end
end

local function close(reader)
  local state = states[reader]
  local win = vim.api.nvim_get_current_win()
  if not state or not vim.api.nvim_buf_is_valid(state.source) then
    vim.api.nvim_buf_delete(reader, { force = true })
    return
  end
  local pos = to_file(state, vim.api.nvim_win_get_cursor(win))
  vim.api.nvim_win_set_buf(win, state.source)
  set_cursor(win, pos)
  vim.cmd("normal! zz")
end

local function create(source)
  local reader = vim.api.nvim_create_buf(false, true)
  states[reader] = { source = source }
  readers[source] = reader
  vim.b[reader].reader_source = source
  vim.bo[reader].bufhidden = "wipe"
  pcall(vim.api.nvim_buf_set_name, reader, "reader://" .. vim.api.nvim_buf_get_name(source))
  render(reader)

  local group = vim.api.nvim_create_augroup("ReaderView" .. reader, { clear = true })
  -- the file changed (an edit in another window, or a reload after something
  -- else wrote it): show the new text
  vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI", "BufReadPost", "FileChangedShellPost" }, {
    group = group,
    buffer = source,
    callback = function()
      if vim.api.nvim_buf_is_valid(reader) then
        render(reader)
      end
    end,
  })
  vim.api.nvim_create_autocmd("BufEnter", {
    group = group,
    buffer = reader,
    callback = function()
      if vim.api.nvim_buf_is_valid(source) then
        vim.cmd.checktime(source)
        if vim.api.nvim_buf_get_changedtick(source) ~= states[reader].tick then
          render(reader)
        end
      end
    end,
  })
  vim.api.nvim_create_autocmd("BufWipeout", {
    group = group,
    buffer = reader,
    callback = function()
      states[reader], readers[source] = nil, nil
      vim.schedule(function()
        pcall(vim.api.nvim_del_augroup_by_id, group)
      end)
    end,
  })

  for _, key in ipairs({ "q", "Q" }) do
    vim.keymap.set("n", key, function()
      close(reader)
    end, { buffer = reader, desc = "Close reader view" })
  end
  return reader
end

local function open()
  local source = vim.api.nvim_get_current_buf()
  local win = vim.api.nvim_get_current_win()
  if not vim.bo[source].filetype:match("^markdown") then
    vim.notify("Reader view is for markdown buffers", vim.log.levels.WARN)
    return
  end
  local pos = vim.api.nvim_win_get_cursor(win)
  local reader = readers[source]
  if reader and vim.api.nvim_buf_is_valid(reader) then
    if vim.api.nvim_buf_get_changedtick(source) ~= states[reader].tick then
      render(reader)
    end
  else
    reader = create(source)
  end

  vim.api.nvim_win_set_buf(win, reader)
  if vim.bo[reader].filetype ~= "markdown" then
    vim.bo[reader].filetype = "markdown"
  end
  for name, value in pairs(view_options) do
    vim.wo[win][0][name] = value
  end
  set_cursor(win, to_reader(states[reader], pos))
  vim.cmd("normal! zz")
end

function M.toggle()
  local buf = vim.api.nvim_get_current_buf()
  if states[buf] then
    close(buf)
  else
    open()
  end
end

-- exposed for tests
M._join = join

return M
