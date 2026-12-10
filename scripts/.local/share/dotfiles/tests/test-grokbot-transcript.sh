#!/usr/bin/env bash
# The archive keeps every entry past the app's window under concurrent archivers; grokbot.zsh logs only the app's shells, each command's status, whole lines.
# covers: scripts/.local/bin/grokbot-transcript zsh/.config/zsh/grokbot.zsh
#
# Usage: bash test-grokbot-transcript.sh [G2 G4 ...]
#
# ISOLATION. GROKBOT_DATA_DIR, GROKBOT_ARCHIVE_DIR and DRIVE_STATE_DIR point
# into a sandbox (no drive batch there, so no `drive` runs); G6 asserts nothing
# reached the real archive directory, by name rather than by a hash of it,
# since the live app's shells append to its command log at any time.

set -uo pipefail

TOOL="$(cd "$(dirname "$0")/../../../bin" && pwd)/grokbot-transcript"
MODULE="$(cd "$(dirname "$0")/../../../../../zsh/.config/zsh" && pwd)/grokbot.zsh"
PASS=0; FAIL=0; FAILED=""
SANDBOX=$(mktemp -d /tmp/grokbot-test.XXXXXX)
export GROKBOT_DATA_DIR="$SANDBOX/data" GROKBOT_ARCHIVE_DIR="$SANDBOX/archive" DRIVE_STATE_DIR="$SANDBOX/drive"
REAL="$HOME/.local/state/grokbot"
# A run from one of the app's own shells must not hand its request or its
# logged command's id to the shells under test.
unset CURSOR_AGENT CURSOR_REQUEST_ID CURSOR_CONVERSATION_ID _GROKBOT_HOST_CMD
cleanup() { [ -n "${KEEP:-}" ] && { echo "kept $SANDBOX"; return; }; rm -rf "${SANDBOX:-}"; }
trap cleanup EXIT

ok() {  # ok <name> <expected> <actual>
    if [ "$2" = "$3" ]; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$1" "$2" "$3"; fi
}

want() { [ ${#ONLY[@]} -eq 0 ] && return 0; case " ${ONLY[*]} " in *" $CASE "*) return 0;; esac; return 1; }
ONLY=("$@")

# blob KEY JSON: the app's store, one file per key, named by the key in base32.
blob() {
    local dir="$GROKBOT_DATA_DIR/sand-client-persistence" name
    mkdir -p "$dir"
    name=$(printf '%s' "$1" | /usr/bin/python3 -c 'import base64,sys; print(base64.b32encode(sys.stdin.buffer.read()).decode().rstrip("=").lower())')
    printf '%s' "$2" > "$dir/$name.blob"
}

# window SEQ:TEXT…: the bot's local window holds these entries.
window() {
    local entries="" e
    for e in "$@"; do
        entries+="${entries:+,}{\"seq\":${e%%:*},\"timestampMs\":$((1761100000000 + ${e%%:*} * 60000)),\"role\":\"assistant\",\"text\":\"${e#*:}\"}"
    done
    blob "u1.transcript.replicas.bot1" "{\"value\":{\"entries\":[$entries]}}"
}

blob "u1.roster.last-roster" '{"value":{"rows":[{"id":"bot1","name":"Session Driver"}]}}'
archived() { cut -d, -f1 "$GROKBOT_ARCHIVE_DIR/bot1.jsonl" 2>/dev/null | tr -dc '0-9\n' | tr '\n' ' ' | sed 's/ $//'; }
text_of() { /usr/bin/python3 -c 'import json,sys; [print(e["text"]) for e in map(json.loads, open(sys.argv[1])) if e["seq"] == int(sys.argv[2])]' "$GROKBOT_ARCHIVE_DIR/bot1.jsonl" "$1"; }

CASE=G2; if want; then
    window 1:a 2:b 3:c
    "$TOOL" "Session Driver" --archive >/dev/null 2>&1
    window 3:c-edited 4:d 5:e
    "$TOOL" "Session Driver" --archive >/dev/null 2>&1
    ok "G2 merged by seq" "1 2 3 4 5" "$(archived)"
    ok "G2 the window's copy wins" "c-edited" "$(text_of 3)"
fi

CASE=G4; if want; then
    window 9:i 10:j
    ok "G4 reads merge the archive and the window" "1 2 3 4 5 9 10" \
        "$("$TOOL" "Session Driver" --jsonl | /usr/bin/python3 -c 'import json,sys; print(" ".join(str(json.loads(l)["seq"]) for l in sys.stdin))')"
fi

CASE=G5; if want; then
    window 11:k
    mkdir -p "$GROKBOT_ARCHIVE_DIR"
    # Hold the archive's lock, start an archiver, move the window on, let go:
    # the archiver must read the window it finds once the lock is its own.
    /usr/bin/python3 -c '
import fcntl, os, sys, time
f = open(sys.argv[1], "w"); fcntl.flock(f, fcntl.LOCK_EX)
open(sys.argv[2], "w").close()
end = time.time() + 10
while not os.path.exists(sys.argv[3]) and time.time() < end: time.sleep(0.02)' \
        "$GROKBOT_ARCHIVE_DIR/.bot1.lock" "$SANDBOX/locked" "$SANDBOX/release" &
    holder=$!
    while [ ! -e "$SANDBOX/locked" ]; do sleep 0.05; done
    "$TOOL" "Session Driver" --archive >/dev/null 2>&1 &
    archiver=$!
    sleep 0.5
    window 11:k 12:l
    : > "$SANDBOX/release"
    wait "$holder" "$archiver"
    ok "G5 an archiver waiting on the lock reads the window after it" "12" "$(archived | awk '{print $NF}')"
fi

# turn_window: a request rq1 (you, then the bot), then a later message of rq3,
# at seq 20, 21 and 23, minutes apart from 10:00 on 2025-10-22 UTC.
turn_window() {
    blob "u1.transcript.replicas.bot1" '{"value":{"entries":[
 {"seq":20,"timestampMs":1761127200000,"kind":"message","role":"user","content":"check the disk","requestId":"rq1"},
 {"seq":21,"timestampMs":1761127260000,"kind":"send-message","message":{"type":"text","content":"disk is fine"},"requestId":"rq1"},
 {"seq":23,"timestampMs":1761127500000,"kind":"send-message","message":{"type":"text","content":"later"},"requestId":"rq3"}]}}'
}

