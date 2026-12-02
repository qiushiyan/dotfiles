#!/usr/bin/env bash
# test-rex-restore.sh — what comes back when a Rex server restarts, the
# capture tools read a long scrollback, and rexd starts once however many
# shells ask at the same moment.
#
# Usage: bash test-rex-restore.sh [S1 R8 R10 R11]
#
# What this pins: Rex brings Claude Code back itself (its claude rule, which
# test-rex-lab.sh L1 holds to keeping CLAUDE_CONFIG_DIR). The steps sidecar
# reports its own command, so after a real server restart it runs again in
# its pane, which keeps its block id, finds its agent by its label, and comes
# back after the next restart too; once its agent is gone it closes its pane,
# shell and all (S1). rex-export reads past the 1 MiB one
# control reply carries (R8); rexd starts once, also after a start that died
# (R10).
#
# ISOLATION. A scratch Rex server of the build the app bundles, under a short
# temporary HOME, with REX_* stripped so no call reaches the live server. One
# thing escapes: a pane Rex restores starts through login(1), which resets
# HOME, so its first shell reads the real ~/.zshrc, with REX_SERVER naming the
# scratch server; the sidecar Rex runs there loads the lab's Lua from beside
# its script, the working tree's. R11 asserts the live server and the real
# block records are untouched.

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
for t in rex rex-steps rex-export; do ln -s "$BIN/$t" "$SB/.local/bin/$t"; done
cd "$SB" || exit 1

in_sandbox() { "$BIN/rex" --autostart=false server status 2>/dev/null | grep -q "^endpoint: .*${SB#/}"; }
stop_server() { in_sandbox && "$BIN/rex" --autostart=false server stop >/dev/null 2>&1; sleep 1; }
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
    drawn() { rx capture -s "$SID" -b "$G" | grep -q "steps · agent-s1"; }
    running() { [ "$(rx block call -s "$SID" -b "$G" process | jq -r .foreground.name)" = rex ] && drawn; }
    for n in 1 2; do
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

CASE=R8; if want; then
    P=$(rx run -s "$SID" --focus=false --keep-open --shell none --json -- /usr/bin/python3 -c 'for i in range(40000): print("line %06d https://example.com/x/%d abcdefghijklmnopqrstuvwxyz0123456789" % (i, i))' | jq -r '.block_ids[0]')
    sleep 3
    env XDG_STATE_HOME="$SB/.local/state" "$BIN/rex-export" "$SID" "$P" > "$SB/export.out" 2> "$SB/export.err"
    page=$(cat "$SB/export.out")
    ok "R8 rex-export writes the whole coloured page" "yes yes" "$(grep -q 'line 039999' "$page" 2>/dev/null && echo yes || echo no) $(grep -q 'vt-palette\|<span\|<div' "$page" 2>/dev/null && echo yes || echo no)"
    drop "$P"
fi

CASE=R10; if want; then
    ln -sf "$BIN/rexd" "$SB/.local/bin/rexd"
    "$BIN/rexd" stop >/dev/null 2>&1
    for _ in 1 2 3 4; do REX_SESSION= "$BIN/rexd" >/dev/null 2>&1 & done
    wait; sleep 1
    ok "R10 four rexd starts at once leave one" "1" "$("$BIN/rexd" status | grep -c '^rexd runs in\|^session:')"
    "$BIN/rexd" stop >/dev/null 2>&1
    # What a start that died leaves: a lock its holder no longer holds.
    mkdir -p "$SB/.local/state/rex-lab"
    lockf -k "$SB/.local/state/rex-lab/rexd.lock" sleep 30 & holder=$!
    sleep 0.5; kill -9 $holder 2>/dev/null; wait $holder 2>/dev/null
    for _ in 1 2 3 4; do REX_SESSION= "$BIN/rexd" >/dev/null 2>&1 & done
    wait; sleep 1
    ok "R10 a start that died leaves no lock behind" "1" "$("$BIN/rexd" status | grep -c '^rexd runs in\|^session:')"
fi

CASE=R11; if want; then
    ok "R11 the live server is untouched" "$LIVE_BEFORE" "$(live_server)"
    ok "R11 no real record names a sandbox path" "0" "$(grep -l "$SB" "$REAL_HOME/.local/state/rex-lab/panes/"*.json 2>/dev/null | wc -l | tr -d ' ')"
fi

echo "rex-restore: $PASS passed, $FAIL failed${FAILED:+ ($FAILED )}"
[ "$FAIL" -eq 0 ]
