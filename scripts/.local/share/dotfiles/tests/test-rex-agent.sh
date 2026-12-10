#!/usr/bin/env bash
# Claude Code hook events become Rex program status on the terminal CLAUDE_PID owns, as text Rex keeps; the pane's session file follows Rex's resume record.
# covers: rex/.local/bin/rex-agent
#
# Usage: bash test-rex-agent.sh [R1 R3 ...]
#
# ISOLATION. Each hook in R1-R3, R9 and R12-R17 runs under script(1), whose pty
# stands in for the block's terminal and keeps the OSC 7501 sequence
# rex-agent writes to it. R5 and R6 start every process tree detached (a new
# session, reparented to launchd), so the only terminal a hook can reach is a
# sandbox pty, never the one running this suite; CLAUDE_PID is unset for the
# rest. HOME is the sandbox's, where `rex` is a stub that logs each call and
# answers a block's resume records from records.json, so no hook reaches a
# real server or the real records.

set -uo pipefail
unset CLAUDE_PID XDG_STATE_HOME

AGENT="$(cd "$(dirname "$0")/../../../../../rex/.local/bin" && pwd)/rex-agent"
PASS=0; FAIL=0; FAILED=""
SANDBOX=$(mktemp -d /tmp/rex-agent-test.XXXXXX)
cleanup() {
    local f; for f in "$SANDBOX"/*.pid; do [ -s "$f" ] && kill "$(cat "$f")" 2>/dev/null; done
    [ -n "${KEEP:-}" ] && { echo "kept $SANDBOX"; return; }; rm -rf "${SANDBOX:-}"
}
trap cleanup EXIT
export HOME="$SANDBOX/home"
mkdir -p "$HOME/.local/bin"
cat > "$HOME/.local/bin/rex" <<STUB
#!/bin/sh
echo "\$*" >> "$SANDBOX/rex-calls"
case "\$*" in *program_resume_records*) cat "$SANDBOX/records.json" 2>/dev/null ;; esac
STUB
chmod +x "$HOME/.local/bin/rex"
PANES="$HOME/.local/state/rex-lab/panes"

ok() {  # ok <name> <expected> <actual>
    if [ "$2" = "$3" ]; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$1" "$2" "$3"; fi
}

want() { [ ${#ONLY[@]} -eq 0 ] && return 0; case " ${ONLY[*]} " in *" $CASE "*) return 0;; esac; return 1; }
ONLY=("$@")

# hook JSON [BLOCK] [pwd]: the status rex-agent reports for one hook, as
# state[:kind=K] msg=TEXT, or nothing; with "pwd", the directory its OSC 7
# report names, decoded, or "none".
hook() {
    printf '%s' "$1" > "$SANDBOX/in.json"
    : > "$SANDBOX/tty"
    REX_BLOCK="${2-block:test}" script -q "$SANDBOX/tty" /bin/bash -c "'$AGENT' claude < '$SANDBOX/in.json'" < /dev/null >/dev/null 2>&1
    reported "$SANDBOX/tty" ${3:+"$3"}
}

# reported FILE [pwd]: the report recorded in FILE, as hook prints it, or
# with "pwd" the path of the OSC 7 report that comes before it.
reported() {
    /usr/bin/python3 - "$@" <<'PY'
import base64, re, sys, urllib.parse
raw = open(sys.argv[1], "rb").read().decode("utf-8", "replace")
if sys.argv[2:] == ["pwd"]:
    p = re.search(r"\x1b\]7;file://[^/\x1b]*(/[^\x1b\x07]*)\x1b\\\x1b\]7501;", raw)
    print(urllib.parse.unquote(p.group(1)) if p else "none")
    sys.exit()
m = re.search(r"\x1b\]7501;([^\x1b\x07]*)", raw)
if m:
    fields = dict(f.split("=", 1) for f in m.group(1).split(":") if "=" in f)
    out = fields["state"] + (":kind=" + fields["kind"] if "kind" in fields else "")
    if "msg" in fields:
        out += " msg=" + base64.b64decode(fields["msg"]).decode()
    print(out)
PY
}

# detached CMD...: run CMD in a new session with no controlling tty,
# reparented to launchd, so no ancestor of it holds this suite's terminal.
detached() {
    /usr/bin/python3 -c 'import os, sys
os.setsid()
if os.fork(): os._exit(0)
os.execvp(sys.argv[1], sys.argv[1:])' "$@" < /dev/null > /dev/null 2>&1
}

# until_file FILE: wait up to 5s for FILE to exist.
until_file() { local i; for i in $(seq 50); do [ -e "$1" ] && return 0; sleep 0.1; done; return 1; }

# standin NAME [tty]: a long-running stand-in for Claude Code, on a sandbox
# pty of its own when "tty" is given (recorded in NAME.tty, flushed at each
# write), else with no terminal; prints its pid, which cleanup kills.
standin() {
    local name=$SANDBOX/$1
    if [ "${2:-}" = tty ]; then
        detached script -q -F "$name.tty" /bin/sh -c "echo \$\$ > '$name.pid'; exec sleep 60"
    else
        detached /bin/sh -c "echo \$\$ > '$name.pid'; exec sleep 60"
    fi
    until_file "$name.pid" && sleep 0.2
    cat "$name.pid"
}

# ttyless_hook JSON PTY [CLAUDE_PID]: a hook with no controlling tty, run by a
# shell on a sandbox pty (recorded in PTY), the way Claude Code runs one; then
# the report PTY recorded, if any.
ttyless_hook() {
    local done="$SANDBOX/hook.done.$RANDOM"
    printf '%s' "$1" > "$SANDBOX/in.json"
    detached script -q "$2" /bin/sh -c "
        ${3:+CLAUDE_PID=$3 export CLAUDE_PID;} REX_BLOCK=block:test export REX_BLOCK
        /usr/bin/python3 -c 'import os, sys; os.setsid(); os.execvp(sys.argv[1], sys.argv[1:])' \
            '$AGENT' claude < '$SANDBOX/in.json'
        touch '$done'"
    until_file "$done" && sleep 0.2
    reported "$2"
}

# hook_from_claude JSON PID: a detached hook whose CLAUDE_PID is PID.
hook_from_claude() {
    local done="$SANDBOX/hook.done.$RANDOM"
    printf '%s' "$1" > "$SANDBOX/in.json"
    detached /bin/sh -c "CLAUDE_PID=$2 REX_BLOCK=block:test '$AGENT' claude < '$SANDBOX/in.json'; touch '$done'"
    until_file "$done" && sleep 0.2
}

CASE=R1; if want; then
    ok "R1 a rejected login reads blocked:auth with the session's last words" \
        "blocked:kind=auth msg=Login expired · Please run /login" \
        "$(hook '{"hook_event_name":"StopFailure","cwd":"/w/main","error":"authentication_failed","error_details":"401","last_assistant_message":"Login expired · Please run /login"}')"
fi

CASE=R2; if want; then
    ok "R2 another API failure reads error" "error msg=API Error: overloaded" \
        "$(hook '{"hook_event_name":"StopFailure","cwd":"/w/main","error":"rate_limit","last_assistant_message":"API Error: overloaded"}')"
fi

CASE=R3; if want; then
    ok "R3 a finished turn reads done" "done" "$(hook '{"hook_event_name":"Stop","cwd":"/w/main"}')"
fi

CASE=R5; if want; then
    pid=$(standin claude5 tty)
    hook_from_claude '{"hook_event_name":"PostToolUse","cwd":"/w/main","tool_name":"Bash"}' "$pid"
    ok "R5 a hook with no tty reports to the terminal CLAUDE_PID names" \
        "working msg=ran Bash" "$(reported "$SANDBOX/claude5.tty")"
fi

CASE=R6; if want; then
    pid=$(standin claude6)
    ok "R6 a Claude Code with no terminal gets no report, though an ancestor has one" \
        "" "$(ttyless_hook '{"hook_event_name":"Stop","cwd":"/w/main"}' "$SANDBOX/r6.tty" "$pid")"
fi

CASE=R9; if want; then
    ok "R9 control characters become spaces" 'working msg=one two three four five six' \
        "$(hook '{"hook_event_name":"UserPromptSubmit","cwd":"/w/main","prompt":"one\rtwo\u001bthree\u0085four\u007ffive\tsix"}')"
fi

CASE=R12; if want; then
    repo="$SANDBOX/a repo é"
    mkdir -p "$repo/.git" "$repo/packages/loopy/src"
    ok "R12 the checkout holding the agent's directory is reported, encoded" "$repo" \
        "$(hook "{\"hook_event_name\":\"PostToolUse\",\"cwd\":\"$repo/packages/loopy/src\",\"tool_name\":\"Bash\"}" block:test pwd)"
fi

# resumes SID: Rex's record for the block resumes SID.
resumes() { printf '{"records":[{"program":"claude","chosen":true,"command":["claude","--resume","%s","--effort","high"]}]}' "$1" > "$SANDBOX/records.json"; }
# names BLOCK [SID]: the session the block's file names, after waiting up to
# 6 s for its writer, or for it to name SID.
names() {
    local f="$PANES/${1//:/_}.json" i
    for i in $(seq 30); do
        [ -s "$f" ] && { [ -z "${2:-}" ] || [ "$(jq -r .sid "$f")" = "$2" ]; } && break
        sleep 0.2
    done
    jq -r .sid "$f" 2>/dev/null
}

CASE=R15; if want; then
    resumes sid-a
    hook '{"hook_event_name":"SessionStart","session_id":"sid-a","cwd":"/w/main"}' block:r15 >/dev/null
    names block:r15 >/dev/null
    ok "R15 the session Rex resumes in the block is recorded" '{"kind":"claude","sid":"sid-a"}' \
        "$(cat "$PANES/block_r15.json" 2>/dev/null)"
fi

CASE=R16; if want; then
    resumes sid-a
    hook '{"hook_event_name":"SessionStart","session_id":"sid-a","cwd":"/w/main"}' block:r16 >/dev/null
    names block:r16 >/dev/null
    # The child's writer asks Rex for the block's records up to ten times and
    # writes on the first that names its session. A second ask means the
    # first named it not, and every later answer is the same.
    n=$(grep -c 'block:r16' "$SANDBOX/rex-calls" 2>/dev/null)
    hook '{"hook_event_name":"SessionStart","session_id":"sid-child","cwd":"/w/main"}' block:r16 >/dev/null
    for _ in $(seq 60); do [ "$(grep -c 'block:r16' "$SANDBOX/rex-calls" 2>/dev/null)" -ge $((n + 2)) ] && break; sleep 0.1; done
    ok "R16 a claude -p in the pane's tool shell takes nothing" "sid-a" "$(jq -r .sid "$PANES/block_r16.json" 2>/dev/null)"
fi

CASE=R17; if want; then
    resumes sid-a
    hook '{"hook_event_name":"SessionStart","session_id":"sid-a","cwd":"/w/main"}' block:r17 >/dev/null
    names block:r17 >/dev/null
    resumes sid-b
    hook '{"hook_event_name":"UserPromptSubmit","session_id":"sid-b","cwd":"/w/main","prompt":"hi"}' block:r17 >/dev/null
    ok "R17 a prompt in a session the file does not name records it" "sid-b" "$(names block:r17 sid-b)"
fi

echo "rex-agent: $PASS passed, $FAIL failed${FAILED:+ —$FAILED}"
[ "$FAIL" -eq 0 ]
