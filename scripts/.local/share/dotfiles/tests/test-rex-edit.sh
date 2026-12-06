#!/usr/bin/env bash
# test-rex-edit.sh — opening files in Neovim via Rex (with Ghostty fallback)
# and building ~/Applications/Neovim.app (rex-edit, rex-edit-install).
#
# Usage: bash test-rex-edit.sh [E1 E2 ... E8]
#
# ISOLATION. Every case runs under a sandbox HOME and XDG_STATE_HOME with
# REX_EDIT_KEEP_PATH=1 and stubs of rex, pgrep, open, and lsregister ahead of
# /usr/bin on PATH. E7 compiles the real Swift app into the sandbox with
# REX_EDIT_LSREGISTER stubbed so Launch Services and ~/Applications/Neovim.app
# are never touched; E8 verifies live state stayed untouched.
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
want() { [ ${#ONLY[@]} -eq 0 ] && return 0; case " ${ONLY[*]} " in *" $CASE "*) return 0;; esac; return 1; }
ONLY=("$@")

EDIT="$REPO/rex/.local/bin/rex-edit"
INSTALL="$REPO/rex/.local/bin/rex-edit-install"

REAL_APP="$HOME/Applications/Neovim.app"
REAL_APP_BEFORE=$(stat -f '%m' "$REAL_APP/Contents/MacOS/NeovimOpen" 2>/dev/null || echo absent)
REAL_MD_BEFORE=$(/opt/homebrew/bin/duti -x md 2>/dev/null | sed -n '3p' || true)

BIN="$SANDBOX/bin"
FAKE_APPS="$SANDBOX/apps"
mkdir -p "$BIN" "$FAKE_APPS/Rex.app" "$FAKE_APPS/Ghostty.app"
export SANDBOX

# Locate jq once on the real PATH and link it into the stub bin so bare PATH
# keeps real jq without exposing real rex, open, or pgrep.
JQ_BIN=$(command -v jq)
ln -sf "$JQ_BIN" "$BIN/jq"

cat > "$BIN/pgrep" <<'STUB'
#!/bin/sh
[ "${STUB_REX_RUNNING:-1}" = 1 ] && exit 0
exit 1
STUB

cat > "$BIN/open" <<'STUB'
#!/usr/bin/env bash
printf 'OPEN' >> "$SANDBOX/open.log"
for a in "$@"; do printf '|%s' "$a" >> "$SANDBOX/open.log"; done
printf '\n' >> "$SANDBOX/open.log"
STUB

cat > "$BIN/rex" <<'STUB'
#!/usr/bin/env bash
printf 'ENV|block=%s|session=%s|server=%s\n' \
  "${REX_BLOCK:-}" "${REX_SESSION:-}" "${REX_SERVER:-}" >> "$SANDBOX/rex-env.log"
printf 'REX' >> "$SANDBOX/rex.log"
for a in "$@"; do printf '|%s' "$a" >> "$SANDBOX/rex.log"; done
printf '\n' >> "$SANDBOX/rex.log"

# Strip leading global flags to inspect subcommand.
while [ $# -gt 0 ]; do
  case "$1" in
    --autostart=*|--color=*) shift ;;
    --timeout|-C|-S|-s) shift 2 ;;
    *) break ;;
  esac
done

case "${1:-}" in
  client)
    cat "$SANDBOX/fixture-clients.json"
    ;;
  ls)
    cat "$SANDBOX/fixture-sessions.json"
    ;;
  new)
    printf '{"session_id":"session:created"}\n'
    ;;
  whoami)
    printf '{"session_id":"%s"}\n' "${STUB_WHOAMI_SID:-}"
    ;;
  window)
    n=1
    [ -f "$SANDBOX/win-count" ] && n=$(( $(cat "$SANDBOX/win-count") + 1 ))
    printf '%s' "$n" > "$SANDBOX/win-count"
    printf '{"window_id":"window:new-%s"}\n' "$n"
    ;;
  do)
    exit 0
    ;;
  *)
    exit 1
    ;;
esac
STUB

cat > "$BIN/lsregister" <<'STUB'
#!/bin/sh
echo "$*" >> "$SANDBOX/lsregister.log"
STUB

chmod +x "$BIN/pgrep" "$BIN/open" "$BIN/rex" "$BIN/lsregister"

reset_case() {
  rm -f "$SANDBOX/rex.log" "$SANDBOX/rex-env.log" "$SANDBOX/open.log" \
        "$SANDBOX/win-count" "$SANDBOX/lsregister.log"
  rm -rf "${SANDBOX:?}/home"
  mkdir -p "$SANDBOX/home/.local/state/rex-lab"
  cat > "$SANDBOX/fixture-clients.json" <<'JSON'
{
  "clients": [
    {
      "client_id": "client:remote-mini",
      "info": { "kind": "app" },
      "principal": { "transport": "tailscale" },
      "session_ids": ["session:one"]
    },
    {
      "client_id": "client:local-app",
      "info": { "kind": "app" },
      "principal": { "transport": "unix" },
      "session_ids": ["session:one"]
    }
  ]
}
JSON
  cat > "$SANDBOX/fixture-sessions.json" <<'JSON'
{
  "sessions": [
    { "session_id": "session:one", "label": "one" },
    { "session_id": "session:two", "label": "two" }
  ]
}
JSON
}

