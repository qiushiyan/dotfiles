#!/usr/bin/env bash
# test-theme-set.sh — the contract of theme-set, its watcher and rex-theme.
#
# theme-set knows one machine and names no sync tool: a switch replaces the
# theme file by rename and brings the Ghostty include, tmux and the Rex app
# to it; an app that already matches is left alone, so repeating is free; a
# push that fails makes the exit 1 and a later --apply repairs it; an
# unknown name changes nothing; --apply brings the apps to whatever the file
# names, refusing a name this checkout lacks; applies take turns under a
# lock and read the file once they hold it; --status sets the file beside
# what tmux and the Rex app show. The wiring the goal rests on: each
# machine's watcher watches its home's theme file and its checkout's
# theme-set, runs that home's theme-set --apply and runs at load; twin
# carries the file; tmux records the theme it loaded; every theme has a
# Ghostty theme file, a tmux arm and a prefix t entry.
#
# rex-theme: a theme the app paints is left alone, one it has is chosen by
# its id, one it lacks is imported from the ghostty package's file; a closed
# app that has it gets it written into its painted slot; every way it could
# not be switched exits 1 with the reason; without Rex.app it is a no-op;
# --status reads the slot the app's appearance selects.
#
# Usage: bash test-theme-set.sh [T1 T2 … R1 …]
#
# ISOLATION. HOME is a temporary directory. PATH is the stubs plus
# /usr/bin:/bin, so no real tmux, rex or twin is reachable: tmux,
# rex-theme and twin are logging stubs in the theme-set cases (twin only to
# show it is never called), and the rex-theme cases run the working tree's
# script over a stub rex, defaults and pgrep. Z1 asserts the real
# ~/.config/terminal-theme is untouched.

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
# Stub tmux: a server unless STUB_TMUX_DOWN. source-file loads the theme the
# file names, as tmux.conf does, and records it where show -gv
# @terminal_theme reads it; it fails with STUB_TMUX_FAIL.
cat > "$BIN/tmux" <<'EOF'
#!/bin/bash
[ -z "${STUB_TMUX_DOWN:-}" ] || exit 1
case $1 in
  info) exit 0 ;;
  show) cat "$HOME/tmux-loaded" 2>/dev/null ;;
  set-environment) printf 'tmux %s\n' "$*" >> "$STUB_LOG" ;;
  source-file) printf 'tmux source-file\n' >> "$STUB_LOG"
    [ -z "${STUB_TMUX_FAIL:-}" ] || exit 1
    tr -d '[:space:]' < "$HOME/.config/terminal-theme" > "$HOME/tmux-loaded" ;;
esac
EOF
# Stub rex-theme: logs the call; fails with STUB_REX_FAIL; --status reports
# the theme in rex-painted.
cat > "$BIN/rex-theme" <<'EOF'
#!/bin/bash
printf 'rex-theme %s\n' "$*" >> "$STUB_LOG"
if [ "$1" = --status ]; then
  p=$(cat "$HOME/rex-painted" 2>/dev/null || echo '(none)')
  [ "$p" = "$2" ] && { echo "$p"; exit 0; }; echo "$p (not $2)"; exit 1
fi
[ -z "${STUB_REX_FAIL:-}" ] || { echo "not switched (the app refused)"; exit 1; }
echo "$1" > "$HOME/rex-painted"; echo "$1"
EOF
# Stub twin: only so a call would show in the log.
printf '#!/bin/bash\nprintf "twin %%s\\n" "$*" >> "$STUB_LOG"\n' > "$BIN/twin"
chmod +x "$BIN/"*
export PATH="$BIN:/usr/bin:/bin"

fresh() {
    rm -rf "$SANDBOX/home" "$SANDBOX/log"; mkdir -p "$SANDBOX/home/.config"; : > "$SANDBOX/log"
    export HOME="$SANDBOX/home" STUB_LOG="$SANDBOX/log"
    unset STUB_TMUX_DOWN STUB_TMUX_FAIL STUB_REX_FAIL
}
file() { cat "$HOME/.config/terminal-theme" 2>/dev/null || echo '(none)'; }
include() { head -n 1 "$HOME/.config/ghostty/auto/theme.ghostty" 2>/dev/null || echo '(none)'; }
loaded() { cat "$HOME/tmux-loaded" 2>/dev/null || echo '(none)'; }
log() { cat "$STUB_LOG"; }
count() { grep -c -- "$1" "$STUB_LOG"; }
ts() { bash "$TOOL" "$@"; }

