#!/usr/bin/env bash
# After two real server restarts the steps sidecar comes back by its trusted command and closes when its agent is gone; concurrent shells start one rexd.
# covers: rex/.config/rex/* rex/.local/bin/rex-steps rex/.local/bin/rexd rex/.local/bin/rex
#
# Usage: bash test-rex-restore.sh [S1 R10 R11]
#
# ISOLATION. A scratch Rex server of the build the app bundles, under a short
# temporary HOME, with REX_* stripped so no call reaches the live server. One
# thing escapes: a pane Rex restores starts through login(1), which resets
# HOME, so its first shell reads the real ~/.zshrc, with REX_SERVER naming the
# scratch server; the sidecar Rex runs there loads the lab's Lua from beside
# its script, the working tree's. R11 asserts the live server is untouched.

set -uo pipefail
unset REX_SERVER REX_SESSION REX_BLOCK REX_BIN_DIR XDG_STATE_HOME XDG_CONFIG_HOME NO_COLOR FORCE_COLOR SSH_CONNECTION
unset CLAUDECODE CLAUDE_CODE_ENTRYPOINT CLAUDE_CODE_CHILD_SESSION CLAUDE_PID CLAUDE_CONFIG_DIR OSC7577_TOKEN
export TERM=xterm-256color

BIN="$(cd "$(dirname "$0")/../../../../../rex/.local/bin" && pwd)"
TREE="$(cd "$BIN/../.." && pwd)"
REAL_HOME=$HOME
PASS=0; FAIL=0; FAILED=""

live_server() { HOME=$REAL_HOME "$BIN/rex" --autostart=false server status 2>/dev/null | grep -E '^(pid|instance):' | tr '\n' ' '; }
LIVE_BEFORE=$(live_server)

SB=$(mktemp -d /tmp/rr.XXXXXX)
case "$SB" in /tmp/rr.?*) ;; *) echo "bad sandbox $SB"; exit 1;; esac
export HOME=$SB SHELL=/bin/zsh
export PATH="$SB/.local/bin:$PATH"
mkdir -p "$SB/.config/rex" "$SB/.local/bin"
for f in init.lua lua scripts; do ln -s "$TREE/.config/rex/$f" "$SB/.config/rex/$f"; done
for t in rex rex-steps; do ln -s "$BIN/$t" "$SB/.local/bin/$t"; done
cd "$SB" || exit 1

# A check on rex's output reads all of it (grep without -q): under pipefail,
# `rex … | grep -q` is false whenever grep stops reading before rex is done
# writing, as rex then dies of SIGPIPE. That made in_sandbox false in about
# one call of seven, so cleanup skipped its stop and left the scratch server
# running, and a restart in S1 restarted nothing.
in_sandbox() { "$BIN/rex" --autostart=false server status 2>/dev/null | grep "^endpoint: .*${SB#/}" >/dev/null; }
# stop_server: stop the scratch server and wait for its process to exit, so
# its save on the way out is done before the next server restores it.
stop_server() {
    local pid i
    in_sandbox || return 0
    pid=$("$BIN/rex" --autostart=false server status 2>/dev/null | sed -n 's/^pid: *//p')
    "$BIN/rex" --autostart=false server stop >/dev/null 2>&1
    for i in $(seq 50); do kill -0 "$pid" 2>/dev/null || break; sleep 0.1; done
    return 0
}
start_server() {
    ( "$BIN/rex" server run --log-format text >>"$SB/server.log" 2>&1 & )
    local i; for i in $(seq 40); do in_sandbox && return 0; sleep 0.25; done
    echo "the scratch server did not start"; exit 1
}
cleanup() {
    stop_server
    [ -n "${KEEP:-}" ] && { echo "kept $SB"; return; }
    case "$SB" in /tmp/rr.?*) command rm -rf "$SB";; esac
}
trap cleanup EXIT