run_edit() {
  env -u REX_BLOCK -u REX_SESSION -u REX_SERVER -u REX_EDIT_SESSION \
    HOME="$SANDBOX/home" \
    XDG_STATE_HOME="$SANDBOX/home/.local/state" \
    REX_EDIT_KEEP_PATH=1 \
    REX_APP="$FAKE_APPS/Rex.app" \
    GHOSTTY_APP="$FAKE_APPS/Ghostty.app" \
    PATH="$BIN:/usr/bin:/bin" \
    bash "$EDIT" "$@"
}

WORK="$SANDBOX/work"
mkdir -p "$WORK/dir with spaces" "$WORK/other"
touch "$WORK/dir with spaces/a b.md" "$WORK/dir with spaces/second.txt" "$WORK/other/-weird.md"

CASE=E1; if want; then reset_case
  printf 'session:two client:local-app\n' > "$SANDBOX/home/.local/state/rex-lab/here"
  run_edit "$WORK/dir with spaces/a b.md"; rc=$?
  ok "E1 exits 0" "0" "$rc"
  win_line=$(grep '|window|new|' "$SANDBOX/rex.log" || true)
  ok "E1 opens in here session with --shell none and spaces preserved" \
    "REX|--autostart=false|--timeout|5s|window|new|-s|session:two|-c|$WORK/dir with spaces|--shell|none|--json|a b.md|--|/bin/zsh|-c|exec nvim -- \"\$@\"|_|${WORK}/dir with spaces/a b.md" \
    "$win_line"
  sel_line=$(grep '|session.select|' "$SANDBOX/rex.log" || true)
  ok "E1 selects local unix app client, not remote tailscale client" \
    "REX|--autostart=false|--timeout|2s|-C|client:local-app|do|session.select|session_id=session:two|window_id=window:new-1" \
    "$sel_line"
  ok "E1 brings Rex.app to front" "OPEN|-a|$FAKE_APPS/Rex.app" "$(cat "$SANDBOX/open.log")"
fi

CASE=E2; if want; then reset_case
  run_edit "$WORK/dir with spaces/a b.md" "$WORK/dir with spaces/second.txt" "$WORK/other/-weird.md"; rc=$?
  ok "E2 exits 0" "0" "$rc"
  win_count=$(grep -c '|window|new|' "$SANDBOX/rex.log" || true)
  ok "E2 groups files into one tab per directory" "2" "$win_count"
  first_win=$(grep '|window|new|' "$SANDBOX/rex.log" | sed -n '1p')
  second_win=$(grep '|window|new|' "$SANDBOX/rex.log" | sed -n '2p')
  ok "E2 first tab groups both files with (+1) label" \
    "REX|--autostart=false|--timeout|5s|window|new|-s|session:one|-c|$WORK/dir with spaces|--shell|none|--json|a b.md (+1)|--|/bin/zsh|-c|exec nvim -- \"\$@\"|_|${WORK}/dir with spaces/a b.md|${WORK}/dir with spaces/second.txt" \
    "$first_win"
  ok "E2 leading-dash filename gets safe label" \
    "REX|--autostart=false|--timeout|5s|window|new|-s|session:one|-c|$WORK/other|--shell|none|--json|nvim: -weird.md|--|/bin/zsh|-c|exec nvim -- \"\$@\"|_|${WORK}/other/-weird.md" \
    "$second_win"
  sel_line=$(grep '|session.select|' "$SANDBOX/rex.log" || true)
  ok "E2 focuses last created tab" \
    "REX|--autostart=false|--timeout|2s|-C|client:local-app|do|session.select|session_id=session:one|window_id=window:new-2" \
    "$sel_line"
fi

CASE=E3; if want; then reset_case
  printf 'session:dead client:local-app\n' > "$SANDBOX/home/.local/state/rex-lab/here"
  run_edit "$WORK/other/-weird.md"; rc=$?
  ok "E3 stale here falls back to app client's local session" "0 yes" \
    "$rc $(grep -q '|window|new|-s|session:one|' "$SANDBOX/rex.log" && echo yes || echo no)"

  reset_case
  printf '{"sessions":[]}\n' > "$SANDBOX/fixture-sessions.json"
  run_edit "$WORK/other/-weird.md"; rc=$?
  ok "E3 zero local sessions creates a new session and opens tab there" "0 yes" \
    "$rc $(grep -q '|window|new|-s|session:created|' "$SANDBOX/rex.log" && echo yes || echo no)"
fi

