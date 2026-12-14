#!/usr/bin/env bash
# obq asks every manifest machine and returns one object; unreachable or silent machines warn with exit 0, engine failures exit 1.
# covers: claude/.claude/skills/obelisk/scripts/obq
#
# Usage: bash test-obq.sh [O1 O3 ...]     (run it from a scratch directory)
#
# ISOLATION. `obelisk` and `ssh` are stubs on a PATH that leaves out every
# directory holding the real engine, and HOME is a temporary directory holding
# the machine marker and a fixture twin manifest. The ssh stub runs
# the remote command under zsh, the login shell of both machines, with its own
# HOME, TMPDIR and engine stub, so "the other machine" is a sandbox directory.

set -uo pipefail

HERE=$(cd "$(dirname "$0")" && pwd -P)
OBQ=$HERE/../scripts/obq
PASS=0; FAIL=0; FAILED=""

SANDBOX=$(mktemp -d "${TMPDIR:-/tmp}/obq-test.XXXXXX")
SANDBOX=$(cd "$SANDBOX" && pwd -P)   # one spelling, so paths the stubs print compare equal
cleanup() {
    [ -n "${KEEP:-}" ] && { echo "kept $SANDBOX"; return; }
    case "$SANDBOX" in */obq-test.*) rm -rf "$SANDBOX" ;; esac
}
trap cleanup EXIT

ok() {  # ok <name> <expected> <actual>
    if [ "$2" = "$3" ]; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$1" "$2" "$3"; fi
}
want() { [ ${#ONLY[@]} -eq 0 ] && return 0; case " ${ONLY[*]} " in *" $CASE "*) return 0;; esac; return 1; }
ONLY=("$@")

JQ_DIR=$(dirname "$(command -v jq)")
mkdir -p "$SANDBOX/bin" "$SANDBOX/peerbin" "$SANDBOX/q"

# Engine stub for this machine: log the call, echo back what it was given.
cat > "$SANDBOX/bin/obelisk" <<'EOF'
#!/bin/sh
printf '%s\n' "$*" >> "$HERE_LOG"
case "${STUB_HERE:-ok}" in
  error) printf '{"error":"here boom","stack":"Error: here boom\\n    at x"}\n'; exit 1 ;;
  warnings)
    echo 'Warning: skipped claude artifact a: Prior Claude root identity cannot be verified' >&2
    echo 'Warning: incomplete codex source inventory' >&2
    echo 'Warning: skipped claude artifact b: Prior Claude root identity cannot be verified' >&2 ;;
esac
if [ "$1" = --query ]; then printf '{"where":"here","script":%s}\n' "$(jq -Rs . < "$2")"
else printf '{"where":"here","argv":%s}\n' "$(printf '%s\n' "$@" | jq -R . | jq -cs .)"; fi
EOF

# Engine stub for the other machine: also records where it ran and from which
# file, so a case can check the script arrived whole and the file is gone.
cat > "$SANDBOX/peerbin/obelisk" <<'EOF'
#!/bin/sh
printf '%s\tcwd=%s\n' "$*" "$PWD" >> "$THERE_LOG"
case "${STUB_THERE:-ok}" in
  error) printf '{"error":"there boom","stack":"Error: there boom\\n    at x"}\n'; exit 1 ;;
  empty) exit 0 ;;
esac
if [ "$1" = --query ]; then printf '{"where":"there","script":%s}\n' "$(jq -Rs . < "$2")"
else printf '{"where":"there","argv":%s}\n' "$(printf '%s\n' "$@" | jq -R . | jq -cs .)"; fi
EOF

# ssh stub: record the options and the alias, then be the other machine.
cat > "$SANDBOX/bin/ssh" <<'EOF'
#!/bin/sh
printf '%s\n' "$*" >> "$SSH_LOG"
alias=""
while [ $# -gt 0 ]; do
  case "$1" in -o) shift 2 ;; --) shift; break ;; *) alias=$1; shift ;; esac
done
printf '%s\n' "$alias" >> "$SSH_ALIAS_LOG"
case "${STUB_SSH:-ok}" in
  unreachable) printf 'ssh: connect to host %s port 22: Operation timed out\r\n' "$alias" >&2; exit 255 ;;
  hang) echo $$ > "$SSH_PID"; exec sleep 30 ;;