ok() {  # ok <name> <expected> <actual>
    if [ "$2" = "$3" ]; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$1" "$2" "$3"; fi
}
want() { [ ${#ONLY[@]} -eq 0 ] && return 0; case " ${ONLY[*]} " in *" $CASE "*) return 0;; esac; return 1; }
ONLY=("$@")
rx() { "$BIN/rex" --autostart=false "$@" 2>/dev/null; }
until_true() {  # until_true SECONDS COMMAND...
    local end=$(( $(date +%s) + $1 )); shift
    until "$@"; do [ "$(date +%s)" -ge "$end" ] && return 1; sleep 0.25; done
}
drop() { rx block close -s "$SID" "$1" >/dev/null; }

start_server
SID=$(rx new probe --json --shell none -c "$SB" -- /bin/sleep 3000 | jq -r .session_id)

CASE=S1; if want; then
    # An agent pane, and its sidecar opened as the steps_sidecar action does.
    A=$(rx run -s "$SID" --focus=false --keep-open --shell none --label agent-s1 --json -c "$SB" -- /bin/sleep 3000 | jq -r '.block_ids[0]')
    REX_BLOCK=$A "$BIN/rex-steps" "$A"
    sidecar() { rx block ls -s "$SID" --json | jq -r --arg l "steps·${A: -6}" '.blocks[] | select(.label == $l) | .block_id'; }
    until_true 5 test -n "$(sidecar)"; G=$(sidecar)
    rule() { rx block call -s "$SID" -b "$G" program_resume_records | jq -r '.records[] | select(.chosen) | "\(.trusted) \(.rule)"'; }
    until_true 8 test "$(rule)" = "true steps-sidecar"
    ok "S1 the sidecar reports a command its rule trusts" "true steps-sidecar" "$(rule)"
    drawn() { rx capture -s "$SID" -b "$G" | grep "steps · agent-s1" >/dev/null; }
    running() { [ "$(rx block call -s "$SID" -b "$G" process | jq -r .foreground.name)" = rex ] && drawn; }
    # A resumed sidecar that reports again within the second of the report it
    # was resumed from (reported_at is whole seconds) reads to the next server
    # as never having started: it starts a shell in its place (server.log:
    # "not resuming saved program ... reason=already_tried"). So a restart
    # waits for the clock to pass the last report's second.
    reported() { rx block call -s "$SID" -b "$G" program_resume_records | jq -r '.records[] | select(.chosen) | .reported_at'; }
    past_report() { [[ "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$(reported)" ]]; }
    for n in 1 2; do
        until_true 3 past_report
        stop_server; start_server
        until_true 20 running
        ok "S1 after restart $n the sidecar runs again in its pane, beside its agent" "rex yes" \
            "$(rx block call -s "$SID" -b "$G" process | jq -r .foreground.name) $(drawn && echo yes || echo no)"
        drawn || rx capture -s "$SID" -b "$G" | grep -v '^[[:space:]]*$' | tail -6 | sed 's/^/    | /'
        until_true 8 test "$(rule)" = "true steps-sidecar"
    done
    # Its agent gone, the sidecar closes its pane, shell and all.
    drop "$A"
    until_true 8 test -z "$(sidecar)"
    ok "S1 with its agent gone the resumed sidecar closes its pane" "" "$(sidecar)"
fi

CASE=R10; if want; then
    ln -sf "$BIN/rexd" "$SB/.local/bin/rexd"
    "$BIN/rexd" stop >/dev/null 2>&1
    for _ in 1 2 3 4; do REX_SESSION= "$BIN/rexd" >/dev/null 2>&1 & done
    wait
    until_true 3 sh -c '"$1" status | grep -q "^rexd runs in"' _ "$BIN/rexd"
    ok "R10 four rexd starts at once leave one" "1" "$("$BIN/rexd" status | grep -c '^rexd runs in\|^session:')"
    "$BIN/rexd" stop >/dev/null 2>&1
fi

CASE=R11; if want; then
    ok "R11 the live server is untouched" "$LIVE_BEFORE" "$(live_server)"
fi

echo "rex-restore: $PASS passed, $FAIL failed${FAILED:+ ($FAILED )}"
[ "$FAIL" -eq 0 ]