CASE=T1; if want; then
    fresh
    echo vellum > "$HOME/.config/terminal-theme"; before=$(stat -f %i "$HOME/.config/terminal-theme")
    out=$(ts night_owl 2>&1); rc=$?
    ok "T1 exit 0" 0 "$rc"
    ok "T1 the file" night_owl "$(file)"
    ok "T1 replaced by rename, which the watcher and readers rely on" yes "$([ "$(stat -f %i "$HOME/.config/terminal-theme")" != "$before" ] && echo yes || echo no)"
    ok "T1 the Ghostty include" "theme = Night Owl" "$(include)"
    ok "T1 tmux's env, then its config" "1 1" "$(count 'tmux set-environment -g TERMINAL_THEME night_owl') $(count 'tmux source-file')"
    ok "T1 tmux holds it" night_owl "$(loaded)"
    ok "T1 rex-theme asked for the Ghostty name" yes "$(has 'rex-theme Night Owl' "$(log)")"
    ok "T1 no sync tool is called" 0 "$(count '^twin ')"
    ok "T1 says what each app did" yes "$(has $'  tmux:    reloaded (+env)\n  rex app: Night Owl' "$out")"
    ok "T1 theme-set names no sync tool" 0 "$(grep -ci 'twin' "$TOOL")"
fi

CASE=T2; if want; then
    fresh
    ts gruvbox_dark >/dev/null 2>&1; : > "$STUB_LOG"
    inc=$(stat -f %i "$HOME/.config/ghostty/auto/theme.ghostty")
    out=$(ts gruvbox_dark 2>&1); rc=$?
    ok "T2 the same theme again: exit 0" 0 "$rc"
    ok "T2 tmux, already on it, is not reloaded" "0 yes" "$(count 'tmux source-file') $(has 'tmux:    already gruvbox_dark' "$out")"
    ok "T2 the include, already right, is not rewritten" "$inc" "$(stat -f %i "$HOME/.config/ghostty/auto/theme.ghostty")"
fi

CASE=T3; if want; then
    fresh; export STUB_REX_FAIL=1
    out=$(ts raindrop 2>&1); rc=$?
    ok "T3 a Rex app that could not be switched: exit 1" 1 "$rc"
    ok "T3 says why" yes "$(has 'rex app: not switched (the app refused)' "$out")"
    ok "T3 the rest still switched" "raindrop raindrop" "$(file) $(loaded)"
    unset STUB_REX_FAIL; : > "$STUB_LOG"
    out=$(ts --apply 2>&1); rc=$?
    ok "T3 --apply repairs it" "0 yes" "$rc $(has 'rex-theme raindrop' "$(log)")"
    fresh; export STUB_TMUX_FAIL=1
    out=$(ts forest_night 2>&1); rc=$?
    ok "T3 a tmux that did not load it: exit 1" "1 yes" "$rc $(has 'tmux:    source-file failed' "$out")"
    unset STUB_TMUX_FAIL
    ts --apply >/dev/null 2>&1
    ok "T3 and --apply reloads it" forest_night "$(loaded)"
fi

CASE=T4; if want; then
    fresh
    out=$(ts no_such_theme 2>&1); rc=$?
    ok "T4 unknown: exit 2" 2 "$rc"
    ok "T4 nothing written" '(none) (none)' "$(file) $(include)"
    ok "T4 nothing called" "" "$(log)"
fi

CASE=T5; if want; then
    fresh
    out=$(ts --apply 2>&1); rc=$?
    ok "T5 no file: --apply does nothing" "0  " "$rc $out $(log)"
    echo tokyo_night_moon > "$HOME/.config/terminal-theme"     # as a sync tool lands it
    out=$(ts --apply 2>&1); rc=$?
    ok "T5 a file that changed under it: exit 0" 0 "$rc"
    ok "T5 brings the apps to it" "tokyo_night_moon theme = TokyoNight Moon yes" "$(loaded) $(include) $(has 'rex-theme TokyoNight Moon' "$(log)")"
    ok "T5 logs it with a time" yes "$(printf '%s' "$out" | grep -qE '^[0-9-]+ [0-9:]+ theme → tokyo_night_moon$' && echo yes || echo no)"
    ok "T5 no sync tool is called" 0 "$(count '^twin ')"
    : > "$STUB_LOG"
    ts --apply >/dev/null 2>&1
    ok "T5 run again, tmux is left alone" 0 "$(count 'tmux source-file')"
    echo brand_new_theme > "$HOME/.config/terminal-theme"      # a newer checkout's name
    : > "$STUB_LOG"
    out=$(ts --apply 2>&1); rc=$?
    ok "T5 a name this checkout lacks: exit 2, says the pull applies it" "2 yes" "$rc $(has 'pulling dotfiles here applies it' "$out")"
    ok "T5 and pushes nothing" "" "$(log)"