esac
unset ZDOTDIR
cd "$PEER_HOME" && HOME="$PEER_HOME" TMPDIR="$PEER_TMP" PATH="$PEER_BIN:$PATH" exec /bin/zsh -f -c "$1"
EOF
chmod +x "$SANDBOX/bin/obelisk" "$SANDBOX/peerbin/obelisk" "$SANDBOX/bin/ssh"

export PATH="$SANDBOX/bin:$JQ_DIR:/usr/bin:/bin"
export HERE_LOG="$SANDBOX/here.log" THERE_LOG="$SANDBOX/there.log"
export SSH_LOG="$SANDBOX/ssh.log" SSH_ALIAS_LOG="$SANDBOX/ssh-alias.log" SSH_PID="$SANDBOX/ssh.pid"
export PEER_HOME="$SANDBOX/peerhome" PEER_TMP="$SANDBOX/peertmp" PEER_BIN="$SANDBOX/peerbin"

# fresh [machine [extra-machine]]: a new HOME naming this machine (none when
# omitted) with a manifest of mac and mini, in twin's shape, plus the extra
# machine when given; empty logs, an empty other machine, default stub
# behaviour. Every other machine is the one sandbox the ssh stub enters.
fresh() {
    rm -rf "$SANDBOX/home" "$PEER_HOME" "$PEER_TMP" "$SANDBOX/tmp"
    mkdir -p "$SANDBOX/home/.config/twin" "$PEER_HOME" "$PEER_TMP" "$SANDBOX/tmp"
    export HOME="$SANDBOX/home" TMPDIR="$SANDBOX/tmp"
    {
        printf 'reconciles = "mac"\n\n[machines.mac]\nssh = "mac"\n\n'
        printf '[machines.mini]\nssh = "mini"\npackages = [\n  "claude", "zsh",\n]\n\n'
        [ -n "${2:-}" ] && printf '[machines.%s]\nssh = "%s"\n\n' "$2" "$2"
        printf '[dotfiles]\nrepo = "dotfiles"\n\n[repos.dotfiles]\npath = "~/dotfiles"\n'
    } > "$HOME/.config/twin/twin.toml"
    [ -n "${1:-}" ] && echo "$1" > "$HOME/.config/machine"
    : > "$HERE_LOG"; : > "$THERE_LOG"; : > "$SSH_LOG"; : > "$SSH_ALIAS_LOG"; rm -f "$SSH_PID"
    unset STUB_HERE STUB_THERE STUB_SSH OBQ_TIMEOUT OBQ_CONNECT_TIMEOUT
}
# run <args…>: call the wrapper from the query directory; sets out, err, rc.
run() { out=$(cd "$SANDBOX/q" && "$OBQ" "$@" 2>"$SANDBOX/err"); rc=$?; err=$(cat "$SANDBOX/err"); }
j() { printf '%s' "$out" | jq -r "$1" 2>&1; }

SCRIPT_TEXT='return sql(`SELECT 1`); // it'\''s "quoted" $HOME `x` \n'
printf '%s\n' "$SCRIPT_TEXT" > "$SANDBOX/q/obq-test.mjs"
SCRIPT_BYTES=$(cat "$SANDBOX/q/obq-test.mjs")

CASE=O1; if want; then
    fresh mac
    run ./obq-test.mjs
    ok "O1 exit 0" 0 "$rc"
    ok "O1 one object, this machine first" "mac,mini" "$(j 'keys_unsorted | join(",")')"
    ok "O1 the engine here gets the path as typed" "--query ./obq-test.mjs" "$(cat "$HERE_LOG")"
    ok "O1 the script reaches the other machine whole" "$SCRIPT_BYTES" "$(j '.mini.script' | sed '$d')"
    ok "O1 it runs there from a file under that machine's temp dir, in its home" 1 \
       "$(grep -c "^--query $PEER_TMP/obq\.[A-Za-z0-9]*	cwd=$PEER_HOME\$" "$THERE_LOG")"
    ok "O1 the file there is removed" "" "$(ls -A "$PEER_TMP")"
    ok "O1 ssh is non-interactive, bounded, and reaches the manifest's alias" "1 mini" \
       "$(grep -c -- '-o BatchMode=yes -o ConnectTimeout=4 ' "$SSH_LOG") $(cat "$SSH_ALIAS_LOG")"
fi

