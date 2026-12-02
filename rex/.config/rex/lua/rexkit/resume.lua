-- rexkit.resume: a `rex do` script that Rex brings back after a server
-- restart, through the Program Resume Protocol (OSC 7577,
-- https://www.superlogical.com/rex/docs/build/program-resume.md). The script
-- reports the command that starts it again; a trust rule in init.lua names
-- that command exactly, and Rex runs it in the restored pane, which keeps its
-- block id. A resumed script reports again when it starts, so it comes back
-- after every restart. Rex keeps no record for a script it cannot trust, so a
-- report on a server without the rule is harmless.
--
-- One fork for a path and three for the report, once per script, so
-- nothing on a key's path calls here.

local M = {}

local HOME = os.getenv("HOME")

local function out(argv, stdin)
  local r = rex.exec(argv, stdin and { stdin = stdin } or nil)
  return r and r.ok and (r.stdout:gsub("%s+$", "")) or nil
end

-- PATH with its directories' symbolic links followed: ~/.config/rex/scripts
-- links into the dotfiles, and Rex checks a resumed path after following
-- them, so the rule and the report both name the real one.
function M.real(path)
  local dir, name = path:match("^(.*)/([^/]+)$")
  local real = dir and out({ "/bin/sh", "-c", 'cd "$1" 2>/dev/null && pwd -P', "sh", dir })
  return real and (real .. "/" .. name) or nil
end

-- One of the lab's scripts, as the trust rule names it.
function M.script(name) return M.real(HOME .. "/.config/rex/scripts/" .. name) end

local function b64(s) return out({ "/usr/bin/base64" }, s) end

-- Report ARGV as the command that brings this script back. The report names
-- the script's own process, the `rex do` that runs it: the parent of a
-- command it starts. Nothing happens outside a terminal that takes reports.
function M.report(argv)
  local token = os.getenv("OSC7577_TOKEN")
  if not token or token == "" then return false end
  local pid = out({ "/bin/sh", "-c", 'printf %s "$PPID"' })
  local words = {}
  for i, a in ipairs(argv) do words[i] = b64(a) end
  local cwd = b64(HOME)
  if not (pid and cwd and #words == #argv) then return false end
  local body = ("pid=%s:time=%d:argv=%s:cwd=%s"):format(pid, os.time(), table.concat(words, ","), cwd)
  -- The token reaches shasum on stdin, never on a command line.
  local mac = out({ "/usr/bin/shasum", "-a", "256" }, body .. ":" .. token)
  if not mac then return false end
  io.write("\27]7577;" .. body .. ":mac=" .. mac:sub(1, 64) .. "\27\\")
  io.stdout:flush()
  return true
end

return M
