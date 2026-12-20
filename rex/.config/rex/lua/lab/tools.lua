-- lab.tools: actions that hand a pane's context to another tool: its path
-- to the clipboard, its repository to GitHub, its URLs, its scrollback to a
-- page; and ctrl+v's paste, the app's own but for Neovim. Each puts its work
-- on the right machine when the session is another host's (rexkit.host).

local action = require("lab.action")
local api = require("rexkit.api")
local feedback = require("rexkit.feedback")
local host = require("rexkit.host")
local shell = require("rexkit.shell")
local state = require("rexkit.state")

local define = action.group("Tools")

-- prefix ;: TabType on the viewing Mac resolves the focused pane,
-- including a session on another host. Never launch a second app or tap.
define{
  name = "snippet_browser",
  title = "Browse TabType Snippets",
  run = function(ctx)
    if not host.app_is_here(ctx) then return { requested = false } end
    local result = rex.exec{ "/usr/bin/notifyutil", "-p", "com.qiushiyan.TabType.browseSnippets" }
    return { requested = result ~= nil and result.ok }
  end,
}

-- prefix y / Y: copy the focused file's path when nvim runs in the block
-- (nvim writes it to a file named for the block, config/autocmds.lua), else
-- the directory the block works in (api.cwd: for Claude Code, the checkout
-- its agent works in). rel = true gives the
-- path relative to nvim's cwd. The copy lands on the clipboard of the
-- machine you are looking from (host.copy).
define{
  name = "copy_path",
  title = "Copy Path",
  args = action.schema({ rel = { type = "boolean" } }),
  run = function(ctx, args)
    local sid, bid = action.block(ctx, args)
    if not (sid and bid) then return { copied = false, reason = "no focused block" } end
    local path
    local fg = api.foreground(sid, bid)
    if fg and fg.name == "nvim" then
      local body = host.read_state("yank/" .. bid:gsub(":", "_"))
      local abs, rel = (body or ""):match("^([^\n]+)\n?([^\n]*)")
      path = args.rel and rel ~= "" and rel or abs
    end
    path = path or (fg and api.cwd(sid, bid, fg))
    if not path then
      feedback.toast(sid, bid, "warn", "Copy path", "nothing to copy here")
      return { copied = false, reason = "no path" }
    end
    if not host.copy(ctx, sid, bid, path, fg) then
      feedback.toast(sid, bid, "error", "Copy path", "could not reach the terminal")
      return { copied = false, reason = "no tty" }
    end
    feedback.toast(sid, bid, "ok", "Copied", shell.tilde(path))
    return { copied = path }
  end,
}