CASE=O2; if want; then
    fresh mac; export STUB_SSH=unreachable
    run ./obq-test.mjs
    ok "O2 an unreachable machine still exits 0" 0 "$rc"
    ok "O2 this machine's answer is intact" "here" "$(j '.mac.where')"
    ok "O2 the other is marked with ssh's reason" "ssh: connect to host mini port 22: Operation timed out" "$(j '.mini.not_reached')"
    ok "O2 the warning names the machine" 1 "$(printf '%s' "$err" | grep -c 'mini not reached')"
    run --on mini ./obq-test.mjs
    ok "O2 nobody answered: exit 1" 1 "$rc"
fi

CASE=O3; if want; then
    # row: what fails | stub | failing machine | its error | the other machine | its answer
    while IFS='|' read -r what stub failing error other answer; do
        fresh mac; export "$stub"
        run ./obq-test.mjs
        ok "O3 $what: exit 1" 1 "$rc"
        ok "O3 $what: the error, without the stack" "{\"error\":\"$error\"}" "$(j ".$failing | tojson")"
        ok "O3 $what: the other answer is intact" "$answer" "$(j ".$other.where")"
    done <<'ROWS'
the engine on the other machine|STUB_THERE=error|mini|there boom|mac|here
the engine here|STUB_HERE=error|mac|here boom|mini|there
an empty answer there|STUB_THERE=empty|mini|exit 0 with no JSON on stdout|mac|here
ROWS
fi

CASE=O4; if want; then
    fresh mac; export STUB_HERE=warnings
    run --on mac ./obq-test.mjs
    ok "O4 the query still answers" "0 here" "$rc $(j '.mac.where')"
    ok "O4 repeated Claude warnings keep a sample and leave Codex visible" \
"obq: mac: Warning: skipped claude artifact a: Prior Claude root identity cannot be verified
obq: mac: Warning: incomplete codex source inventory
obq: mac: 2 Claude root warnings in total (first shown)" "$err"
fi

CASE=O6; if want; then
    fresh mac; export STUB_SSH=hang OBQ_TIMEOUT=1
    start=$(date +%s); run ./obq-test.mjs; took=$(( $(date +%s) - start ))
    ok "O6 a machine that never answers is cut off with exit 0" 0 "$rc"
    ok "O6 it is marked not reached" 1 "$(j '.mini.not_reached' | grep -c 'within 1s')"
    ok "O6 within the cap, not the 30 s it would have taken" 1 "$( [ "$took" -lt 10 ] && echo 1 || echo 0 )"
    ok "O6 this machine's answer is intact" "here" "$(j '.mac.where')"
    ok "O6 the warning names the machine" 1 "$(printf '%s' "$err" | grep -c 'mini not reached')"
    ok "O6 the ssh process is gone" 1 "$( kill -0 "$(cat "$SSH_PID")" 2>/dev/null && echo 0 || echo 1 )"
fi

CASE=O9; if want; then
    fresh mac
    run --search "it's two words" plain
    ok "O9 search: exit 0, both machines" "0 mac,mini" "$rc $(j 'keys_unsorted | join(",")')"
    ok "O9 the other machine gets the text, quoting intact" '["--search","it'\''s two words","plain"]' "$(j '.mini.argv | tojson')"
fi

CASE=O14; if want; then
    fresh mac mini2
    run ./obq-test.mjs
    ok "O14 three machines: one object, this machine first, the others in manifest order" "0 mac,mini,mini2" \
       "$rc $(j 'keys_unsorted | join(",")')"
    ok "O14 each other machine is reached by its own alias" "mini mini2" "$(sort "$SSH_ALIAS_LOG" | tr '\n' ' ' | sed 's/ $//')"
    fresh mini
    run ./obq-test.mjs
    ok "O14 on the mini the other machine is the mac, by the manifest's alias" "0 mini,mac mac" \
       "$rc $(j 'keys_unsorted | join(",")') $(cat "$SSH_ALIAS_LOG")"
    fresh mini2 mini2
    STUB_SSH=unreachable run ./obq-test.mjs
    ok "O14 from mini2, both others unreachable: exit 0 on its own answer" "0 here" "$rc $(j '.mini2.where')"
    ok "O14 one warning for each, naming it" "2 1 1" \
       "$(printf '%s\n' "$err" | grep -c 'not reached') $(printf '%s\n' "$err" | grep -c 'mac not reached') $(printf '%s\n' "$err" | grep -c 'mini not reached')"
fi

printf '\n%d passed, %d failed%s\n' "$PASS" "$FAIL" "${FAILED:+ ($FAILED )}"
[ "$FAIL" -eq 0 ]
