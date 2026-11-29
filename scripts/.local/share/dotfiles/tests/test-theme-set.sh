#!/usr/bin/env bash
# test-theme-set.sh — the contract of theme-set, its watcher and rex-theme.
#
# theme-set: a switch writes the theme file and the Ghostty include, asks
# rex-theme for the Ghostty name, records the name as applied before the
# file changes, and hands the file to twin; --here and a machine without
# twin stay here; a twin sync that leaves a machine out is named and makes
# the exit 1; an unknown name changes nothing; --apply pushes a file that
# changed under it, once, never syncs, and refuses a name this checkout
# lacks; --status sets the theme beside what the Rex app paints. Each
# machine's watcher agent watches its own home's file and runs its own
# theme-set --apply.
#
# rex-theme: a theme the app has is chosen by its id, one it lacks is
# imported from its Ghostty file, and one with no file is left alone; with
# no app of this machine's own attached nothing is called, and a closed app
# that has it gets it written into its painted slot; --status reads the slot
# the app's appearance selects, the system's under "system".
#
# Usage: bash test-theme-set.sh [T1 T2 … R1 …]
#
# ISOLATION. HOME is a temporary directory. PATH is the stubs plus
# /usr/bin:/bin, so no real tmux, rex or twin is reachable: theme-set's tmux
# step finds no tmux, and twin and rex-theme are logging stubs in the
# theme-set cases; the rex-theme cases run the working tree's script over a
# stub rex and defaults. Z1 asserts the real ~/.config/terminal-theme is
# untouched.

set -uo pipefail

REPO="$(cd "$(dirname "$0")/../../../../.." && pwd)"
TOOL="$REPO/scripts/.local/bin/theme-set"
REX_THEME="$REPO/rex/.local/bin/rex-theme"
PASS=0; FAIL=0; FAILED=""

SANDBOX=$(mktemp -d "${TMPDIR:-/tmp}/theme-set-test.XXXXXX")
[ -n "$SANDBOX" ] && [ -d "$SANDBOX" ] || { echo "no sandbox"; exit 1; }
cd "$SANDBOX" || exit 1
real_before() { cat "$HOME/.config/terminal-theme" 2>/dev/null | shasum; }
REAL_HOME=$HOME
REAL_BEFORE=$(real_before)
cleanup() { [ -n "${KEEP:-}" ] && { echo "kept $SANDBOX"; return; }; rm -rf "${SANDBOX:?}"; }
trap cleanup EXIT

ok() {  # ok <name> <expected> <actual>
    if [ "$2" = "$3" ]; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$1" "$2" "$3"; fi
}
has() { printf '%s' "$2" | grep -qF -- "$1" && echo yes || echo no; }  # has <needle> <haystack>

