-- rex do ~/.config/rex/scripts/steps.lua [-s SESSION session=SESSION block=BLOCK] [sid=CLAUDE_SESSION] [bin=claude-steps]
--
-- A steps sidecar: `claude-steps show` for the Claude session in one agent
-- block, redrawn each time that block reports a status (rex-agent publishes
-- on every prompt, tool call and stop), so it is current after every turn
-- without polling. The block's Claude session is found again on each redraw,
-- so /clear and /resume carry it to the new session. It stops, closing its
-- pane, when the agent block is gone. `rex-steps` and the steps_sidecar action (⌘⇧S) open it.
--
-- Rex brings it back after a server restart (rexkit.resume, and the
-- steps-sidecar rule in lab/agents.lua). The command Rex runs again names no
-- block, so without block= the sidecar's agent is the block its own label
-- names, steps·<last 6 of the agent's id>, and the session is the one it runs in.

-- The library beside this script: a pane Rex restores can start its shell
-- with another HOME than the server's (docs/rex.md § Restarting).
local SELF = debug.getinfo(1, "S").source:gsub("^@", "")
package.path = SELF:match("^(.*)/[^/]*$") .. "/../lua/?.lua;" .. package.path
local agents = require("rexkit.agents")
local api = require("rexkit.api")
local resume = require("rexkit.resume")
local shell = require("rexkit.shell")

local SESSION = rex.args.session or rex.session_id

-- The agent block this sidecar's label names.
local function labelled_agent()
  local blocks = api.terminals(SESSION)
  local of
  for _, b in ipairs(blocks) do
    if b.block_id == rex.block_id then of = (b.label or ""):match("^steps·(%w+)$") end
  end
  if not of then return nil end
  for _, b in ipairs(blocks) do
    if b.block_id ~= rex.block_id and b.block_id:sub(-#of) == of then return b.block_id end
  end
end

local BLOCK = rex.args.block or (SESSION and labelled_agent())
local BIN = rex.args.bin or (os.getenv("HOME") .. "/.local/bin/claude-steps")
if not (SESSION and BLOCK) then error("steps.lua needs block=, or a pane labelled steps·<its agent's id>") end

local real = resume.real(SELF)
if real then resume.report({ "rex", "do", real }) end

local ESC = string.char(27)
local function dim(s) return ESC .. "[90m" .. s .. ESC .. "[0m" end

-- The sidecar's own grid, from Rex (its block's size method).
local function size()
  local s = (rex.block_id or "") ~= "" and api.block(rex.session_id, rex.block_id, "size")
  return (s and s.rows) or 40, (s and s.columns) or 80
end

local function agent_label()
  for _, b in ipairs(api.terminals(SESSION)) do
    if b.block_id == BLOCK then return b.label end
  end
end

local state = ""

-- The agent is gone: close this sidecar's pane. A sidecar Rex resumed runs as
-- a job of the pane's shell, so stopping alone would leave that shell behind.
local function gone()
  if rex.block_id then api.close(SESSION, rex.block_id) end
  rex.stop(0)
end

local function render()
  local label = agent_label()
  if not label then gone() return end
  local sid = rex.args.sid
  -- Claude reports at SessionStart before it writes its sessions file, so a
  -- first look can come up empty: give it a few seconds.
  for _ = 1, 6 do
    if sid then break end
    sid = agents.claude_session(SESSION, BLOCK)
    if not sid and state ~= "" then rex.sleep(1) else break end
  end
  local rows, cols = size()

  local lines = {}
  local head = ESC .. "[1msteps" .. ESC .. "[0m " .. dim("· " .. label .. (state ~= "" and " · " .. state or "")
    .. (sid and " · " .. sid:sub(1, 8) or "") .. " · " .. os.date("%H:%M:%S"))
  lines[1] = head
  lines[2] = ""
  if not sid then
    lines[3] = dim("No Claude session in this block yet; the steps appear")
    lines[4] = dim("once Claude starts here and reports.")
  else
    local body = shell.capture(string.format("CLICOLOR_FORCE=1 COLUMNS=%d %s show %s 2>&1",
      cols, shell.quote(BIN), shell.quote(sid))) or ""
    if body:find("no transcript", 1, true) then
      body = dim("A new session: its steps appear after the first prompt.")
    end
    -- Through a local: `for … in (s:gsub(…) .. x):gmatch(…)` crashes Rex's Lua
    -- (docs/rex.md, § Lessons).
    body = body .. "\n"
    for line in body:gmatch("(.-)\n") do
      if #lines >= rows - 1 then break end
      lines[#lines + 1] = line
    end
  end
  io.write(ESC .. "[H" .. ESC .. "[2J" .. table.concat(lines, "\n"))
  io.stdout:flush()
end

rex.on("block_event", function(target, ev)
  if target.block_id ~= BLOCK then return end
  if ev.name == "program_status_changed" then
    state = (ev.record and ev.record.state) or ""
    render()
  end
end)

-- A closed agent block reports nothing more, so the layout changes are
-- where its sidecar learns it is gone.
rex.on("session_view_changed", function()
  if not agent_label() then gone() end
end)

render()