fi

CASE=T6; if want; then
    fresh
    ts gruber_darker >/dev/null 2>&1
    echo gruber-darker > "$HOME/rex-painted"
    out=$(ts --status 2>&1); rc=$?
    ok "T6 matching: exit 0" "0 yes" "$rc $(has $'theme:   gruber_darker\ntmux:    gruber_darker\nrex app: gruber-darker' "$out")"
    echo 'TokyoNight Moon' > "$HOME/rex-painted"
    out=$(ts --status 2>&1); rc=$?
    ok "T6 a Rex app on another theme: exit 1, with the fix" "1 yes yes" "$rc $(has 'rex app: TokyoNight Moon (not gruber-darker)' "$out") $(has 'theme-set --apply brings them to it' "$out")"
    echo gruber-darker > "$HOME/rex-painted"; echo vellum > "$HOME/tmux-loaded"
    out=$(ts --status 2>&1); rc=$?
    ok "T6 a tmux on another theme: exit 1" "1 yes" "$rc $(has 'tmux:    vellum (not gruber_darker)' "$out")"
    rm "$HOME/.config/terminal-theme" "$HOME/tmux-loaded"; export STUB_TMUX_DOWN=1
    out=$(ts --status 2>&1); rc=$?
    ok "T6 no file is the default; no tmux server is no fault" "0 yes yes" "$rc $(has 'theme:   gruber_darker (no file)' "$out") $(has 'tmux:    (no server)' "$out")"
    echo brand_new_theme > "$HOME/.config/terminal-theme"; : > "$STUB_LOG"
    out=$(ts --status 2>&1); rc=$?
    ok "T6 a name this checkout lacks: exit 1, says to pull" "1 yes" "$rc $(has 'pull dotfiles here' "$out")"
    ok "T6 and asks the Rex app nothing" "" "$(log)"
fi

CASE=T7; if want; then
    fresh
    ts vellum >/dev/null 2>&1
    lock="$HOME/.local/state/theme-set/lock"
    # Another apply holds the lock and, before it lets go, the file changes:
    # the waiting apply must read the file it finds then.
    lockf -k "$lock" /bin/sh -c "sleep 1.5; echo night_owl > '$HOME/.config/terminal-theme'" &
    holder=$!
    sleep 0.4
    ts --apply >/dev/null 2>&1; rc=$?
    wait "$holder"
    ok "T7 waits its turn and applies what the file names then" "0 night_owl" "$rc $(loaded)"
fi

CASE=T8; if want; then
    for m in mac mini mini2; do
        f="$REPO/launchd-$m/Library/LaunchAgents/com.qiushi.theme-watch.plist"
        x() { plutil -extract "$1" raw -o - "$f" 2>/dev/null; }
        ok "T8 $m's watcher is a valid plist" yes "$(plutil -lint -s "$f" >/dev/null 2>&1 && echo yes || echo no)"
        watch=$(x WatchPaths.0); h=${watch%/.config/terminal-theme}
        ok "T8 $m's watcher watches a home's theme file" yes "$([ "$h" != "$watch" ] && [ -n "$h" ] && echo yes || echo no)"
        ok "T8 $m's watcher watches that home's checkout of theme-set" "$h/dotfiles/scripts/.local/bin/theme-set" "$(x WatchPaths.1)"
        ok "T8 $m's watcher runs that home's theme-set --apply" "$h/.local/bin/theme-set --apply" "$(x ProgramArguments.0) $(x ProgramArguments.1)"
        ok "T8 $m's watcher runs at load" true "$(x RunAtLoad)"
        ok "T8 $m's watcher finds rex-theme, rex, tmux and jq" yes "$(case $(x EnvironmentVariables.PATH) in "$h/.local/bin:/opt/homebrew/bin:"*) echo yes ;; *) echo no ;; esac)"
    done
    ok "T8 twin carries the theme file" 1 "$(awk '/^\[home\]/{h=1;next} /^\[/{h=0} h' "$REPO/twin/.config/twin/twin.toml" | grep -c '^ *"\.config/terminal-theme",')"
    ok "T8 tmux records the theme it loaded" 1 "$(grep -c 'tmux set -g @terminal_theme "$theme"' "$REPO/tmux/.config/tmux/tmux.conf")"
fi