want() { [ ${#ONLY[@]} -eq 0 ] && return 0; case " ${ONLY[*]} " in *" $CASE "*) return 0;; esac; return 1; }
ONLY=("$@")

BIN="$SANDBOX/bin"
mkdir -p "$BIN"
ln -s "$(command -v jq)" "$BIN/jq"
# Stub twin: logs the call and what the applied record and the file held
# when it ran; answers STUB_TWIN_JSON, exiting STUB_TWIN_RC.
cat > "$BIN/twin" <<'EOF'
#!/bin/bash
printf 'twin %s | applied=%s file=%s\n' "$*" "$(cat "$HOME/.local/state/theme-set/applied" 2>/dev/null)" "$(cat "$HOME/.config/terminal-theme" 2>/dev/null)" >> "$STUB_LOG"
printf '%s\n' "${STUB_TWIN_JSON:-{\"items\":[{\"machine\":\"mini and mac\",\"attention\":false}]}}"
exit "${STUB_TWIN_RC:-0}"
EOF
# Stub rex-theme: logs the call; --status reports the theme in rex-painted.
cat > "$BIN/rex-theme" <<'EOF'
#!/bin/bash
printf 'rex-theme %s\n' "$*" >> "$STUB_LOG"
if [ "$1" = --status ]; then
  p=$(cat "$HOME/rex-painted" 2>/dev/null || echo '(none)')
  [ "$p" = "$2" ] && { echo "$p"; exit 0; }; echo "$p (not $2)"; exit 1
fi
echo "$1"
EOF
chmod +x "$BIN/"*
export PATH="$BIN:/usr/bin:/bin"

fresh() {
    rm -rf "$SANDBOX/home" "$SANDBOX/log"; mkdir -p "$SANDBOX/home/.config"; : > "$SANDBOX/log"
    export HOME="$SANDBOX/home" STUB_LOG="$SANDBOX/log"
    unset STUB_TWIN_JSON STUB_TWIN_RC
}
file() { cat "$HOME/.config/terminal-theme" 2>/dev/null || echo '(none)'; }
applied() { cat "$HOME/.local/state/theme-set/applied" 2>/dev/null || echo '(none)'; }
include() { head -n 1 "$HOME/.config/ghostty/auto/theme.ghostty" 2>/dev/null || echo '(none)'; }
log() { cat "$STUB_LOG"; }
ts() { bash "$TOOL" "$@"; }

CASE=T1; if want; then
    fresh
    out=$(ts night_owl 2>&1); rc=$?
    ok "T1 exit 0" 0 "$rc"
    ok "T1 the file" night_owl "$(file)"
    ok "T1 the Ghostty include" "theme = Night Owl" "$(include)"
    ok "T1 rex-theme asked for the Ghostty name" yes "$(has 'rex-theme Night Owl' "$(log)")"
    ok "T1 recorded as applied" night_owl "$(applied)"
    ok "T1 twin syncs the carry target, after both are written" yes "$(has 'twin files sync home --json | applied=night_owl file=night_owl' "$(log)")"
    ok "T1 says so" yes "$(has '  twin:    carried; each machine applies it as it arrives' "$out")"
    ok "T1 the header names the theme" "theme → night_owl" "$(printf '%s\n' "$out" | head -n 1)"
fi

CASE=T2; if want; then
    fresh
    out=$(ts --here vellum 2>&1); rc=$?
    ok "T2 exit 0" 0 "$rc"
    ok "T2 switched here" vellum "$(file)"
    ok "T2 no twin" 0 "$(grep -c '^twin ' "$STUB_LOG")"
    # The same switch on a machine without twin: a PATH with every stub but it.
    mkdir -p "$SANDBOX/notwin"; ln -sf "$BIN/jq" "$BIN/rex-theme" "$SANDBOX/notwin/"
    out=$(PATH="$SANDBOX/notwin:/usr/bin:/bin" ts raindrop 2>&1); rc=$?
    ok "T2 without twin: exit 0" 0 "$rc"
    ok "T2 switched here" raindrop "$(file)"
    ok "T2 and says it stays here" yes "$(has 'twin:    not installed; this machine only' "$out")"
fi

CASE=T3; if want; then
    fresh
    export STUB_TWIN_JSON='{"items":[{"machine":"mini and mac","condition":"not reachable","detail":"mac did not answer","attention":true},{"machine":"mini and mini2","attention":false}]}' STUB_TWIN_RC=1
    out=$(ts gruvbox_dark 2>&1); rc=$?
    ok "T3 a machine twin did not reach: exit 1" 1 "$rc"
    ok "T3 names it" yes "$(has 'not carried everywhere: mini and mac: not reachable (mac did not answer)' "$out")"
    ok "T3 still switched here" gruvbox_dark "$(file)"
    export STUB_TWIN_JSON='twin: error: this machine is not in the manifest' STUB_TWIN_RC=2
    out=$(ts gruvbox_dark 2>&1); rc=$?
    ok "T3 twin failing outright: exit 1, its line quoted" "1 yes" "$rc $(has 'not carried everywhere: twin: error: this machine is not in the manifest' "$out")"
fi

CASE=T4; if want; then
    fresh
    out=$(ts no_such_theme 2>&1); rc=$?
    ok "T4 unknown: exit 2" 2 "$rc"
    ok "T4 nothing written" "(none) (none)" "$(file) $(applied)"
    ok "T4 nothing called" "" "$(log)"
fi

CASE=T5; if want; then
    fresh
    ts --apply; rc=$?
    ok "T5 no file: --apply does nothing" "0 " "$rc $(log)"
    echo tokyo_night_moon > "$HOME/.config/terminal-theme"      # as twin lands it
    out=$(ts --apply 2>&1); rc=$?
    ok "T5 a file that changed under it: exit 0" 0 "$rc"
    ok "T5 pushes it to the apps" "yes theme = TokyoNight Moon" "$(has 'rex-theme TokyoNight Moon' "$(log)") $(include)"
    ok "T5 records it" tokyo_night_moon "$(applied)"
    ok "T5 never syncs" 0 "$(grep -c '^twin ' "$STUB_LOG")"
    ok "T5 logs the change" yes "$(has 'theme → tokyo_night_moon (the file changed)' "$out")"
    : > "$STUB_LOG"
    out=$(ts --apply 2>&1); rc=$?
    ok "T5 the second run does nothing" "0  " "$rc $(log) $out"
    : > "$STUB_LOG"; ts gruber_darker >/dev/null 2>&1; : > "$STUB_LOG"
    ts --apply >/dev/null 2>&1
    ok "T5 the watcher a switch wakes finds it done" "" "$(log)"
    echo brand_new_theme > "$HOME/.config/terminal-theme"       # a newer checkout's name
    out=$(ts --apply 2>&1); rc=$?
    ok "T5 a name this checkout lacks: exit 2, says to pull" "2 yes" "$rc $(has 'pull dotfiles here' "$out")"
    ok "T5 and pushes nothing" "" "$(log)"
fi

CASE=T6; if want; then
    fresh
    echo gruber_darker > "$HOME/.config/terminal-theme"; echo gruber-darker > "$HOME/rex-painted"
    out=$(ts --status 2>&1); rc=$?
    ok "T6 agreeing: exit 0" "0 yes" "$rc $(has $'theme:   gruber_darker\nrex app: gruber-darker' "$out")"
    echo 'TokyoNight Moon' > "$HOME/rex-painted"
    out=$(ts --status 2>&1); rc=$?
    ok "T6 an app painting another theme: exit 1" 1 "$rc"
    ok "T6 shows it and the fix" yes "$(has $'rex app: TokyoNight Moon (not gruber-darker)\nthe app paints another theme: theme-set gruber_darker' "$out")"
    rm "$HOME/.config/terminal-theme"; echo gruber-darker > "$HOME/rex-painted"
    out=$(ts --status 2>&1); rc=$?
    ok "T6 no file is the default" "0 yes" "$rc $(has 'theme:   gruber_darker (no file)' "$out")"
fi

CASE=T7; if want; then
    for m in mac mini mini2; do
        f="$REPO/launchd-$m/Library/LaunchAgents/com.qiushi.theme-watch.plist"
        ok "T7 $m's watcher is a valid plist" yes "$(plutil -lint -s "$f" >/dev/null 2>&1 && echo yes || echo no)"
        prog="$(plutil -extract ProgramArguments.0 raw -o - "$f" 2>/dev/null) $(plutil -extract ProgramArguments.1 raw -o - "$f" 2>/dev/null)"
        watch=$(plutil -extract WatchPaths.0 raw -o - "$f" 2>/dev/null)
        path=$(plutil -extract EnvironmentVariables.PATH raw -o - "$f" 2>/dev/null)
        h=${watch%/.config/terminal-theme}
        ok "T7 $m's watcher watches a home's theme file" yes "$([ "$h" != "$watch" ] && [ -n "$h" ] && echo yes || echo no)"
        ok "T7 $m's watcher runs that home's theme-set --apply" "$h/.local/bin/theme-set --apply" "$prog"
        ok "T7 $m's watcher finds rex-theme, rex, tmux and jq" yes "$(case $path in "$h/.local/bin:/opt/homebrew/bin:"*) echo yes ;; *) echo no ;; esac)"
    done
fi

# ---- rex-theme, the working tree's, over a stub rex and defaults ----------

RBIN="$SANDBOX/rbin"
mkdir -p "$RBIN"
ln -s "$(command -v jq)" "$RBIN/jq"
# Stub rex: whoami succeeds unless STUB_NO_SERVER; client ls lists the
# clients in STUB_CLIENTS; `-C ID do …` logs and fails with STUB_DO_ERR.
cat > "$RBIN/rex" <<'EOF'
#!/bin/bash
args=(); client=""
while [ $# -gt 0 ]; do case $1 in --autostart=*) shift ;; --timeout) shift 2 ;; -C) client=$2; shift 2 ;; *) args+=("$1"); shift ;; esac; done
case ${args[0]} in
  whoami) [ -z "${STUB_NO_SERVER:-}" ] ;;
  client) printf '%s\n' "${STUB_CLIENTS}" ;;
  do) printf 'do %s %s\n' "$client" "${args[*]:1}" >> "$STUB_LOG"
      [ -z "${STUB_DO_ERR:-}" ] || { echo "Error: $STUB_DO_ERR" >&2; exit 1; } ;;
esac
EOF
# Stub defaults: the app's settings from STUB_PLIST, the system appearance
# from STUB_STYLE; a write is logged. Stub pgrep: the app runs unless
# STUB_APP_CLOSED.
cat > "$RBIN/defaults" <<'EOF'
#!/bin/bash
case "$*" in
  "export com.superlogical.rex -") cat "$STUB_PLIST" ;;
  "read -g AppleInterfaceStyle") [ -n "${STUB_STYLE:-}" ] && echo "$STUB_STYLE" || exit 1 ;;
  write\ *) printf 'defaults %s\n' "$*" >> "$STUB_LOG" ;;
  *) exit 1 ;;
