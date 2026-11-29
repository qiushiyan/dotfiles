#!/usr/bin/env bash
# test-theme-set.sh — the cross-machine contract of theme-set and rex-theme.
#
# theme-set: a switch writes the theme file and the Ghostty include on every
# machine twin.toml lists, this one here and the others over ssh by the
# manifest's alias, and asks each machine's rex-theme for the Ghostty name;
# --here touches this machine alone; a machine that does not answer, or
# whose older theme-set refuses --here, is named and makes the exit 1 while
# the others switch; an unknown name changes nothing anywhere; --status
# reports each machine's theme and what its Rex app paints, and exits 1 when
# they disagree; a machine the manifest does not list never reaches ssh.
#
# rex-theme: a theme the app has is chosen by its id, one it lacks is
# imported from its Ghostty file, and one with no file is left alone; with
# no app of this machine's own nothing is called; --status reads the slot
# the app's appearance selects, the system's under "system".
#
# Usage: bash test-theme-set.sh [T1 T2 … R1 …]
#
# ISOLATION. Each machine is a directory with its own HOME; the stub ssh
# runs the remote command there, under that HOME. PATH is the stubs plus
# /usr/bin:/bin, so no real tmux, rex or ssh is reachable: theme-set's tmux
# step finds no tmux, rex-theme is a logging stub in the theme-set cases and
# the working tree's script over a stub rex and defaults in the rex-theme
# cases. Z1 asserts the real ~/.config/terminal-theme is untouched.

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
ln -s "$TOOL" "$BIN/theme-set"
ln -s "$(command -v jq)" "$BIN/jq"
# Stub ssh: logs the call, refuses the hosts in STUB_DOWN, else runs the
# remote command as that host, under its HOME.
cat > "$BIN/ssh" <<'EOF'
#!/bin/bash
printf 'ssh %s\n' "$*" >> "$STUB_LOG"
while [ $# -gt 0 ]; do case $1 in -o) shift 2 ;; -*) shift ;; *) break ;; esac; done
host=$1; shift
case " ${STUB_DOWN:-} " in *" $host "*) echo "ssh: connect to host $host port 22: Operation timed out" >&2; exit 255 ;; esac
[ -d "$MACHINES/$host" ] || { echo "ssh: Could not resolve hostname $host" >&2; exit 255; }
PATH="$MACHINES/$host/bin:$PATH" HOME="$MACHINES/$host" STUB_HOST=$host exec bash -c "$*"
EOF
# Stub rex-theme for the theme-set cases: logs the call; --status reports
# the theme in the machine's rex-painted file.
cat > "$BIN/rex-theme" <<'EOF'
#!/bin/bash
printf 'rex-theme@%s %s\n' "${STUB_HOST:-local}" "$*" >> "$STUB_LOG"
if [ "$1" = --status ]; then
  p=$(cat "$HOME/rex-painted" 2>/dev/null || echo '(none)')
  [ "$p" = "$2" ] && { echo "$p"; exit 0; }; echo "$p (not $2)"; exit 1
fi
echo "$1"
EOF
chmod +x "$BIN/"*
export PATH="$BIN:/usr/bin:/bin"
export MACHINES="$SANDBOX/machines"

# fresh: three machines, each a HOME holding the working tree's twin.toml and
# its own ~/.config/machine; the test runs as mini2.
fresh() {
    rm -rf "$MACHINES" "$SANDBOX/log"; : > "$SANDBOX/log"
    export STUB_LOG="$SANDBOX/log"; unset STUB_DOWN STUB_HOST TWIN_MANIFEST
    local m
    for m in mac mini mini2; do
        mkdir -p "$MACHINES/$m/.config/twin" "$MACHINES/$m/bin"
        echo "$m" > "$MACHINES/$m/.config/machine"
        cp "$REPO/twin/.config/twin/twin.toml" "$MACHINES/$m/.config/twin/twin.toml"
    done
    export HOME="$MACHINES/mini2"
}
theme_of() { cat "$MACHINES/$1/.config/terminal-theme" 2>/dev/null || echo '(none)'; }
include_of() { cat "$MACHINES/$1/.config/ghostty/auto/theme.ghostty" 2>/dev/null | head -n 1; }
log() { cat "$STUB_LOG"; }

CASE=T1; if want; then
    fresh
    out=$(theme-set night_owl 2>&1); rc=$?
    ok "T1 exit 0" 0 "$rc"
    for m in mac mini mini2; do
        ok "T1 $m's file" night_owl "$(theme_of $m)"
        ok "T1 $m's Ghostty include" "theme = Night Owl" "$(include_of $m)"
        ok "T1 $m's rex-theme asked for the Ghostty name" yes "$(has "rex-theme@$([ $m = mini2 ] && echo local || echo $m) Night Owl" "$(log)")"
    done
    ok "T1 mac over ssh, without prompting" yes "$(has 'ssh -o ConnectTimeout=5 -o BatchMode=yes mac theme-set --here night_owl' "$(log)")"
    ok "T1 this machine never over ssh" no "$(has ' mini2 theme-set' "$(log)")"
    ok "T1 each machine's answer" yes "$(has $'mac\n  tmux:    skipped (no server)\n  rex app: Night Owl' "$out")"
    ok "T1 this machine marked" yes "$(has 'mini2 (here)' "$out")"
    ok "T1 the header names the theme" "theme → night_owl" "$(printf '%s\n' "$out" | head -n 1)"
fi