CASE=T9; if want; then
    # Every name theme-set accepts reaches each app that keys on it.
    pairs=$(bash -c 'eval "$(sed "/^main \"\$@\"\$/d" "$1")"; for t in "${THEMES[@]}"; do printf "%s\t%s\n" "$t" "$(rex_name "$t")"; done' _ "$TOOL")
    ok "T9 names parsed" yes "$([ "$(printf '%s\n' "$pairs" | grep -c .)" -gt 10 ] && echo yes || echo no)"
    conf="$REPO/tmux/.config/tmux/tmux.conf"
    while IFS=$'\t' read -r t r; do
        ok "T9 $t has a Ghostty theme file in the repository" yes "$([ -n "$r" ] && [ -f "$REPO/ghostty/.config/ghostty/themes/$r" ] && echo yes || echo no)"
        ok "T9 $t has a tmux arm" yes "$({ [ "$t" = gruber_darker ] || grep -qE "^ +$t\) +palette=" "$conf"; } && echo yes || echo no)"
        ok "T9 $t has a prefix t entry" yes "$(grep -qF "theme-set $t\\\"\"" "$conf" && echo yes || echo no)"
    done <<<"$pairs"
fi

# ---- rex-theme, the working tree's, over a stub rex, defaults and pgrep ----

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
    mkdir -p "$SANDBOX/rhome/.config/ghostty/themes" "$SANDBOX/Rex.app"
    export HOME="$SANDBOX/rhome" STUB_LOG="$SANDBOX/log" STUB_PLIST="$SANDBOX/app.plist"
    export STUB_CLIENTS=$LOCAL_APP REX_APP="$SANDBOX/Rex.app"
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
    : > "$STUB_LOG"
    out=$(rt "TokyoNight Moon" 2>&1); rc=$?
    ok "R1 the theme it paints already: nothing called" "0 TokyoNight Moon (already) " "$rc $out $(log)"
fi

CASE=R2; if want; then
    rfresh
    printf 'background = #011627\n' > "$HOME/.config/ghostty/themes/Night Owl"
    out=$(rt "Night Owl" 2>&1); rc=$?
    ok "R2 a missing theme is imported from the package's file" "do client:local client.theme.import path=$HOME/.config/ghostty/themes/Night Owl" "$(log)"
    ok "R2 and says so" "0 Night Owl (imported)" "$rc $out"
fi

CASE=R3; if want; then
    rfresh
    out=$(rt nowhere 2>&1); rc=$?
    ok "R3 no theme file: exit 1, nothing called" "1 " "$rc $(log)"
    ok "R3 names the file it looked for" yes "$(has "not switched (no theme file $HOME/.config/ghostty/themes/nowhere)" "$out")"
fi

CASE=R4; if want; then
    rfresh; export STUB_CLIENTS=$REMOTE_ONLY
    out=$(rt gruber-darker 2>&1); rc=$?
    ok "R4 only another machine's app attached: exit 1, nothing called" "1 " "$rc $(log)"
    ok "R4 says so" "not switched (the app is not attached to this machine's server)" "$out"
    rfresh; export STUB_NO_SERVER=1
    out=$(rt gruber-darker 2>&1); rc=$?
    ok "R4 no server: exit 1" "1 not switched (no Rex server)" "$rc $out"
    rfresh; export STUB_DO_ERR='"Change Theme…" isn'"'"'t available here right now.'
    out=$(rt gruber-darker 2>&1); rc=$?
    ok "R4 an app that refuses: exit 1, quoted" "1 not switched (Error: \"Change Theme…\" isn't available here right now.)" "$rc $out"
    rfresh; export REX_APP="$SANDBOX/no-such.app"
    ok "R4 no Rex.app: a no-op, exit 0" "not installed 0 not installed 0" "$(rt gruber-darker) $? $(rt --status gruber-darker) $?"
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
    app_settings light custom-GD custom-GD; : > "$STUB_LOG"
    rt "TokyoNight Moon" >/dev/null 2>&1
    ok "R6 in the slot its appearance paints" "defaults write com.superlogical.rex Workspace.lightThemeID -string custom-TM" "$(log)"
    : > "$STUB_LOG"
    out=$(rt nowhere 2>&1); rc=$?
    ok "R6 a theme it lacks: exit 1, nothing written" "1 " "$rc $(log)"
    ok "R6 says what to do" yes "$(has 'the app is closed and lacks nowhere; open it, then theme-set --apply' "$out")"
fi

CASE=Z1; if want; then
    ok "Z1 the real theme file is untouched" "$REAL_BEFORE" "$(HOME=$REAL_HOME real_before)"
fi

echo "----"
echo "$PASS passed, $FAIL failed${FAILED:+:$FAILED}"
[ "$FAIL" -eq 0 ]