esac
EOF
printf '#!/bin/bash\n[ -z "${STUB_APP_CLOSED:-}" ]\n' > "$RBIN/pgrep"
chmod +x "$RBIN/"*

LOCAL_APP='{"clients":[{"client_id":"client:local","info":{"kind":"app"},"principal":{"transport":"unix"}},{"client_id":"client:remote","info":{"kind":"app"},"principal":{"transport":"tailscale"}}]}'
REMOTE_ONLY='{"clients":[{"client_id":"client:remote","info":{"kind":"app"},"principal":{"transport":"tailscale"}}]}'

# app_settings <appearance> <dark id> <light id>: the app's settings with two
# imported themes, customThemes as the data blob the real app stores.
app_settings() {
    /usr/bin/python3 -I - "$STUB_PLIST" "$@" <<'EOF'
import json, plistlib, sys
path, look, dark, light = sys.argv[1:5]
themes = [{"id": "custom-GD", "name": "gruber-darker"}, {"id": "custom-TM", "name": "TokyoNight Moon"}]
p = {"Workspace.customThemes": json.dumps(themes).encode(), "Workspace.darkThemeID": dark, "Workspace.lightThemeID": light}
if look != "-": p["Workspace.appearance"] = look
plistlib.dump(p, open(path, "wb"))
EOF
}

