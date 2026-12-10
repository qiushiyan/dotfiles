#!/usr/bin/env bash
# A Rex pane copies through its terminal and this pasteboard, refusing oversize; links go to `rex open` then copy; at the screen, pbcopy and open.
# covers: scripts/.local/bin/toclip scripts/.local/bin/browser-clip
#
# Usage: bash test-toclip.sh [K1 K15 ...]
#
# A Rex pane carries the SSH variables of whatever shell started the server,
# with or without them: its copies go through the terminal either way, which
# Rex hands to the app showing the pane, and land on this machine's
# pasteboard too, for what reads it, as nvim's p does (K15, K17); a copy too
# large for the terminal is refused outright, since the viewer may be
# elsewhere (K16). toclip's tmux routing is legacy and untested here.
#
# ISOLATION. pbcopy, open and rex are stubs on PATH that record what they
# were given, and TMUX, SSH and REX variables are unset. A Rex case runs
# toclip under script(1), whose pty stands in for the pane's terminal and
# keeps what was sent to it, so a misrouted copy lands in the sandbox rather
# than in the terminal running the suite. K8 asserts the real pasteboard
# holds none of this suite's payloads (a hash of it would flip on any copy
# made by hand or by another suite while this one runs).

set -uo pipefail

TOCLIP="$(cd "$(dirname "$0")/../../../bin" && pwd)/toclip"
BROWSER_CLIP="$(dirname "$TOCLIP")/browser-clip"
PASS=0; FAIL=0; FAILED=""

SANDBOX=$(mktemp -d /tmp/toclip-test.XXXXXX)
# KEEP=1 leaves the sandbox (typescripts included) for inspection.
cleanup() { [ -n "${KEEP:-}" ] && { echo "kept $SANDBOX"; return; }; rm -rf "${SANDBOX:-}"; }
trap cleanup EXIT

ok() {  # ok <name> <expected> <actual>
    if [ "$2" = "$3" ]; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$1" "$2" "$3"; fi
}