CASE=G7; if want; then
    mkdir -p "$SANDBOX/zdot"
    printf 'source %q\n' "$MODULE" > "$SANDBOX/zdot/.zshenv"
    log="$GROKBOT_ARCHIVE_DIR/host-commands.jsonl"
    rm -f "$log"
    ZDOTDIR="$SANDBOX/zdot" CURSOR_AGENT=1 CURSOR_REQUEST_ID=rq1 /bin/zsh -c 'ls /nonexistent-g7' 2>/dev/null
    ok "G7 the shell keeps the command's status" "1" "$?"
    ZDOTDIR="$SANDBOX/zdot" CURSOR_AGENT=1 CURSOR_REQUEST_ID=rq1 /bin/zsh -c 'zsh -c "true"; echo "a\"b"' >/dev/null
    # Not the app's shell: a request id alone, without CURSOR_AGENT.
    ZDOTDIR="$SANDBOX/zdot" CURSOR_REQUEST_ID=rq1 /bin/zsh -c 'true'
    ZDOTDIR="$SANDBOX/zdot" CURSOR_AGENT=1 CURSOR_REQUEST_ID=other /bin/zsh -c 'echo elsewhere' >/dev/null
    ok "G7 one start and one end per logged command, none for the nested or plain shell" \
        "start rq1 ls /nonexistent-g7|end 1|start rq1 zsh -c \"true\"; echo \"a\\\"b\"|end 0|start other echo elsewhere|end 0" \
        "$(/usr/bin/python3 -c '
import json, sys
out = []
for l in open(sys.argv[1]):
    r = json.loads(l)
    out.append(" ".join(["start", r["request_id"], r["cmd"]]) if r["t"] == "start" else "end %d" % r["status"])
print("|".join(out))' "$log")"
fi

CASE=G8; if want; then
    turn_window
    # The logged commands' times: G7's real ones lie years after this window,
    # so shift them to 10:00:30 on its day.
    /usr/bin/python3 -c '
import json, sys
p = sys.argv[1]; rows = [json.loads(l) for l in open(p)]
base = rows[0]["at_ms"]
for r in rows: r["at_ms"] = 1761127230000 + (r["at_ms"] - base)
open(p, "w").write("".join(json.dumps(r) + "\n" for r in rows))' "$GROKBOT_ARCHIVE_DIR/host-commands.jsonl"
    out=$("$TOOL" "Session Driver" --since seq:20 --tz UTC 2>/dev/null)
    at() { printf '%s\n' "$out" | grep -n -m1 -e "$1" | cut -d: -f1; }
    head=$(at '── turn rq1'); cmd=$(at '\$ .*ls /nonexistent-g7'); reply=$(at 'bot: disk is fine')
    ok "G8 a command sits in its turn, before the reply" "yes" \
        "$([ -n "$head" ] && [ -n "$cmd" ] && [ -n "$reply" ] && [ "$head" -lt "$cmd" ] && [ "$cmd" -lt "$reply" ] && echo yes || echo "no: turn ${head:-?}, command ${cmd:-?}, reply ${reply:-?}")"
fi