rfresh() {
    rm -rf "$SANDBOX/rhome" "$SANDBOX/log"; : > "$SANDBOX/log"
    mkdir -p "$SANDBOX/rhome/.config/ghostty/themes" "$SANDBOX/bundled"
    export HOME="$SANDBOX/rhome" STUB_LOG="$SANDBOX/log" STUB_PLIST="$SANDBOX/app.plist"
    export STUB_CLIENTS=$LOCAL_APP REX_THEME_BUNDLED="$SANDBOX/bundled"
    unset STUB_NO_SERVER STUB_DO_ERR STUB_STYLE STUB_APP_CLOSED
    app_settings dark custom-TM sunlit-parchment
}
rt() { PATH="$RBIN:/usr/bin:/bin" bash "$REX_THEME" "$@"; }

CASE=R1; if want; then
    rfresh
    out=$(rt gruber-darker 2>&1); rc=$?
    ok "R1 exit 0" 0 "$rc"
    ok "R1 an imported theme is chosen by its id, on this machine's app" "do client:local client.theme.change name=custom-GD" "$(log)"
    ok "R1 says what it chose" gruber-darker "$out"
fi

CASE=R2; if want; then
    rfresh
    printf 'background = #011627\n' > "$HOME/.config/ghostty/themes/night-owl-x"
    out=$(rt night-owl-x 2>&1)
    ok "R2 a missing theme is imported from its file" "do client:local client.theme.import path=$HOME/.config/ghostty/themes/night-owl-x" "$(log)"
    ok "R2 and says so" "night-owl-x (imported)" "$out"
    : > "$STUB_LOG"; printf 'x\n' > "$SANDBOX/bundled/Night Owl"
    rt "Night Owl" >/dev/null 2>&1
    ok "R2 or from Ghostty's bundled themes" "do client:local client.theme.import path=$SANDBOX/bundled/Night Owl" "$(log)"
