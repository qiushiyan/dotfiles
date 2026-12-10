#!/usr/bin/env bash
# rex-edit opens files, spaces intact, in a new tab of the chosen local Rex session and selects it on the local app client.
# covers: rex/.local/bin/rex-edit
#
# Usage: bash test-rex-edit.sh [E1]
#
# ISOLATION. HOME is a sandbox directory, and the stubs of rex, pgrep and open
# sit in its ~/.local/bin, which rex-edit puts ahead of everything on PATH, so
# the live Rex server and app are never reached. Inherited REX_* variables are
# stripped so no call is routed to a real server.
set -uo pipefail

REPO="$(cd "$(dirname "$0")/../../../../.." && pwd)"
PASS=0; FAIL=0; FAILED=""
SANDBOX=$(cd "$(mktemp -d /tmp/rex-edit-test.XXXXXX)" && pwd -P)
cleanup() {
  [ -n "${KEEP:-}" ] && { echo "kept $SANDBOX"; return; }
  rm -rf "${SANDBOX:-}"
}
trap cleanup EXIT

ok() {  # ok <name> <expected> <actual>
  if [ "$2" = "$3" ]; then PASS=$((PASS+1))
  else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$1" "$2" "$3"; fi
}
has() {  # has <name> <pattern> <text>: text matches the shell pattern
  # shellcheck disable=SC2254
  case "$3" in $2) PASS=$((PASS+1)) ;;
  *) FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    pattern: %s\n    actual:  %s\n' "$1" "$2" "$3" ;; esac
}
want() { [ ${#ONLY[@]} -eq 0 ] && return 0; case " ${ONLY[*]} " in *" $CASE "*) return 0;; esac; return 1; }
ONLY=("$@")

EDIT="$REPO/rex/.local/bin/rex-edit"
H="$SANDBOX/home"
BIN="$H/.local/bin"
mkdir -p "$BIN" "$H/.local/state/rex-lab"
export SANDBOX

printf '#!/bin/sh\nexit 0\n' > "$BIN/pgrep"

cat > "$BIN/open" <<'STUB'
#!/bin/sh
echo "open $*" >> "$SANDBOX/open.log"
STUB

# rex: logs each call's argv joined by |, so an element's spaces stay inside it.
cat > "$BIN/rex" <<'STUB'
#!/usr/bin/env bash
printf 'REX' >> "$SANDBOX/rex.log"
for a in "$@"; do printf '|%s' "$a" >> "$SANDBOX/rex.log"; done
printf '\n' >> "$SANDBOX/rex.log"
while [ $# -gt 0 ]; do
  case "$1" in
    --autostart=*) shift ;;
    --timeout|-C|-s) shift 2 ;;
    *) break ;;
  esac
done
case "${1:-}" in
  client) cat <<'JSON'
{"clients": [
  {"client_id": "client:remote-mini", "info": {"kind": "app"}, "principal": {"transport": "tailscale"}, "session_ids": ["session:one"]},
  {"client_id": "client:local-app", "info": {"kind": "app"}, "principal": {"transport": "unix"}, "session_ids": ["session:one"]}
]}
JSON
  ;;
  ls) echo '{"sessions": [{"session_id": "session:one"}, {"session_id": "session:two"}]}' ;;
  window) echo '{"window_id":"window:new-1"}' ;;
  do) exit 0 ;;
  *) exit 1 ;;
esac
STUB
chmod +x "$BIN"/*

WORK="$SANDBOX/work"
mkdir -p "$WORK/dir with spaces"
touch "$WORK/dir with spaces/a b.md"

CASE=E1; if want; then
  printf 'session:two client:local-app\n' > "$H/.local/state/rex-lab/here"
  env -u REX_BLOCK -u REX_SESSION -u REX_SERVER -u REX_EDIT_SESSION \
    HOME="$H" XDG_STATE_HOME="$H/.local/state" PATH="/usr/bin:/bin" \
    bash "$EDIT" "$WORK/dir with spaces/a b.md"
  ok "E1 exits 0" "0" "$?"
  win=$(grep '|window|new|' "$SANDBOX/rex.log" 2>/dev/null)
  has "E1 the tab opens in the session here names" "*|window|new|-s|session:two|*" "$win"
  has "E1 the file arrives whole, one element after _" "*|_|$WORK/dir with spaces/a b.md" "$win"
  has "E1 the tab is selected on the local app client, not the tailscale one" \
    "*|-C|client:local-app|do|session.select|*" "$(grep '|session.select|' "$SANDBOX/rex.log" 2>/dev/null)"
fi

echo "rex-edit: $PASS passed, $FAIL failed${FAILED:+ ($FAILED )}"
[ "$FAIL" -eq 0 ]