-- ctrl+v: the app's paste (pane.paste), as cmd+v: text, or a copied image or
-- file saved and its path typed, uploaded first to a pane on another host.
-- Neovim pastes an image itself (img-clip: a file under /tmp/img-clip, and
-- in Markdown its ![](path) link), so where Neovim is in front, including
-- Claude Code's Ctrl+G editor, the key goes to it. The pane's front process
-- cannot say so (in the Ctrl+G editor it is Claude's), so Neovim keeps a file
-- named for the block while it runs (nvim config/autocmds.lua), read here
-- without a fork. A pane on another host keeps its file there, so it gets
-- the app's paste. A file a crashed Neovim left sends the key to whatever
-- runs next, until a shell prompt in the pane removes it (rex.zsh).
define{
  name = "paste",
  title = "Paste, Neovim-Aware",
  args = action.schema({}),
  run = function(ctx, args)
    local _, bid = action.block(ctx, args)
    if bid and not ctx.server and state.read("nvim/" .. bid:gsub(":", "_")) then
      rex.client.queue("pane.send_key", { key = "ctrl+v" })
      return { passed = "nvim" }
    end
    rex.client.queue("pane.paste", {})
    return { pasted = true }
  end,
}

-- Drive serves each machine's own batches. Resolve the pane's host even
-- when the app is on another machine. A remote client gets a copied URL.
local pages = {
  mac = "https://qiushis-macbook-pro.tailf7adf1.ts.net:8444/",
  mini2 = "https://qiushi-mini-2.tailf7adf1.ts.net:8444/",
}

define{
  name = "drive_page",
  title = "Open Drive decisions",
  args = action.schema({ other = { type = "boolean" } }),
  run = function(ctx, args)
    local machine = host.run_there('cat "$HOME/.config/machine"')
    if not pages[machine] then
      local reason = "Select a Mini 2 or laptop session to open Drive"
      feedback.notify("Drive", reason)
      return { opened = false, reason = reason }
    end
    if args.other then machine = machine == "mac" and "mini2" or "mac" end
    local sid, bid = action.block(ctx, args)
    local url = pages[machine]
    if bid and not args.other then
      local batch = host.run_there('"$HOME/.local/bin/drive" batch current --block "$1"', { bid })
      if batch then url = url .. "#" .. batch end
    end
    if not ctx.server and not host.client_is_local(ctx.client_id) then
      feedback.osc52(sid, bid, url)
      feedback.toast(sid, bid, "ok", "Copied Drive URL", url)
      return { copied = url }
    end
    shell.open(url)
    return { opened = url }
  end,
}

-- The URL gopen would open for the checkout in DIR, run on the session's
-- host, or nil.
local function gopen_url(dir)
  local url = host.run_there("gopen --print </dev/null", {}, dir)
  return url and url:match("https?://%S+")
end

-- prefix g: open the block's repo on GitHub with gopen (~/dev/gopen): the
-- PR when the branch has one, else the branch. In the background, since the
-- PR lookup can take a network call; a toast says what it opened.
define{
  name = "gopen",
  title = "Open on GitHub",
  args = action.schema({}),
  run = function(ctx, args)
    local sid, bid = action.block(ctx, args)
    local dir = sid and bid and api.cwd(sid, bid)
    if not dir then return { opened = false, reason = "no directory" } end
    feedback.toast(sid, bid, "info", "GitHub", "opening " .. dir:match("[^/]+$") .. "…", 1.5)
    -- On another host's session gopen runs there, in the block's checkout,
    -- and the URL opens here, where the app is.
    if ctx.server then
      local url = gopen_url(dir)
      if not url then
        feedback.notify("GitHub", "gopen found no URL: is the branch on origin?")
        return { opened = false, reason = "gopen found no URL" }
      end
      shell.open(url)
      return { opened = url }
    end
    -- A key pressed in the laptop's app would open the browser on this
    -- machine: there the URL goes to that app's clipboard instead (OSC 52).
    if not host.client_is_local(ctx.client_id) then
      local url = gopen_url(dir)
      if not url then return { opened = false, reason = "gopen found no URL" } end
      feedback.osc52(sid, bid, url)
      feedback.toast(sid, bid, "ok", "Copied GitHub URL", url)
      return { copied = url }
    end
    -- gopen prints the URL it opened; exit 3 means the branch is not on origin.
    local toast = "REX_SESSION=" .. shell.quote(sid) .. " REX_BLOCK=" .. shell.quote(bid) .. " rex-toast"
    shell.spawn("cd " .. shell.quote(dir) .. " && export PATH=" .. shell.quote(shell.PATH)
      .. " && url=$(gopen </dev/null 2>/dev/null); rc=$?;"
      .. " case $rc in 0) " .. toast .. " ok 'Opened on GitHub' \"$url\" ;;"
      .. " 3) " .. toast .. " warn GitHub 'branch not on origin: run gopen in the pane to push' ;;"
      .. " *) " .. toast .. " error GitHub \"gopen failed ($rc)\" ;; esac")
    return { opening = dir }
  end,
}

-- prefix G: my open pull requests in planlab-ai/main. From the laptop's app
-- on another machine's server, the URL goes to its clipboard instead.
local MY_PRS = "https://github.com/planlab-ai/main/pulls?q=is%3Apr+is%3Aopen+author%3Aqiushiyan"

define{
  name = "my_prs",
  title = "Open My Planlab PRs",
  args = action.schema({}),
  run = function(ctx, args)
    if not ctx.server and not host.client_is_local(ctx.client_id) then
      local sid, bid = action.block(ctx, args)
      feedback.osc52(sid, bid, MY_PRS)
      feedback.toast(sid, bid, "ok", "Copied PRs URL", MY_PRS)
      return { copied = MY_PRS }
    end
    shell.open(MY_PRS)
    return { opened = MY_PRS }
  end,
}

-- prefix u: pick a URL or file from the block's screen and scrollback and open
-- it (rex-urls), in a split below it. Rex hands over the whole scrollback as
-- text (`format`), so no copy mode is involved.
define{
  name = "urls",
  title = "Open a URL or File from This Pane",
  args = action.schema({}),
  run = function(ctx, args)
    local sid, bid = action.block(ctx, args)
    if not (sid and bid) then return { opened = false } end
    -- The picker runs on the session's host; Rex's `rex open` there opens the
    -- pick on the Mac whose app shows the split.
    local block = api.split(sid, bid, { direction = "vertical", ratio = 0.6, label = "urls",
      cwd = api.cwd(sid, bid), command = shell.bin("rex-urls", sid, bid), focus = true })
    return { opened = block }
  end,
}

-- prefix e: the pane's screen and scrollback, colours kept, as an HTML page
-- (rex-export), opened in the browser of the machine the key was pressed on:
-- here, or, from the laptop's app, the path goes to its clipboard.
define{
  name = "export_pane",
  title = "Export Pane as HTML",
  args = action.schema({}),
  run = function(ctx, args)
    local sid, bid = action.block(ctx, args)
    if not (sid and bid) then return { exported = false } end
    -- rex-export runs here; on another host's session its rex calls go there.
    local server = ctx.server and ("REX_SERVER=" .. shell.quote(ctx.server) .. " ") or ""
    -- It prints the page's path, or why it could not: raised, so the log and
    -- the app say it while toasts are off.
    local out = shell.capture(server .. "PATH=" .. shell.quote(shell.PATH) .. " "
      .. shell.quote(os.getenv("HOME") .. "/.local/bin/rex-export") .. " "
      .. shell.quote(sid) .. " " .. shell.quote(bid) .. " 2>&1")
    local path = out and out:match("^/[^\n]+%.html$")
    if not path then error(out or "rex-export printed nothing", 0) end
    if host.app_is_here(ctx) then
      shell.open(path)
    else
      feedback.osc52(sid, bid, path)
    end
    feedback.toast(sid, bid, "ok", "Exported", shell.tilde(path))
    return { exported = path }
  end,
}