# The app's wrapper in miniature: the command arrives NUL-terminated on
# descriptor 5 and becomes $1, the state on descriptor 3 (every function and
# export of the shell before) is restored over this shell's, $1 runs, and this
# shell's state leaves on descriptor 4 for the next.
WRAPPER='IFS= builtin read -r -d "" __cursor_command <&5; exec 5<&-; builtin set -- "$__cursor_command"; builtin unset __cursor_command; builtin eval "$(command cat <&3)"; builtin eval "$1" 3<&- 4>&- </dev/null; rc=$?; { builtin typeset -f; builtin typeset -xp | command grep "^export _GROKBOT"; } >&4; builtin exit $rc'
# app_run REQUEST COMMAND: one command as the app runs it, in the chain $SANDBOX/state carries.
app_run() {
    printf '%s\0' "$2" > "$SANDBOX/cmd"
    ZDOTDIR="$SANDBOX/zdot" CURSOR_AGENT=1 CURSOR_REQUEST_ID="$1" /bin/zsh -c "$WRAPPER" \
        5<"$SANDBOX/cmd" 3<"$SANDBOX/state" 4>"$SANDBOX/state.next" >/dev/null 2>&1
    local rc=$?
    mv "$SANDBOX/state.next" "$SANDBOX/state"
    return $rc
}
# log_lines FILE: each line as "start REQUEST [wrapped] CMD" or "end STATUS
# CMD", an end marked ≠ when its id is not that of the start before it.
log_lines() {
    /usr/bin/python3 -c '
import json, sys
out, last = [], None
for l in open(sys.argv[1]):
    r = json.loads(l)
    if r["t"] == "start":
        last = r["id"]
        out.append(" ".join(["start", r["request_id"]] + (["wrapped"] if r.get("wrapped") else []) + [r["cmd"]]).rstrip())
    else:
        out.append(("end" if r["id"] == last else "end≠") + " %d %s" % (r["status"], r.get("cmd", "")))
print("|".join(out))' "$1"
}

CASE=G11; if want; then
    mkdir -p "$SANDBOX/zdot"
    printf 'source %q\n' "$MODULE" > "$SANDBOX/zdot/.zshenv"
    log="$GROKBOT_ARCHIVE_DIR/host-commands.jsonl"
    rm -f "$log"
    # The shell before this chain ran an older grokbot.zsh: its functions and
    # its id come back.
    printf '%s\n' \
        '_grokbot_host_line () { print -r -- stale >> "$GROKBOT_ARCHIVE_DIR/host-commands.jsonl" }' \
        '_grokbot_host_log () { print -r -- stale >> "$GROKBOT_ARCHIVE_DIR/host-commands.jsonl" }' \
        'export _GROKBOT_HOST_CMD=an-older-shell' > "$SANDBOX/state"
    app_run rq3 'echo one'
    app_run rq3 'ls /nonexistent-g11'
    ok "G11 the app's shell keeps the command's status" "1" "$?"
    app_run rq3 'zsh -c "true"; echo "a\"b"; (exit 7)'
    ok "G11 each command on its own end line, with its own status, under its own id" \
        "start rq3 wrapped|end 0 echo one|start rq3 wrapped|end 1 ls /nonexistent-g11|start rq3 wrapped|end 7 zsh -c \"true\"; echo \"a\\\"b\"; (exit 7)" \
        "$(log_lines "$log")"
    # Twelve shells at once, each line longer than one flush of print's buffer.
    long=$(printf 'x%.0s' $(seq 1 12000))
    for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
        ZDOTDIR="$SANDBOX/zdot" CURSOR_AGENT=1 CURSOR_REQUEST_ID=burst /bin/zsh -c ": $i $long" &
    done
    wait
    ok "G11 twelve shells' long lines, none interleaved" "30 lines, 0 unreadable" \
        "$(/usr/bin/python3 -c '
import json, sys
n = bad = 0
for l in open(sys.argv[1]):
    n += 1
    try: json.loads(l)
    except ValueError: bad += 1
print("%d lines, %d unreadable" % (n, bad))' "$log")"
fi

CASE=G12; if want; then
    turn_window
    log="$GROKBOT_ARCHIVE_DIR/host-commands.jsonl"
    # A wrapped command: its start line has no command, its end line carries it.
    printf '%s\n' \
        '{"t":"start","id":"n1","at_ms":1761127410000,"request_id":"rq3","conversation_id":"","cwd":"/tmp","cmd":"","wrapped":true}' \
        '{"t":"end","id":"n1","at_ms":1761127412000,"status":3,"cmd":"drive status --quick"}' > "$log"
    line=$("$TOOL" "Session Driver" --since seq:20 --tz UTC 2>/dev/null | grep '^  \$ ')
    ok "G12 a wrapped command shows from its end line, with its status" "yes yes" \
        "$(case $line in *'drive status --quick'*) echo yes ;; *) echo no ;; esac) $(case $line in *'exit 3'*) echo yes ;; *) echo no ;; esac)"
fi

CASE=G6; if want; then
    ok "G6 no sandbox bot's archive reached the real directory" "no" "$([ -e "$REAL/bot1.jsonl" ] && echo yes || echo no)"
    ok "G6 no sandbox command reached the real command log" "0" \
        "$(/usr/bin/python3 -c '
import json, sys
n = 0
try:
    for l in open(sys.argv[1]):
        try: n += json.loads(l).get("request_id") in ("rq1", "rq3", "other", "burst")
        except ValueError: pass
except FileNotFoundError: pass
print(n)' "$REAL/host-commands.jsonl")"
fi

echo "grokbot-transcript: $PASS passed, $FAIL failed${FAILED:+ —$FAILED}"
[ "$FAIL" -eq 0 ]