CASE=E4; if want; then reset_case
  run_edit; rc=$?
  ok "E4 zero args opens bare nvim in HOME" "0 yes" \
    "$rc $(grep -q "|window|new|-s|session:one|-c|$SANDBOX/home|--shell|none|--json|nvim|--|/bin/zsh|-c|exec nvim\$" "$SANDBOX/rex.log" && echo yes || echo no)"

  reset_case
  run_edit "$WORK/other/not-yet-created.md"; rc=$?
  ok "E4 new file in existing dir still opens in nvim" "0 yes" \
    "$rc $(grep -q "|$WORK/other/not-yet-created.md\$" "$SANDBOX/rex.log" && echo yes || echo no)"

  reset_case
  err=$(run_edit "$SANDBOX/no-such-dir/file.md" 2>&1); rc=$?
  ok "E4 missing parent dir exits 1 with message and opens nothing" "1 yes no" \
    "$rc $(printf '%s' "$err" | grep -q 'nothing to open' && echo yes || echo no) $([ -f "$SANDBOX/rex.log" ] || [ -f "$SANDBOX/open.log" ] && echo yes || echo no)"
fi

CASE=E5; if want; then reset_case
  STUB_REX_RUNNING=0 run_edit "$WORK/dir with spaces/a b.md"; rc=$?
  ok "E5 Rex not running falls back to standalone Ghostty window" \
    "0 OPEN|-na|$FAKE_APPS/Ghostty.app|--args|--working-directory=$WORK/dir with spaces|--wait-after-command=false|--title=a b.md|-e|/bin/zsh|-c|exec nvim -- \"\$@\"|_|${WORK}/dir with spaces/a b.md" \
    "$rc $(cat "$SANDBOX/open.log")"
  ok "E5 does not call rex when Rex.app is closed" "no" "$([ -f "$SANDBOX/rex.log" ] && echo yes || echo no)"

  reset_case
  cat > "$SANDBOX/fixture-clients.json" <<'JSON'
{
  "clients": [
    {
      "client_id": "client:remote-only",
      "info": { "kind": "app" },
      "principal": { "transport": "tailscale" },
      "session_ids": ["session:one"]
    }
  ]
}
JSON
  run_edit "$WORK/other/-weird.md"; rc=$?
  ok "E5 no local unix app client falls back to Ghostty" "0 yes" \
    "$rc $(grep -q "^OPEN|-na|$FAKE_APPS/Ghostty.app|" "$SANDBOX/open.log" && echo yes || echo no)"
fi

CASE=E6; if want; then reset_case
  env HOME="$SANDBOX/home" \
    XDG_STATE_HOME="$SANDBOX/home/.local/state" \
    REX_EDIT_KEEP_PATH=1 \
    REX_APP="$FAKE_APPS/Rex.app" \
    GHOSTTY_APP="$FAKE_APPS/Ghostty.app" \
    REX_BLOCK="block:remote" \
    REX_SESSION="session:remote" \
    REX_SERVER="https://mini.tailnet.ts.net" \
    PATH="$BIN:/usr/bin:/bin" \
    bash "$EDIT" "$WORK/other/-weird.md"; rc=$?
  ok "E6 remote REX_* env vars stripped on local rex calls" "0 yes" \
    "$rc $(! grep -q 'server=https://' "$SANDBOX/rex-env.log" && ! grep -q 'block=block:remote' "$SANDBOX/rex-env.log" && echo yes || echo no)"
fi

CASE=E7; if want; then reset_case
  built_app="$SANDBOX/Neovim.app"
  HOME="$SANDBOX/home" \
    REX_EDIT_APP="$built_app" \
    REX_EDIT_LAUNCHER="$EDIT" \
    REX_EDIT_LSREGISTER="$BIN/lsregister" \
    bash "$INSTALL" --app-only >/dev/null 2>&1; rc=$?
  ok "E7 rex-edit-install --app-only builds Neovim.app cleanly" "0 yes" \
    "$rc $([ -x "$built_app/Contents/MacOS/NeovimOpen" ] && echo yes || echo no)"
  ok "E7 Info.plist is valid XML plist" "0" "$(plutil -lint "$built_app/Contents/Info.plist" >/dev/null 2>&1; echo $?)"
  ok "E7 bundle ad-hoc signature verifies" "0" "$(codesign --verify --strict "$built_app" >/dev/null 2>&1; echo $?)"
  ok "E7 declares UTImportedTypeDeclarations for lua/go/rs/conf" "yes" \
    "$(grep -q 'com.qiushi.neovim-open.ext.lua' "$built_app/Contents/Info.plist" && grep -q 'com.qiushi.neovim-open.ext.go' "$built_app/Contents/Info.plist" && echo yes || echo no)"
  ok "E7 registers through stubbed lsregister only" "-f $built_app" "$(cat "$SANDBOX/lsregister.log")"
fi

CASE=E8; if want; then
  real_app_after=$(stat -f '%m' "$REAL_APP/Contents/MacOS/NeovimOpen" 2>/dev/null || echo absent)
  real_md_after=$(/opt/homebrew/bin/duti -x md 2>/dev/null | sed -n '3p' || true)
  ok "E8 live Neovim.app untouched" "$REAL_APP_BEFORE" "$real_app_after"
  ok "E8 live duti .md handler untouched" "$REAL_MD_BEFORE" "$real_md_after"
fi

printf 'rex-edit: %d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ] || { printf 'failed:%s\n' "$FAILED"; exit 1; }
