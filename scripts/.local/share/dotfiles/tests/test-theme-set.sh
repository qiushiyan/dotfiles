#!/usr/bin/env bash
# A switch writes the file and switches this machine's Rex app; failures exit 1 and --apply repairs; watchers and twin carry it; Pi settings survive.
# covers: scripts/.local/bin/theme-set rex/.local/bin/rex-theme scripts/.local/bin/pi-theme
# covers: launchd-*/Library/LaunchAgents/com.qiushi.theme-watch.plist twin/.config/twin/twin.toml ghostty/.config/ghostty/themes/*
#
# Usage: bash test-theme-set.sh [T1 T3 … R1 …]
#
# ISOLATION. HOME is a temporary directory. PATH is the stubs plus
# /usr/bin:/bin, so no real tmux, rex, rex-theme or pi is reachable: the
# theme-set cases log calls to a stub rex-theme, and the rex-theme cases run
# the working tree's script over a stub rex, defaults and pgrep. Z1 asserts
# the real ~/.config/terminal-theme and Pi settings are untouched.

set -uo pipefail

REPO="$(cd "$(dirname "$0")/../../../../.." && pwd)"
TOOL="$REPO/scripts/.local/bin/theme-set"
REX_THEME="$REPO/rex/.local/bin/rex-theme"
PI_THEME="$REPO/scripts/.local/bin/pi-theme"
PASS=0; FAIL=0; FAILED=""

SANDBOX=$(mktemp -d "${TMPDIR:-/tmp}/theme-set-test.XXXXXX")
[ -n "$SANDBOX" ] && [ -d "$SANDBOX" ] || { echo "no sandbox"; exit 1; }
cd "$SANDBOX" || exit 1
real_before() { cat "$HOME/.config/terminal-theme" 2>/dev/null | shasum; }
real_pi_before() { cat "$HOME/.pi/agent/settings.json" "$HOME/.pi/agent/themes/terminal.json" 2>/dev/null | shasum; }
REAL_HOME=$HOME
REAL_BEFORE=$(real_before)
REAL_PI_BEFORE=$(real_pi_before)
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
# Stub rex-theme: logs the call; fails with STUB_REX_FAIL.
cat > "$BIN/rex-theme" <<'EOF'
#!/bin/bash
printf 'rex-theme %s\n' "$*" >> "$STUB_LOG"
[ -z "${STUB_REX_FAIL:-}" ] || { echo "not switched (the app refused)"; exit 1; }
echo "$1"
EOF
chmod +x "$BIN/"*
export PATH="$BIN:/usr/bin:/bin"

fresh() {
    rm -rf "$SANDBOX/home" "$SANDBOX/log"; mkdir -p "$SANDBOX/home/.config"; : > "$SANDBOX/log"
    export HOME="$SANDBOX/home" STUB_LOG="$SANDBOX/log"
    unset STUB_REX_FAIL
}
file() { cat "$HOME/.config/terminal-theme" 2>/dev/null || echo '(none)'; }
log() { cat "$STUB_LOG"; }
ts() { bash "$TOOL" "$@"; }

CASE=T1; if want; then
    fresh
    echo vellum > "$HOME/.config/terminal-theme"
    out=$(ts night_owl 2>&1); rc=$?
    ok "T1 exit 0" 0 "$rc"
    ok "T1 the file" night_owl "$(file)"
    ok "T1 rex-theme asked for the Ghostty name" yes "$(has 'rex-theme Night Owl' "$(log)")"
fi

CASE=T3; if want; then
    fresh; export STUB_REX_FAIL=1
    out=$(ts raindrop 2>&1); rc=$?
    ok "T3 a Rex app that could not be switched: exit 1" 1 "$rc"
    ok "T3 the file still switched" raindrop "$(file)"
    unset STUB_REX_FAIL; : > "$STUB_LOG"
    out=$(ts --apply 2>&1); rc=$?
    ok "T3 --apply repairs it" "0 yes" "$rc $(has 'rex-theme raindrop' "$(log)")"
fi

CASE=T4; if want; then
    fresh
    out=$(ts no_such_theme 2>&1); rc=$?
    ok "T4 unknown: exit 2" 2 "$rc"
    ok "T4 nothing written" '(none)' "$(file)"
    ok "T4 nothing called" "" "$(log)"
fi

CASE=T5; if want; then
    fresh
    echo tokyo_night_moon > "$HOME/.config/terminal-theme"     # as a sync tool lands it
    out=$(ts --apply 2>&1); rc=$?
    ok "T5 a file that changed under it: exit 0" 0 "$rc"
    ok "T5 brings the Rex app to it" yes "$(has 'rex-theme TokyoNight Moon' "$(log)")"
fi

