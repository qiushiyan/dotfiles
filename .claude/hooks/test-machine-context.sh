#!/usr/bin/env bash
# The session-start hook prints the named machine's text, then twin's recorded state within its time limit, and reports an unnamed machine instead of guessing.
# covers: .claude/hooks/machine-context.sh .claude/machines/*.md
#
# Usage: bash .claude/hooks/test-machine-context.sh
#
# ISOLATION. HOME is a temporary directory, so the real marker is not read,
# and PATH holds a stub `twin` or none, so the real one never runs.
set -uo pipefail

HOOK="$(cd "$(dirname "$0")" && pwd)/machine-context.sh"
MACHINES="$(cd "$(dirname "$0")/../machines" && pwd)"
SANDBOX=$(mktemp -d "${TMPDIR:-/tmp}/machine-context-test.XXXXXX")
trap 'rm -rf "$SANDBOX"' EXIT
PASS=0; FAIL=0

ok() {  # ok <name> <expected> <actual>
  if [ "$2" = "$3" ]; then PASS=$((PASS+1))
  else FAIL=$((FAIL+1)); printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$1" "$2" "$3"; fi
}
has() {  # has <name> <token> <text>
  case "$3" in *"$2"*) PASS=$((PASS+1)) ;;
  *) FAIL=$((FAIL+1)); printf '  FAIL %s\n    missing: %s\n    in:      %s\n' "$1" "$2" "$3" ;; esac
}
# The hook's own tools, and nothing else: no twin unless a case stubs one.
BARE="/usr/bin:/bin"
run() { HOME="$SANDBOX" PATH="$BARE" bash "$HOOK"; }
# stub <body>: a `twin` on PATH that logs its arguments, then runs body.
stub() {
  mkdir -p "$SANDBOX/bin"
  printf '#!/bin/sh\necho "$*" >> "%s/twin.args"\n%s\n' "$SANDBOX" "$1" > "$SANDBOX/bin/twin"
  chmod +x "$SANDBOX/bin/twin"
}
with_twin() { HOME="$SANDBOX" PATH="$SANDBOX/bin:$BARE" TWIN_HOOK_LIMIT=1 bash "$HOOK"; }
mark() { mkdir -p "$SANDBOX/.config"; printf '%s\n' "$1" > "$SANDBOX/.config/machine"; }

mark mini
ok "M-mini prints its own file" "$(cat "$MACHINES/mini.md")" "$(run)"

mark nosuchhost
out=$(run | head -1)
has "M-unknown an unknown machine is reported" "not identified" "$out"
has "M-unknown the report names the marker's word" "nosuchhost" "$out"

# twin's report follows the machine text. The hook asks for recorded state
# only, which is what keeps it off the network (twin's own suite holds that
# --recorded makes no call to the other machine).
mark mini
stub 'echo "attention: 1"; echo "  mini dotfiles: behind"; exit 1'
out=$(with_twin)
n=$(wc -l < "$MACHINES/mini.md" | tr -d ' ')
ok "T-items the machine text comes first" "$(cat "$MACHINES/mini.md")" "$(printf '%s\n' "$out" | head -n "$n")"
ok "T-items the dotfiles items follow it" "  mini dotfiles: behind" "$(printf '%s\n' "$out" | tail -1)"
ok "T-args it asks for recorded state of the dotfiles target" "status dotfiles --recorded" "$(cat "$SANDBOX/twin.args")"

# exec, so the limit's alarm kills the sleep itself rather than leaving it
# holding the $(…) pipe open for its full length.
stub 'exec sleep 5'
ok "T-slow a twin slower than the limit adds nothing" "$(cat "$MACHINES/mini.md")" "$(with_twin)"

printf '%d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
