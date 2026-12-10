#!/usr/bin/env bash
# fseventsd gets SIGTERM, then SIGKILL, only over the limit and outside the hold window; units parse right; install writes the identical root copy and a loadable plist.
# covers: scripts/.local/bin/fseventsd-watchdog
#
# Usage: bash test-fseventsd-watchdog.sh [W1 W3 ...]
#
# ISOLATION. FSEVENTSD_WATCHDOG_TEST_ROOT points every path the script writes
# into the sandbox and puts stub pgrep, top, kill, sleep and launchctl first
# on PATH. The stub kill answers only for the stub's own pid, so a signal
# can never reach a real process. There is no "real fseventsd untouched"
# case: run as the owner the suite could not signal root's fseventsd or
# write root's /Library/Logs/fseventsd-watchdog anyway, and the live daemon
# rewrites its samples there every 5 minutes, so such a check flips with no
# leak. Run from anywhere: the suite cds into its sandbox first.

set -uo pipefail

# FSEVENTSD_WATCHDOG_BIN grades another build (a negative control).
BIN="${FSEVENTSD_WATCHDOG_BIN:-$(cd "$(dirname "$0")/../../../bin" && pwd)/fseventsd-watchdog}"
PASS=0; FAIL=0; FAILED=""

SANDBOX=$(mktemp -d "${TMPDIR:-/tmp}/fsw-test.XXXXXX")
SANDBOX=$(cd "$SANDBOX" && pwd -P)
cd "$SANDBOX" || exit 1
cleanup() {
    [ -n "${KEEP:-}" ] && { echo "kept $SANDBOX"; return; }
    case "$SANDBOX" in */fsw-test.*) rm -rf "$SANDBOX" ;; esac
}
trap cleanup EXIT

ok() {  # ok <name> <expected> <actual>
    if [ "$2" = "$3" ]; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$1" "$2" "$3"; fi
}
has() {  # has <name> <needle> <haystack>
    case "$3" in *"$2"*) PASS=$((PASS+1)) ;;
    *) FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    missing: %s\n    in:      %s\n' "$1" "$2" "$3" ;; esac
}
want() { [ $# -eq 0 ] || [[ " $* " == *" $CASE "* ]]; }

# The stubs read and write $STUB_STATE: pid (the running fseventsd, empty for
# none), mem (top's MEM value), mode (what a signal does: term exits on TERM,
# ignore exits only on KILL, stuck survives both), and calls (every call).
write_stubs() {
    local b="$1/bin"; mkdir -p "$b"
    cat > "$b/pgrep" <<'EOF'
#!/bin/bash
echo "pgrep $*" >> "$STUB_STATE/calls"
[ "$*" = "-x fseventsd" ] || exit 1
p=$(cat "$STUB_STATE/pid" 2>/dev/null); [ -n "$p" ] || exit 1; echo "$p"
EOF
    cat > "$b/top" <<'EOF'
#!/bin/bash
echo "top $*" >> "$STUB_STATE/calls"
printf 'MEM   \n%s  \n' "$(cat "$STUB_STATE/mem")"
EOF
    cat > "$b/kill" <<'EOF'
#!/bin/bash
echo "kill $*" >> "$STUB_STATE/calls"
cur=$(cat "$STUB_STATE/pid" 2>/dev/null)
[ -n "$cur" ] && [ "$2" = "$cur" ] || exit 1
mode=$(cat "$STUB_STATE/mode")
respawn() { echo $((cur + 1000)) > "$STUB_STATE/pid"; }
case "$1" in
    -0) exit 0 ;;
    -TERM) [ "$mode" = term ] && respawn ;;
    -KILL) [ "$mode" != stuck ] && respawn ;;