CASE=T8; if want; then
    for m in mac mini mini2; do
        f="$REPO/launchd-$m/Library/LaunchAgents/com.qiushi.theme-watch.plist"
        x() { plutil -extract "$1" raw -o - "$f" 2>/dev/null; }
        watch=$(x WatchPaths.0); h=${watch%/.config/terminal-theme}
        ok "T8 $m's watcher watches a home's theme file" yes "$([ "$h" != "$watch" ] && [ -n "$h" ] && echo yes || echo no)"
        ok "T8 $m's watcher watches that home's checkout of theme-set" "$h/dotfiles/scripts/.local/bin/theme-set" "$(x WatchPaths.1)"
        ok "T8 $m's watcher runs that home's theme-set --apply" "$h/.local/bin/theme-set --apply" "$(x ProgramArguments.0) $(x ProgramArguments.1)"
        ok "T8 $m's watcher runs at load" true "$(x RunAtLoad)"
        ok "T8 $m's watcher finds rex-theme and jq" yes "$(case $(x EnvironmentVariables.PATH) in "$h/.local/bin:/opt/homebrew/bin:"*) echo yes ;; *) echo no ;; esac)"
    done
    ok "T8 twin carries the theme file" 1 "$(awk '/^\[home\]/{h=1;next} /^\[/{h=0} h' "$REPO/twin/.config/twin/twin.toml" | grep -c '^ *"\.config/terminal-theme",')"
fi

CASE=T9; if want; then
    # Every name theme-set accepts has the Ghostty theme file the Rex import
    # and Pi's palette read.
    pairs=$(bash -c 'eval "$(sed "/^main \"\$@\"\$/d" "$1")"; for t in "${THEMES[@]}"; do printf "%s\t%s\n" "$t" "$(rex_name "$t")"; done' _ "$TOOL")
    ok "T9 names parsed" yes "$([ "$(printf '%s\n' "$pairs" | grep -c .)" -gt 10 ] && echo yes || echo no)"
    while IFS=$'\t' read -r t r; do
        ok "T9 $t has a Ghostty theme file in the repository" yes "$([ -n "$r" ] && [ -f "$REPO/ghostty/.config/ghostty/themes/$r" ] && echo yes || echo no)"
    done <<<"$pairs"
fi

# ---- rex-theme, the working tree's, over a stub rex, defaults and pgrep ----

RBIN="$SANDBOX/rbin"
mkdir -p "$RBIN"
ln -s "$(command -v jq)" "$RBIN/jq"
# Stub rex: whoami succeeds; client ls lists the clients in STUB_CLIENTS;
# `-C ID do …` logs and fails with STUB_DO_ERR.
cat > "$RBIN/rex" <<'EOF'
#!/bin/bash
args=(); client=""
while [ $# -gt 0 ]; do case $1 in --autostart=*) shift ;; --timeout) shift 2 ;; -C) client=$2; shift 2 ;; *) args+=("$1"); shift ;; esac; done
case ${args[0]} in
  whoami) ;;
  client) printf '%s\n' "${STUB_CLIENTS}" ;;
  do) printf 'do %s %s\n' "$client" "${args[*]:1}" >> "$STUB_LOG"
      [ -z "${STUB_DO_ERR:-}" ] || { echo "Error: $STUB_DO_ERR" >&2; exit 1; } ;;
esac
EOF
# Stub defaults: the app's settings from STUB_PLIST. Stub pgrep: the app runs.
cat > "$RBIN/defaults" <<'EOF'
#!/bin/bash
case "$*" in
  "export com.superlogical.rex -") cat "$STUB_PLIST" ;;
  *) exit 1 ;;
esac
EOF
printf '#!/bin/bash\nexit 0\n' > "$RBIN/pgrep"
chmod +x "$RBIN/"*

# Another machine's app listed first: picking the first app client, not the
# one on the unix socket, switches the wrong machine's app.
LOCAL_APP='{"clients":[{"client_id":"client:remote","info":{"kind":"app"},"principal":{"transport":"tailscale"}},{"client_id":"client:local","info":{"kind":"app"},"principal":{"transport":"unix"}}]}'

# app_settings: the app's settings in dark appearance, painting TokyoNight
# Moon, with two imported themes, customThemes as the data blob the real app
# stores.
app_settings() {
    /usr/bin/python3 -I - "$STUB_PLIST" <<'EOF'
import json, plistlib, sys
themes = [{"id": "custom-GD", "name": "gruber-darker"}, {"id": "custom-TM", "name": "TokyoNight Moon"}]
p = {"Workspace.customThemes": json.dumps(themes).encode(), "Workspace.darkThemeID": "custom-TM",
     "Workspace.lightThemeID": "sunlit-parchment", "Workspace.appearance": "dark"}
plistlib.dump(p, open(sys.argv[1], "wb"))
EOF
}

rfresh() {
    rm -rf "$SANDBOX/rhome" "$SANDBOX/log"; : > "$SANDBOX/log"
    mkdir -p "$SANDBOX/rhome/.config/ghostty/themes" "$SANDBOX/Rex.app"
    export HOME="$SANDBOX/rhome" STUB_LOG="$SANDBOX/log" STUB_PLIST="$SANDBOX/app.plist"
    export STUB_CLIENTS=$LOCAL_APP REX_APP="$SANDBOX/Rex.app"
    unset STUB_DO_ERR
    app_settings
}
rt() { PATH="$RBIN:/usr/bin:/bin" bash "$REX_THEME" "$@"; }