want() { [ ${#ONLY[@]} -eq 0 ] && return 0; case " ${ONLY[*]} " in *" $CASE "*) return 0;; esac; return 1; }
ONLY=("$@")

mkdir -p "$SANDBOX/bin"
# pbcopy records the bytes and the locale it ran under: without a UTF-8 one
# the real pbcopy mangles non-ASCII text.
cat > "$SANDBOX/bin/pbcopy" <<EOF
#!/bin/sh
printf '%s' "\${LANG:-}" > "$SANDBOX/pbcopy.lang"
cat > "$SANDBOX/pbcopy.out"
EOF
cat > "$SANDBOX/bin/open" <<EOF
#!/bin/sh
printf '%s\n' "\$*" >> "$SANDBOX/open.out"
EOF
# rex: browser-clip's `rex open` in a Rex pane, recorded, or failing as
# REX_OPEN_FAIL says; no server is reached and nothing opens.
cat > "$SANDBOX/bin/rex" <<EOF
#!/bin/sh
[ "\$1" = open ] || exit 2
[ -n "\${REX_OPEN_FAIL:-}" ] && exit 1
shift; printf '%s\n' "\$*" >> "$SANDBOX/rex-open.out"
EOF
chmod +x "$SANDBOX/bin/pbcopy" "$SANDBOX/bin/open" "$SANDBOX/bin/rex"
export PATH="$SANDBOX/bin:$PATH"
unset TMUX TMUX_PANE SSH_CONNECTION SSH_TTY REX_BLOCK LANG LC_ALL

# Every payload a case copies; K8 checks the real pasteboard holds none.
PAYLOADS=()
fresh() { rm -f "$SANDBOX"/pbcopy.* "$SANDBOX"/open.out "$SANDBOX"/rex-open.out "$SANDBOX"/ts.*; }
# tmux-free terminal writes: ESC ] 52 ; c ; data
osc52_in() { grep -ac "$(printf '\033')]52;[a-z]*;$(printf %s "$2" | base64)" "$SANDBOX/ts.$1" 2>/dev/null || true; }
pbcopied() { cat "$SANDBOX/pbcopy.out" 2>/dev/null; }
opened() { cat "$SANDBOX/open.out" 2>/dev/null; }
# rex <name> <cmd...>: run as from a Rex pane on a pty whose output lands in
# ts.<name> for osc52_in. Returns the command's status.
rex() { local name=$1; shift; ( REX_BLOCK=block:test script -q "$SANDBOX/ts.$name" "$@" < /dev/null > /dev/null 2>&1 ); }
# rex_detached <name> <cmd...>: as rex, but the command has no controlling
# terminal, as when Claude Code runs $BROWSER for a link click; only its parent
# holds the pty.
rex_detached() {
    local name=$1; shift
    rex "$name" /bin/sh -c 'perl -MPOSIX -e "setsid() >= 0 or die qq(setsid: \$!\n); exec @ARGV" "$@"; exit $?' sh "$@"
}

CASE=K1; if want; then
    # A failed `cmd | toclip` must not clear the clipboard.
    fresh
    printf '' | "$TOCLIP" -q 2>/dev/null; ok "K1 empty input fails" 1 "$?"
    ok "K1 empty input copies nothing" "" "$(pbcopied)"
fi

CASE=K2; if want; then
    fresh; PAYLOADS+=(plain)
    printf 'plain' | "$TOCLIP" -q
    ok "K2 outside ssh and Rex: pbcopy" "plain" "$(pbcopied)"
fi

CASE=K7; if want; then
    # Bytes survive: multibyte text and trailing newlines, under a UTF-8 locale.
    fresh; PAYLOADS+=("$(printf 'héllo 中文\n\n')")
    printf 'héllo 中文\n\n' | "$TOCLIP" -q
    ok "K7 bytes preserved" "$(printf 'héllo 中文\n\n' | shasum)" "$(shasum < "$SANDBOX/pbcopy.out")"
    ok "K7 pbcopy runs under a UTF-8 locale" yes "$(case $(cat "$SANDBOX/pbcopy.lang" 2>/dev/null) in *UTF-8) echo yes ;; *) echo no ;; esac)"
fi

CASE=K12; if want; then
    fresh; PAYLOADS+=('https://github.com/o/r/tree/main')
    "$BROWSER_CLIP" 'https://github.com/o/r/tree/main'
    ok "K12 outside ssh and Rex: opened here" "https://github.com/o/r/tree/main" "$(opened)"
fi

CASE=K15; if want; then
    # Whatever SSH variables the server handed the pane, a copy goes through
    # the terminal, and onto this machine's pasteboard too, for nvim's p.
    fresh; PAYLOADS+=(rex-with-ssh rex-without-ssh)
    SSH_CONNECTION='10.0.0.1 1 10.0.0.2 22' rex rex-ssh "$TOCLIP" -q 'rex-with-ssh'
    ok "K15 server started over ssh: succeeds" 0 "$?"
    rex rex-bare "$TOCLIP" -q 'rex-without-ssh'
    ok "K15 server started locally: succeeds" 0 "$?"
    ok "K15 server started over ssh: OSC 52 to the pane" 1 "$(osc52_in rex-ssh rex-with-ssh)"
    ok "K15 server started locally: OSC 52 to the pane" 1 "$(osc52_in rex-bare rex-without-ssh)"
    ok "K15 this machine's pasteboard too" "rex-without-ssh" "$(pbcopied)"
fi

CASE=K16; if want; then
    # Too large for the terminal: refused, since the pane's viewer may be on
    # another machine than this pasteboard.
    fresh; PAYLOADS+=(too-big)
    rex rex-big env TOCLIP_OSC52_MAX=4 "$TOCLIP" -q 'too-big' 2> /dev/null
    ok "K16 Rex oversize fails" 1 "$?"
    ok "K16 Rex oversize leaves this machine's pasteboard alone" "" "$(pbcopied)"
    ok "K16 Rex oversize not emitted" 0 "$(osc52_in rex-big too-big)"
fi

CASE=K17; if want; then
    fresh; PAYLOADS+=('https://github.com/o/r/pull/3' 'https://github.com/o/r/pull/4')
    rex_detached rex-url "$BROWSER_CLIP" 'https://github.com/o/r/pull/3'
    ok "K17 Rex URL from a detached opener: succeeds" 0 "$?"
    ok "K17 Rex URL: handed to rex open" "https://github.com/o/r/pull/3" "$(cat "$SANDBOX/rex-open.out" 2>/dev/null)"
    ok "K17 Rex URL: not opened here" "" "$(opened)"
    ok "K17 Rex URL: not copied" "" "$(pbcopied)"
    fresh
    REX_OPEN_FAIL=1 rex_detached rex-url2 "$BROWSER_CLIP" 'https://github.com/o/r/pull/4'
    ok "K17 Rex URL rex open fails: succeeds" 0 "$?"
    ok "K17 Rex URL rex open fails: OSC 52 to the pane" 1 "$(osc52_in rex-url2 https://github.com/o/r/pull/4)"
    ok "K17 Rex URL rex open fails: this machine's pasteboard too" "https://github.com/o/r/pull/4" "$(pbcopied)"
fi

CASE=K8; if want; then
    real=$(/usr/bin/pbpaste 2>/dev/null)
    leaked=no
    for p in ${PAYLOADS[@]+"${PAYLOADS[@]}"}; do [ "$real" = "$p" ] && leaked="yes: $p"; done
    ok "K8 the real pasteboard holds no payload of this suite" no "$leaked"
fi

printf '\n%d passed, %d failed%s\n' "$PASS" "$FAIL" "${FAILED:+ ($FAILED )}"
[ "$FAIL" -eq 0 ]