esac
exit 0
EOF
    printf '#!/bin/bash\necho "sleep $*" >> "$STUB_STATE/calls"\n' > "$b/sleep"
    printf '#!/bin/bash\necho "launchctl $*" >> "$STUB_STATE/calls"\n' > "$b/launchctl"
    chmod +x "$b"/*
}

fresh() {  # fresh <pid> <mem> <mode>: a new sandbox root and stub state
    ROOT="$SANDBOX/$CASE/root"; export STUB_STATE="$SANDBOX/$CASE/state"
    rm -rf "$SANDBOX/$CASE"; mkdir -p "$ROOT" "$STUB_STATE"
    write_stubs "$ROOT"
    printf '%s' "$1" > "$STUB_STATE/pid"; printf '%s' "$2" > "$STUB_STATE/mem"; printf '%s' "$3" > "$STUB_STATE/mode"
    : > "$STUB_STATE/calls"
    LOGS="$ROOT/Library/Logs/fseventsd-watchdog"
}
run() { FSEVENTSD_WATCHDOG_TEST_ROOT="$ROOT" zsh "$BIN" "$@"; }
kills() { grep '^kill -[A-Z]' "$STUB_STATE/calls" | tr '\n' ';'; }
events() { cat "$LOGS/events.log" 2>/dev/null; }
samples_mb() { cut -f3 "$LOGS/samples.tsv" 2>/dev/null | tr '\n' ' '; }

CASE=W1; if want "$@"; then
    fresh 100 48M term; run check; rc=$?
    ok W1-exit 0 "$rc"
    ok W1-no-signal "" "$(kills)"
    ok W1-sample "48 " "$(samples_mb)"
    ok W1-no-event "" "$(events)"
fi

CASE=W2; if want "$@"; then
    fresh 100 2.5G term; run check; rc=$?
    ok W2-exit 0 "$rc"
    ok W2-term-only "kill -TERM 100;" "$(kills)"
    has W2-event-restarted "restarted" "$(events)"
    has W2-event-new-pid "new pid 1100" "$(events)"
    [ -s "$LOGS/last-restart" ]; ok W2-last-restart 0 $?
fi

CASE=W3; if want "$@"; then
    fresh 100 37G ignore; run check; rc=$?
    ok W3-exit 0 "$rc"
    ok W3-term-then-kill "kill -TERM 100;kill -KILL 100;" "$(kills)"
    ok W3-waited-30 30 "$(grep -c '^sleep 1' "$STUB_STATE/calls" | awk '{print ($1 >= 30 && $1 <= 32) ? 30 : $1}')"
fi

CASE=W5; if want "$@"; then
    fresh 100 3G term; mkdir -p "$LOGS"; echo $(( $(date +%s) - 600 )) > "$LOGS/last-restart"
    run check; rc=$?
    ok W5-exit 0 "$rc"
    ok W5-no-signal "" "$(kills)"
fi

CASE=W6; if want "$@"; then
    fresh 100 3G term; mkdir -p "$LOGS"; echo $(( $(date +%s) - 7200 )) > "$LOGS/last-restart"
    run check
    ok W6-restarts "kill -TERM 100;" "$(kills)"
fi

CASE=W7; if want "$@"; then
    got=""
    for v in 6512K 48M 37G 10G+ 1.5G 1024B; do
        fresh 100 "$v" term; run check; got="$got$(samples_mb)"
    done
    ok W7-units "6 48 37888 10240 1536 0 " "$got"
    fresh 100 garbage term; run check; rc=$?
    ok W7-unreadable-exit 0 "$rc"
    ok W7-unreadable-no-sample "" "$(samples_mb)"
    ok W7-unreadable-no-signal "" "$(kills)"
fi

CASE=W10; if want "$@"; then
    fresh 100 48M term
    out=$(run install); rc=$?
    ok W10-exit 0 "$rc"
    cmp -s "$BIN" "$ROOT/usr/local/libexec/fseventsd-watchdog"; ok W10-copy-identical 0 $?
    P="$ROOT/Library/LaunchDaemons/com.qiushi.fseventsd-watchdog.plist"
    plutil -lint "$P" >/dev/null; ok W10-plist-valid 0 $?
    ok W10-plist-program /usr/local/libexec/fseventsd-watchdog "$(plutil -extract ProgramArguments.0 raw "$P")"
    has W10-bootstrap "launchctl bootstrap system $P" "$(cat "$STUB_STATE/calls")"
    has W10-status-current "installed and current" "$(run status)"
    echo "# edited" >> "$ROOT/usr/local/libexec/fseventsd-watchdog"
    has W10-status-differs "differs" "$(run status)"
fi

printf '%d passed, %d failed%s\n' "$PASS" "$FAIL" "${FAILED:+ ($FAILED )}"
[ "$FAIL" -eq 0 ]