CASE=R1; if want; then
    rfresh
    out=$(rt gruber-darker 2>&1); rc=$?
    ok "R1 exit 0" 0 "$rc"
    ok "R1 an imported theme is chosen by its id, on this machine's app" "do client:local client.theme.change name=custom-GD" "$(log)"
fi

CASE=R2; if want; then
    rfresh
    printf 'background = #011627\n' > "$HOME/.config/ghostty/themes/Night Owl"
    out=$(rt "Night Owl" 2>&1); rc=$?
    ok "R2 a missing theme is imported from the package's file" "0 do client:local client.theme.import path=$HOME/.config/ghostty/themes/Night Owl" "$rc $(log)"
fi

CASE=R4; if want; then
    # theme-set reports and --apply retries only because this exits 1.
    rfresh; export STUB_DO_ERR='"Change Theme…" isn'"'"'t available here right now.'
    out=$(rt gruber-darker 2>&1); rc=$?
    ok "R4 an app that refuses: exit 1, not switched" "1 yes" "$rc $(has 'not switched' "$out")"
fi

# ---- pi-theme, the working tree's, over a sandbox HOME and fixture generator ----

NODE_BIN="$(PATH="/opt/homebrew/bin:/usr/local/bin:$PATH" command -v node 2>/dev/null || true)"
PBIN="$SANDBOX/pbin"
mkdir -p "$PBIN"
[ -n "$NODE_BIN" ] && ln -s "$NODE_BIN" "$PBIN/node"
FAKE_PI_PKG="$SANDBOX/fake-pi-pkg"
mkdir -p "$FAKE_PI_PKG/dist/modes/interactive/theme"
cat > "$FAKE_PI_PKG/package.json" <<'EOF'
{"name":"@earendil-works/pi-coding-agent","version":"1.7.0","type":"module"}
EOF
cat > "$FAKE_PI_PKG/dist/modes/interactive/theme/system-theme.js" <<'EOF'
const toHex = ({ r, g, b }) => "#" + [r, g, b].map((v) => v.toString(16).padStart(2, "0")).join("");
export function generateSystemThemeColors({ background, palette }) {
  const lum = (0.299 * background.r + 0.587 * background.g + 0.114 * background.b) / 255;
  return {
    appearance: lum > 0.5 ? "light" : "dark",
    colors: { accent: toHex(palette[5]), text: "", error: toHex(palette[1]) },
    dim: [],
  };
}
EOF

write_ghostty_fixture() {
    local dst="$1" bg="$2" fg="$3" accent="$4"
    {
        printf 'background = %s\nforeground = %s\n' "$bg" "$fg"
        for i in $(seq 0 15); do
            if [ "$i" -eq 5 ]; then printf 'palette = 5=%s\n' "$accent"
            else printf 'palette = %d=#112233\n' "$i"; fi
        done
    } > "$dst"
}

pfresh() {
    rm -rf "$SANDBOX/phome"
    mkdir -p "$SANDBOX/phome/.pi/agent" "$SANDBOX/phome/.config/ghostty/themes"
    export HOME="$SANDBOX/phome"
    printf '{"theme":"dark","defaultProvider":"openrouter","packages":["npm:pi-credits"]}\n' > "$HOME/.pi/agent/settings.json"
    write_ghostty_fixture "$HOME/.config/ghostty/themes/light-fixture" "f1f0e9" "393a34" "#a13865"
    write_ghostty_fixture "$HOME/.config/ghostty/themes/dark-fixture" "#181818" "#e4e4ef" "#9e95c7"
}
pt() { PATH="$PBIN:/usr/bin:/bin" PI_PKG_ROOT="$FAKE_PI_PKG" bash "$PI_THEME" "$@"; }

if [ -n "$NODE_BIN" ]; then
CASE=P1; if want; then
    pfresh
    out=$(pt light-fixture 2>&1); rc=$?
    ok "P1 switch exit 0" 0 "$rc"
    ok "P1 terminal.json written" terminal "$(jq -r .name "$HOME/.pi/agent/themes/terminal.json" 2>/dev/null)"
    ok "P1 settings.json selects terminal and preserves other keys" "terminal openrouter npm:pi-credits" \
        "$(jq -r '[.theme, .defaultProvider, .packages[0]] | join(" ")' "$HOME/.pi/agent/settings.json")"
fi

CASE=P4; if want; then
    pfresh
    printf '{not-json\n' > "$HOME/.pi/agent/settings.json"
    out=$(pt light-fixture 2>&1); rc=$?
    ok "P4 invalid settings.json refused without clobbering" "1 yes {not-json" "$rc $(has 'not switched' "$out") $(cat "$HOME/.pi/agent/settings.json")"
fi
fi

CASE=Z1; if want; then
    ok "Z1 the real theme file is untouched" "$REAL_BEFORE" "$(HOME=$REAL_HOME real_before)"
    ok "Z1 the real Pi settings and theme are untouched" "$REAL_PI_BEFORE" "$(HOME=$REAL_HOME real_pi_before)"
fi

echo "----"
echo "$PASS passed, $FAIL failed${FAILED:+:$FAILED}"
[ "$FAIL" -eq 0 ]
