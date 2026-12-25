#!/usr/bin/env zsh
# After a compaction only the session driving a live batch is told to read its documents again, and a failed lookup is said aloud.
# covers: claude/.claude/hooks/driver-compacted.py claude/.claude/settings.json
#
# Drives the WORKING-TREE hook with synthetic SessionStart payloads on stdin.
#
# ISOLATION. The hook runs under `env -i` with HOME inside this suite's sandbox,
# where ~/.local/bin/drive is a stub that knows one driver and logs its
# arguments, so the real drive and its batches are never read.

emulate -L zsh
setopt pipe_fail no_unset

DOT="${0:A:h:h:h:h:h}"
HOOK="$DOT/claude/.claude/hooks/driver-compacted.py"
PY=${commands[python3]}
typeset -i PASS=0 FAIL=0 CODE=0
typeset OUT="" ERR=""
[[ -x "$HOOK" ]] || { print -u2 "driver-compacted.test: no executable hook at $HOOK"; exit 1 }

SBX=$(mktemp -d "${TMPDIR:-/tmp}/driver-compacted.XXXXXX") || exit 1
SBX=${SBX:A}
cleanup() {
  [[ -n "$SBX" && "$SBX" == /* && ( "$SBX" == /private/var/folders/* || "$SBX" == /private/tmp/* ) ]] \
    && rm -rf -- "$SBX"
}
trap cleanup EXIT
cd "$SBX" || exit 1
H="$SBX/home"; mkdir -p "$H/.local/bin"

pass() { (( PASS++ )) || true; print -r -- "PASS $1" }
fail() { (( FAIL++ )) || true; print -r -- "FAIL $1"; print -r -- "    exit $CODE out: $OUT err: $ERR" }

# drive_is <body>: the stub's answer to `batch current --session ID` ($4).
drive_is() {
  print -r -- "#!/bin/sh
echo \"\$*\" >> '$SBX/drive.args'
$1" > "$H/.local/bin/drive"; chmod +x "$H/.local/bin/drive"
}
started() {  # started <session id> <source>
  CODE=0
  OUT=$(jq -cn --arg s "$1" --arg w "$2" '{hook_event_name:"SessionStart",session_id:$s,source:$w,cwd:"/x"}' \
    | env -i HOME="$H" PATH=/usr/bin:/bin REX_BLOCK=block:driver "$PY" "$HOOK" 2>"$SBX/err") || CODE=$?
  ERR=$(<"$SBX/err")
}
silent() { (( CODE == 0 )) && [[ -z "$OUT$ERR" ]] }
unsure() { (( CODE == 1 )) && [[ -z "$OUT" && "$ERR" == driver-compacted:* && "$ERR" != *$'\n'* ]] }

drive_is '[ "$1 $2 $3" = "batch current --session" ] || exit 2
[ "$4" = driver-1 ] && echo night-batch; exit 0'

started driver-1 compact
if (( CODE == 0 )) && [[ -z "$ERR" ]] && print -r -- "$OUT" | jq -e '.hookSpecificOutput
    | .hookEventName == "SessionStart"
      and (.additionalContext | contains("night-batch") and contains("PLANLAB.md") and contains("session-pipeline.md"))
      and (.additionalContext | length < 10000)' >/dev/null
then pass "D1 the driver is told which batch it drives and what to read"; else fail "D1 driver"; fi

started worker-1 compact
silent && pass "D2 any other session hears nothing, even in the driver's pane" || fail "D2 other session"

: > "$SBX/drive.args"
for s in startup resume clear fork; do
  started driver-1 $s
  silent || { fail "D3 $s"; continue }
done
[[ ! -s "$SBX/drive.args" ]] && pass "D3 a start that is no compaction asks nothing" || fail "D3 asked drive"

drive_is 'echo "drive: error: unknown flag --session" >&2; exit 2'
started driver-1 compact
unsure && pass "D4 a drive too old to answer is said aloud, to the user only" || fail "D4 old drive"

rm -f "$H/.local/bin/drive"
started driver-1 compact
unsure && pass "D5 so is a missing drive" || fail "D5 missing drive"

if jq -e '[.hooks.SessionStart[] | select(.matcher == "compact") | .hooks[].command | select(endswith("/driver-compacted.py"))] | length == 1' \
    "$DOT/claude/.claude/settings.json" >/dev/null
then pass "D6 settings.json runs it on a compaction alone"; else fail "D6 wiring"; fi

print -- "----"
print -- "$PASS passed, $FAIL failed"
(( FAIL == 0 ))
