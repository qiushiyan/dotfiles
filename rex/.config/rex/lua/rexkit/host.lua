-- rexkit.host: which machine an action's work happens on. A key in another
-- host's session runs the config of the app's own machine (ctx.server is
-- set): its rex calls travel through the app to that host, but its files,
-- processes, clipboard and `open` are this machine's. These helpers put each
-- piece of work on the right side (docs/rex.md, § Several machines).

local api = require("rexkit.api")
local feedback = require("rexkit.feedback")
local shell = require("rexkit.shell")

local M = {}

-- Whether a client runs on this machine: a remote app (the laptop's, over
-- Tailscale) reaches the server over the network, so `open` here would open
-- the URL on the wrong screen.
function M.client_is_local(client_id)
  if not client_id then return true end
  local r = api.try("client.inspect", { client_id = client_id })
  local transport = r and r.client and r.client.principal and r.client.principal.transport
  return transport == nil or transport == "unix"
end

-- Whether the app whose key ran an action is on this machine, so `open` and
-- the clipboard here are the ones you are looking at. On another host's
-- session the action runs from the config of the app's own machine (here);
-- otherwise the app may be another machine's, over Tailscale.
function M.app_is_here(ctx)
  return ctx.server ~= nil or M.client_is_local(ctx.client_id)
end

-- Put TEXT on the clipboard of the machine you are looking from: this
-- machine's pasteboard when the app is here and the block is another host's
-- (no tty of it here), else through the block's terminal (OSC 52), which the
-- app showing it copies. FG is the block's front process when the caller has
-- it.
function M.copy(ctx, session_id, block_id, text, fg)
  if ctx.server then return shell.pbcopy(text) end
  return feedback.osc52(session_id, block_id, text, fg)
end

-- The output of a shell command run on the host of the session the action
-- is about, in directory CWD (optional), or nil. SCRIPT is sh source; ARGS
-- become $1, $2, …. Rex's rex.exec.session runs it there, through the
-- session's own server when that is another host's; its output carries
-- stderr too, so the script's is dropped here.
function M.run_there(script, args, cwd)
  local argv = { "/bin/sh", "-c", "( " .. script .. " ) 2>/dev/null", "sh" }
  for _, a in ipairs(args or {}) do argv[#argv + 1] = a end
  local r = rex.exec.session(argv, { cwd = cwd, timeout = 10 })
  local text = r and r.output and r.output:gsub("%s+$", "")
  return text ~= "" and text or nil
end

-- The text of a file in the lab's state directory (~/.local/state/rex-lab)
-- on the session's host, or nil.
function M.read_state(relpath)
  return M.run_there('cat "${XDG_STATE_HOME:-$HOME/.local/state}/rex-lab/$1"', { relpath })
end

return M
