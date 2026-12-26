#!/usr/bin/env python3
"""What a Claude Code session carries, and what the global settings remove from it.

    inventory.py <scratch-dir> <session-id>

1. Starts two headless probes in <scratch-dir> (never in the dotfiles checkout), on the
   account <session-id> ran on:
   "ours" with every settings source, "stock" with project settings only. Each
   init event lists tools, skills, slash commands, agents, plugins and MCP
   servers; the diff is what the global settings take away or add.
2. Sizes the interactive session <session-id> from its transcript: every tool
   definition sent with each request, deferred tool names, MCP server
   instructions, the skill and agent listings, and instruction files. Headless
   probes miss interactive-only tools and plugins, so the auditing session's own
   transcript is the measure of what a real session pays. A session keeps what
   it started with, so a change shows only in a session started after it.

Sizes are characters of JSON or text (about 4 per token).
"""
import glob
import json
import os
import subprocess
import sys


def config_dir():
    return os.environ.get("CLAUDE_CONFIG_DIR") or os.path.expanduser("~/.claude")


def transcript(sid):
    paths = glob.glob(os.path.join(config_dir(), "projects", "*", f"{sid}.jsonl"))
    if not paths:
        sys.exit(f"no transcript for session {sid} under {config_dir()}/projects")
    return [json.loads(line) for line in open(paths[0])]


def use_account_of(lines):
    """Point the probes at the account the session ran on, since tools and gated skills differ
    by account. Returns its name, without the mail domain."""
    owner = next((d.get("accountUuid") for d in lines if d.get("type") == "session-owner"), None)
    for path in glob.glob(os.path.expanduser("~/.claude-accounts/*/.claude.json")):
        try:
            account = (json.load(open(path)).get("oauthAccount") or {}).get("accountUuid")
        except (OSError, ValueError):
            continue
        if owner and account == owner:
            os.environ["CLAUDE_CONFIG_DIR"] = os.path.dirname(path)
            return os.path.basename(os.path.dirname(path)).split("@")[0]
    return "unknown"


def settings_env():
    try:
        return set(json.load(open(os.path.join(config_dir(), "settings.json"))).get("env", {}))
    except (OSError, ValueError):
        return set()


def probe(scratch, name, extra, stock=False):
    # This shell inherits the running session's variables, the settings' own `env` among them.
    # The stock probe drops those and the parent session's markers, or the diff would hide what
    # the `env` block removes.
    env = dict(os.environ, CLAUDE_CODE_ARTIFACT="1")
    if stock:
        for k in list(env):
            if k in settings_env() or k == "CLAUDECODE" or k.startswith(("CLAUDE_CODE_CHILD", "CLAUDE_CODE_SESSION", "CLAUDE_EFFORT")):
                del env[k]
    out = subprocess.run(
        ["claude", "-p", "--no-session-persistence", "--output-format", "stream-json", "--verbose", *extra, "ok"],
        cwd=scratch, env=env, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=240,
    )
    for line in out.stdout.splitlines():
        try:
            d = json.loads(line)
        except ValueError:
            continue
        if d.get("subtype") == "init":
            return d
    sys.exit(f"{name} probe printed no init event; stderr:\n{out.stderr[-2000:]}")


def names(d, key):
    v = d.get(key) or []
    return {x if isinstance(x, str) else x.get("source") or x.get("name") for x in v}


def diff(ours, stock):
    print(f"## Probe diff (CLI {ours.get('claude_code_version')})\n")
    for key in ("tools", "mcp_servers", "plugins", "agents", "skills", "slash_commands"):
        a, b = names(ours, key), names(stock, key)
        print(f"- **{key}**: ours {len(a)}, stock {len(b)}")
        if b - a:
            print(f"  - removed by our settings: {', '.join(sorted(b - a))}")
        if a - b:
            print(f"  - added by our setup: {', '.join(sorted(a - b))}")
    print()


def size_session(sid, lines, account):
    seen, shape, mode = {}, None, None
    for d in lines:
        if d.get("type") == "api-request-shape" and shape is None:
            shape = d["shape"]
        mode = mode or d.get("permissionMode")
        if d.get("type") == "attachment":
            a = d["attachment"]
            seen.setdefault(a.get("type"), a)
    print(f"## Interactive session {sid} (account {account}, {mode} mode)\n")
    if shape:
        tools = sorted(shape["tools"], key=lambda t: -len(json.dumps(t)))
        total = sum(len(json.dumps(t)) for t in tools)
        print(f"- **Tool definitions sent every request:** {len(tools)} tools, {total:,} chars")
        for t in tools:
            print(f"  - {t['name']}: {len(json.dumps(t)):,}")
    a = seen.get("deferred_tools_delta")
    if a:
        print(f"- **Deferred tools** (one name each until loaded): {', '.join(a['addedNames'])}")
    a = seen.get("mcp_instructions_delta")
    if a:
        blocks = ", ".join(f"{n} {len(b):,}" for n, b in zip(a["addedNames"], a["addedBlocks"]))
        print(f"- **MCP server instructions:** {blocks}")
    a = seen.get("agent_listing_delta")
    if a:
        print(f"- **Agent types:** {', '.join(a['addedTypes'])} ({len(json.dumps(a.get('addedLines', ''))):,} chars)")
    a = seen.get("skill_listing")
    if a:
        print(f"- **Skill listing:** {a.get('skillCount')} model-visible skills, {len(a['content']):,} chars: {', '.join(a.get('names') or [])}")
    a = seen.get("instructions")
    if a:
        files = ", ".join(f"{os.path.basename(f.get('path', '?'))} {len(f.get('content', '')):,}" for f in a["files"])
        print(f"- **Instruction files:** {files}")


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    scratch, sid = sys.argv[1], sys.argv[2]
    if os.path.exists(os.path.join(scratch, ".git")) or os.path.realpath(scratch).startswith(os.path.realpath(os.path.expanduser("~/dotfiles"))):
        sys.exit("run the probes from a scratch directory, not a checkout")
    os.makedirs(scratch, exist_ok=True)
    lines = transcript(sid)
    account = use_account_of(lines)
    diff(probe(scratch, "ours", []), probe(scratch, "stock", ["--setting-sources", "project"], stock=True))
    size_session(sid, lines, account)


if __name__ == "__main__":
    main()