CASE=T2; if want; then
    fresh
    out=$(theme-set --here vellum 2>&1); rc=$?
    ok "T2 exit 0" 0 "$rc"
    ok "T2 this machine" vellum "$(theme_of mini2)"
    ok "T2 no other machine" '(none)' "$(theme_of mac)"
    ok "T2 no ssh" 0 "$(grep -c '^ssh ' "$STUB_LOG")"
    ok "T2 says it is this machine only" "theme → vellum (this machine)" "$(printf '%s\n' "$out" | head -n 1)"
fi

CASE=T3; if want; then
    fresh; export STUB_DOWN=mac
    out=$(theme-set gruvbox_dark 2>&1); rc=$?
    ok "T3 exit 1" 1 "$rc"
    ok "T3 names the machine and why" yes "$(has 'mac: not switched: ssh: connect to host mac port 22' "$out")"
    ok "T3 the others switch" "gruvbox_dark gruvbox_dark" "$(theme_of mini) $(theme_of mini2)"
fi

CASE=T4; if want; then
    fresh
    # mini's checkout is behind: its theme-set takes --here for a theme name.
    printf '#!/bin/bash\necho "theme-set: unknown theme $1" >&2; exit 2\n' > "$MACHINES/mini/bin/theme-set"
    chmod +x "$MACHINES/mini/bin/theme-set"
    out=$(theme-set raindrop 2>&1); rc=$?
    ok "T4 exit 1" 1 "$rc"
    ok "T4 names what it said" yes "$(has 'mini: not switched: theme-set: unknown theme --here' "$out")"
    ok "T4 says what to do" yes "$(has 'twin repos pull dotfiles there' "$out")"
    ok "T4 the others switch" "raindrop raindrop" "$(theme_of mac) $(theme_of mini2)"
fi

CASE=T5; if want; then
    fresh
    out=$(theme-set no_such_theme 2>&1); rc=$?
    ok "T5 exit 2" 2 "$rc"
    ok "T5 nothing written here" '(none)' "$(theme_of mini2)"
    ok "T5 nothing sent" 0 "$(grep -c '^ssh ' "$STUB_LOG")"
fi

CASE=T6; if want; then
    fresh
    for m in mac mini mini2; do echo gruber_darker > "$MACHINES/$m/.config/terminal-theme"; echo gruber-darker > "$MACHINES/$m/rex-painted"; done
    out=$(theme-set --status 2>&1); rc=$?
    ok "T6 agreeing machines: exit 0" 0 "$rc"
    ok "T6 one line each" 3 "$(printf '%s\n' "$out" | grep -c 'gruber_darker  rex app gruber-darker$')"
    ok "T6 no verdict line" 3 "$(printf '%s\n' "$out" | grep -c .)"
    ok "T6 in manifest order" "mac mini mini2" "$(printf '%s\n' "$out" | awk '{print $1}' | paste -sd' ' -)"
fi

CASE=T7; if want; then
    fresh
    for m in mac mini mini2; do echo gruber_darker > "$MACHINES/$m/.config/terminal-theme"; echo gruber-darker > "$MACHINES/$m/rex-painted"; done
    echo 'TokyoNight Moon' > "$MACHINES/mini/rex-painted"
    out=$(theme-set --status 2>&1); rc=$?
    ok "T7 an app painting another theme: exit 1" 1 "$rc"
    ok "T7 shows what it paints" yes "$(has 'mini   gruber_darker  rex app TokyoNight Moon (not gruber-darker)' "$out")"
    echo night_owl > "$MACHINES/mac/.config/terminal-theme"; echo 'Night Owl' > "$MACHINES/mac/rex-painted"
    out=$(theme-set --status 2>&1); rc=$?
    ok "T7 machines on two themes: exit 1" 1 "$rc"
    ok "T7 says they disagree" yes "$(has 'the machines disagree' "$out")"
fi

CASE=T8; if want; then
    fresh
    for m in mac mini; do echo gruber_darker > "$MACHINES/$m/.config/terminal-theme"; done
    for m in mac mini mini2; do echo gruber-darker > "$MACHINES/$m/rex-painted"; done
    out=$(theme-set --status 2>&1); rc=$?
    ok "T8 no file is the default, and agrees: exit 0" 0 "$rc"
    ok "T8 and says there is no file" yes "$(has 'mini2  gruber_darker (no file)  rex app gruber-darker' "$out")"
    export STUB_DOWN=mini
    out=$(theme-set --status 2>&1); rc=$?
    ok "T8 a machine that does not answer: exit 1" 1 "$rc"
    ok "T8 is named" yes "$(has 'mini   no report: ssh: connect to host mini' "$out")"
fi

CASE=T9; if want; then
    fresh
    echo elsewhere > "$HOME/.config/machine"
    out=$(theme-set forest_night 2>&1); rc=$?
    ok "T9 an unlisted machine: exit 0" 0 "$rc"
    ok "T9 switches here" forest_night "$(theme_of mini2)"
    ok "T9 reaches no one" 0 "$(grep -c '^ssh ' "$STUB_LOG")"
    ok "T9 and says so" yes "$(has 'it alone was reached' "$out")"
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
# from STUB_STYLE.
cat > "$RBIN/defaults" <<'EOF'
#!/bin/bash
case "$*" in
  "export com.superlogical.rex -") cat "$STUB_PLIST" ;;
  "read -g AppleInterfaceStyle") [ -n "${STUB_STYLE:-}" ] && echo "$STUB_STYLE" || exit 1 ;;
  *) exit 1 ;;
esac
EOF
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
    unset STUB_NO_SERVER STUB_DO_ERR STUB_STYLE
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

CASE=Z1; if want; then
    ok "Z1 the real theme file is untouched" "$REAL_BEFORE" "$(HOME=$REAL_HOME real_before)"
fi

echo "----"
echo "$PASS passed, $FAIL failed${FAILED:+:$FAILED}"
[ "$FAIL" -eq 0 ]
