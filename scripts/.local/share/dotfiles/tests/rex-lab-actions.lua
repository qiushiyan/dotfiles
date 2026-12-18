-- rex-lab-actions.lua: press the lab's daily keys on a scratch server as a key
-- would (client.action, origin = "key") and check what each did to the server
-- and what it queued for the app. test-rex-lab.sh runs it with `rex do` and
-- reads its lines: "  ok   NAME", "  FAIL NAME  -- DETAIL", then RESULT.
--
-- It presses nav, window_goto, drive_page, copy_path, split_here, steps_sidecar and paste,
-- each while another tab is the server's active one.
--
-- Every pane it opens runs a command with login = false. A pane with no
-- command is the account's real login shell under the real HOME, whose
-- rex.zsh reaches the live server. So `window_new_here`, which starts one, is
-- not pressed here.
local SHELL = "com.superlogical.terminal.shell"
local function blk(label, cmd)
  return { block = { flavor = SHELL, label = label, options = { command = cmd or { "/bin/sleep", "3600" }, login = false, cwd = "/tmp" } } }
end
local function must(m, p) local r, e = rex.call(m, p); if r == nil then error(m .. ": " .. tostring(e)) end; return r end
local pass, fail = 0, 0
local function ok(name, cond, detail)
  if cond then pass = pass + 1 else fail = fail + 1 end
  print((cond and "  ok   " or "  FAIL ") .. name .. (cond and "" or ("  -- " .. tostring(detail))))
end
local function dump(v, d)
  d = d or 0
  if type(v) ~= "table" or d > 5 then return tostring(v) end
  local parts = {}
  for k, x in pairs(v) do parts[#parts + 1] = tostring(k) .. "=" .. dump(x, d + 1) end
  table.sort(parts)
  return "{" .. table.concat(parts, ",") .. "}"
end

local S = must("session.create", { label = "smoke" }).session_id
must("session.attach", { session_id = S })
local w1 = must("session.new_window", { session_id = S, layout = { split = { direction = "horizontal", before = blk("a"), after = blk("b") } } })
local w2 = must("session.new_window", { session_id = S, layout = blk("c") })
must("session.new_window", { session_id = S, layout = blk("d") })
local A = w1.block_ids[1]
-- The server's active window is tab 2 while keys are pressed in tab 1: what a
-- second app looking at another tab, or a script, leaves behind.
must("session.focus_window", { session_id = S, window_id = w2.window_id })

local function press(action, block, args)
  local r, e = rex.call("client.action", { action = action, origin = "key", session_id = S, block_id = block, args = args })
  return (r and r.result) or {}, (r and r.client_actions) or {}, e
end
local function window_of(block)
  for _, b in ipairs(must("session.list_blocks", { session_id = S }).blocks) do
    if b.block_id == block then return b.window_id, b.label end
  end
end
local function steps(q) local out = {}; for _, s in ipairs(q) do out[#out + 1] = s.action end; return table.concat(out, ",") end

local r, q, e
local driver = assert(io.open(os.getenv("HOME") .. "/driver-block", "w"))
driver:write(A)
driver:close()
r, q, e = press("drive_page", A, {})
ok("Drive follows the pressed driver", r.opened and r.opened:match("qiushi%-mini%-2%..+/#night$"), e or dump(r))
r, q, e = press("drive_page", w1.block_ids[2], {})
ok("Drive opens All outside a driver", r.opened and r.opened:match("/$"), e or dump(r))
r, q, e = press("drive_page", A, { other = true })
ok("Drive opens All on the other host", r.opened and r.opened:match("macbook%-pro%..+/$"), e or dump(r))

r, q = press("nav", A, { direction = "right" });  ok("nav right from a queues pane.focus", steps(q) == "pane.focus", dump(q))
r, q = press("window_goto", A, { index = 3 });    ok("window_goto 3 from tab 1 steps twice", steps(q) == "client.tab.next,client.tab.next", dump(q))

-- A pane whose front process reported a directory (OSC 7, as rex-agent does
-- for Claude Code) works there, not where the process sits. The reporter sits
-- in /tmp and reports /usr/lib, one character percent-encoded.
local function proc_cwd(block)
  local p = block and rex.block.call("com.superlogical.terminal", "process", { session_id = S, block_id = block, args = {} })
  return p and (p.foreground or p.child or {}).cwd
end
local OSC7 = string.char(27) .. "]7;file://h/usr/%6Cib" .. string.char(27) .. "\\"
local w4 = must("session.new_window", { session_id = S,
  layout = blk("reporter", { "/bin/sh", "-c", "printf '%s' \"$1\"; /bin/sleep 3600; :", "sh", OSC7 }) })
must("session.focus_window", { session_id = S, window_id = w2.window_id })
local REP = w4.block_ids[1]
rex.sleep(0.3)
r = press("copy_path", REP, {});    ok("copy_path copies the directory the front process reported", r.copied == "/usr/lib", dump(r))
r, q, e = press("split_here", REP, { direction = "right", command = { "/bin/sleep", "3600" } })
ok("split_here opens in the pressed pane's tab, in the reported directory", r.opened ~= nil
  and window_of(r.opened) == w4.window_id and proc_cwd(r.opened) == "/usr/lib", e or (dump(r) .. " cwd " .. tostring(proc_cwd(r.opened))))
if r.opened then rex.call("block.close", { session_id = S, block_id = r.opened }) end
r, q, e = press("split_here", A, { direction = "down", command = { "/bin/sleep", "3600" } })
local acwd = proc_cwd(r.opened)
ok("split_here down from a plain pane opens beside it, in its directory", r.opened ~= nil
  and window_of(r.opened) == w1.window_id and (acwd == "/tmp" or acwd == "/private/tmp"), e or (dump(r) .. " cwd " .. tostring(acwd)))
if r.opened then rex.call("block.close", { session_id = S, block_id = r.opened }) end
must("session.close_window", { session_id = S, window_id = w4.window_id })

r, q, e = press("steps_sidecar", A, {})
ok("steps_sidecar opens beside the pressed pane", window_of(r.block) == w1.window_id, e or "landed in another tab")
if r.block then rex.call("block.close", { session_id = S, block_id = r.block }) end

-- ctrl+v: the app's paste, unless the pane's Neovim left its file (the
-- nvim config writes it while it runs); then the key goes to Neovim.
local mark = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/rex-lab/nvim/" .. A:gsub(":", "_")
r, q = press("paste", A, {})
ok("paste without Neovim is the app's paste", r.pasted == true and steps(q) == "pane.paste", dump(q))
rex.exec({ "/bin/mkdir", "-p", (mark:gsub("/[^/]+$", "")) })
local f = io.open(mark, "w")
if f then f:write("1\n"); f:close() end
r, q = press("paste", A, {})
ok("paste with Neovim in front passes ctrl+v to it", f ~= nil and r.passed == "nvim" and steps(q) == "pane.send_key", dump(q))
os.remove(mark)

print(string.format("RESULT %d passed, %d failed", pass, fail))
rex.stop(fail == 0 and 0 or 1)