fi

CASE=R3; if want; then
    rfresh
    out=$(rt nowhere 2>&1); rc=$?
    ok "R3 no file: exit 0" 0 "$rc"
    ok "R3 nothing called" "" "$(log)"
    ok "R3 says why" yes "$(has 'no Ghostty theme file has that name' "$out")"
fi

CASE=R4; if want; then
    rfresh; export STUB_CLIENTS=$REMOTE_ONLY
    out=$(rt gruber-darker 2>&1)
    ok "R4 only another machine's app: nothing called" "" "$(log)"
    ok "R4 says so" "unchanged (no local Rex.app attached)" "$out"
    rfresh; export STUB_NO_SERVER=1
    ok "R4 no server" "unchanged (no Rex server)" "$(rt gruber-darker 2>&1)"
    rfresh; export STUB_DO_ERR='"Change Theme…" isn'"'"'t available here right now.'
    ok "R4 an app that refuses is quoted" "unchanged (Error: \"Change Theme…\" isn't available here right now.)" "$(rt gruber-darker 2>&1)"
fi

CASE=R5; if want; then
    rfresh
    out=$(rt --status gruber-darker); rc=$?
    ok "R5 dark appearance reads the dark slot" "1 TokyoNight Moon (not gruber-darker)" "$rc $out"
    app_settings light custom-TM custom-GD
    out=$(rt --status gruber-darker); rc=$?
    ok "R5 light appearance reads the light slot" "0 gruber-darker" "$rc $out"
    app_settings - custom-GD sunlit-parchment; export STUB_STYLE=Dark
    ok "R5 system appearance follows macOS: dark" "gruber-darker" "$(rt --status gruber-darker)"
    unset STUB_STYLE
    ok "R5 a built-in theme shows its id" "sunlit-parchment (not gruber-darker)" "$(rt --status gruber-darker)"
fi

CASE=R6; if want; then
    rfresh; export STUB_APP_CLOSED=1 STUB_NO_SERVER=1
    out=$(rt gruber-darker 2>&1); rc=$?
    ok "R6 a closed app: the painted slot is written" "0 defaults write com.superlogical.rex Workspace.darkThemeID -string custom-GD" "$rc $(log)"
    ok "R6 and says so" "gruber-darker (saved; the app is closed)" "$out"
    app_settings light custom-TM custom-GD; : > "$STUB_LOG"
    rt "TokyoNight Moon" >/dev/null 2>&1
    ok "R6 in the slot its appearance paints" "defaults write com.superlogical.rex Workspace.lightThemeID -string custom-TM" "$(log)"
    : > "$STUB_LOG"
    out=$(rt nowhere 2>&1)
    ok "R6 a theme it lacks: nothing written" "" "$(log)"
    ok "R6 says to open it" yes "$(has 'the app is closed and lacks nowhere' "$out")"
    rfresh; export STUB_CLIENTS=$REMOTE_ONLY
    rt gruber-darker >/dev/null 2>&1
    ok "R6 a running app on another server: no write" "" "$(log)"
fi

CASE=Z1; if want; then
    ok "Z1 the real theme file is untouched" "$REAL_BEFORE" "$(HOME=$REAL_HOME real_before)"
fi

echo "----"
echo "$PASS passed, $FAIL failed${FAILED:+:$FAILED}"
[ "$FAIL" -eq 0 ]
