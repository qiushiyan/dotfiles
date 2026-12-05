#!/usr/bin/env bash
# test-agy-statusline.sh — agy-statusline, Antigravity CLI's stacked status
# line matching the first row of Claude Code's statusline.
#
# Usage: bash test-agy-statusline.sh [A1 A3 ...]
#
# What this pins:
#   A1  ~/dev repo path stripping, branch, ctx%, staged/diff/untracked counts
#   A2  linked worktree resolves to main checkout with nf-fa-clone glyph
#   A3  context percentage tiers (<50, 50-74, 75-89, >=90), rounding,
#       current_usage fallback, and pre-first-response 0%
#   A4  spaces in path, ~/ shortening outside ~/dev, .cwd fallback
#   A5  greedy width wrapping driven by terminal_width
#   A6  live ~/.config/terminal-theme palette + unknown-theme fallback
#   A7  empty/invalid JSON exits non-zero
#
# ISOLATION. Runs the working tree's script, palette and display-path library
# against local git repos under a temporary HOME with TERMINAL_THEME and
# COLUMNS stripped, so nothing reads or writes live user config.

set -uo pipefail

REPO="$(cd "$(dirname "$0")/../../../../.." && pwd -P)"
SCRIPT="$REPO/scripts/.local/bin/agy-statusline"
PALETTE="$REPO/claude/.claude/commands/statusline-palette.sh"
DISPLAY_LIB="$REPO/tmux/.config/tmux/scripts/lib/display-path.sh"

PASS=0; FAIL=0; FAILED=""
SANDBOX_RAW=$(mktemp -d /tmp/agy-statusline-test.XXXXXX)
SANDBOX="$(cd "$SANDBOX_RAW" && pwd -P)"
cleanup() {
    [ -n "${KEEP:-}" ] && { echo "kept $SANDBOX"; return; }
    case "$SANDBOX" in /private/tmp/agy-statusline-test.*|/tmp/agy-statusline-test.*) rm -rf "$SANDBOX" ;; esac
}
trap cleanup EXIT

ok() {  # ok <name> <expected> <actual>
    if [ "$2" = "$3" ]; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    expected: %q\n    actual:   %q\n' "$1" "$2" "$3"; fi
}

want() { [ ${#ONLY[@]} -eq 0 ] && return 0; case " ${ONLY[*]} " in *" $CASE "*) return 0;; esac; return 1; }
ONLY=("$@")

strip_ansi() {
    sed $'s/\033\\[[0-9;]*m//g'
}

run_sl() {  # run_sl <home> <json> -> prints stdout; stderr goes to $SANDBOX/err
    local home=$1 json=$2
    printf '%s' "$json" | env -u TERMINAL_THEME -u COLUMNS \
        HOME="$home" \
        AGY_STATUSLINE_PALETTE="$PALETTE" \
        AGY_STATUSLINE_DISPLAY_PATH="$DISPLAY_LIB" \
        bash "$SCRIPT" 2>"$SANDBOX/err"
}

init_repo() {  # init_repo <dir>
    local dir=$1
    mkdir -p "$dir"
    git -C "$dir" init -q -b main
    git -C "$dir" config user.email test@example.com
    git -C "$dir" config user.name Test
    printf 'one\ntwo\n' > "$dir/a.txt"
    git -C "$dir" add a.txt
    git -C "$dir" commit -q -m init
}

# A1: ~/dev repo with staged, unstaged diff and untracked files
CASE=A1; if want; then
    H="$SANDBOX/a1"
    mkdir -p "$H/.config"
    printf 'vitesse_light_soft\n' > "$H/.config/terminal-theme"
    init_repo "$H/dev/myrepo"
    printf 'one\nchanged\nadded\n' > "$H/dev/myrepo/a.txt"
    printf 'staged\n' > "$H/dev/myrepo/b.txt"
    git -C "$H/dev/myrepo" add b.txt
    printf 'new\n' > "$H/dev/myrepo/c.txt"
    out=$(run_sl "$H" "{\"workspace\":{\"current_dir\":\"$H/dev/myrepo\"},\"context_window\":{\"used_percentage\":14.6,\"context_window_size\":512000},\"terminal_width\":120}")
    plain=$(printf '%s' "$out" | strip_ansi)
    ok "A1 dev path, branch, rounded ctx% and git counts" \
        "myrepo | main | 15% | +1 +3 -1 ?1" "$plain"
fi

# A2: linked worktree shows main checkout with nf-fa-clone glyph
CASE=A2; if want; then
    H="$SANDBOX/a2"
    mkdir -p "$H/.config" "$H/dev/.worktrees/myrepo"
    printf 'gruber_darker\n' > "$H/.config/terminal-theme"
    init_repo "$H/dev/myrepo"
    git -C "$H/dev/myrepo" worktree add -q -b feat/foo "$H/dev/.worktrees/myrepo/feat-foo"
    out=$(run_sl "$H" "{\"workspace\":{\"current_dir\":\"$H/dev/.worktrees/myrepo/feat-foo\"},\"context_window\":{\"used_percentage\":22.1},\"terminal_width\":120}")
    plain=$(printf '%s' "$out" | strip_ansi)
    ok "A2 linked worktree path and branch" \
        $'\xef\x89\x8d myrepo | feat/foo | 22%' "$plain"
fi

# A3: context percentage severity tiers, fallback calculation and null usage
CASE=A3; if want; then
    H="$SANDBOX/a3"
    mkdir -p "$H/.config" "$H/work"
    printf 'gruber_darker\n' > "$H/.config/terminal-theme"
    p55=$(run_sl "$H" "{\"workspace\":{\"current_dir\":\"$H/work\"},\"context_window\":{\"used_percentage\":55}}" | strip_ansi)
    p80=$(run_sl "$H" "{\"workspace\":{\"current_dir\":\"$H/work\"},\"context_window\":{\"used_percentage\":80}}" | strip_ansi)
    p92=$(run_sl "$H" "{\"workspace\":{\"current_dir\":\"$H/work\"},\"context_window\":{\"used_percentage\":92}}" | strip_ansi)
    pfb=$(run_sl "$H" "{\"workspace\":{\"current_dir\":\"$H/work\"},\"context_window\":{\"context_window_size\":1000,\"current_usage\":{\"input_tokens\":400,\"output_tokens\":100,\"cache_read_input_tokens\":150,\"cache_creation_input_tokens\":0}}}" | strip_ansi)
    p0=$(run_sl "$H" "{\"workspace\":{\"current_dir\":\"$H/work\"},\"context_window\":{\"context_window_size\":512000,\"current_usage\":null}}" | strip_ansi)
    ok "A3a 55% tier" "~/work | 55%" "$p55"
    ok "A3b 80% ctx:high tier" "~/work | ctx:high 80%" "$p80"
    ok "A3c 92% warning tier" "~/work | ⚠ ctx:92%" "$p92"
    ok "A3d current_usage fallback (65%)" "~/work | 65%" "$pfb"
    ok "A3e pre-first-response 0%" "~/work | 0%" "$p0"
fi

# A4: path with spaces and .cwd fallback when .workspace is absent
CASE=A4; if want; then
    H="$SANDBOX/a4"
    mkdir -p "$H/.config" "$H/my project dir"
    printf 'gruber_darker\n' > "$H/.config/terminal-theme"
    plain=$(run_sl "$H" "{\"cwd\":\"$H/my project dir\",\"context_window\":{\"used_percentage\":7}}" | strip_ansi)
    ok "A4 spaces in path with .cwd fallback" "~/my project dir | 7%" "$plain"
fi

# A5: greedy wrapping driven by terminal_width
CASE=A5; if want; then
    H="$SANDBOX/a5"
    mkdir -p "$H/.config"
    printf 'gruber_darker\n' > "$H/.config/terminal-theme"
    init_repo "$H/dev/very-long-project-name"
    plain=$(run_sl "$H" "{\"workspace\":{\"current_dir\":\"$H/dev/very-long-project-name\"},\"context_window\":{\"used_percentage\":12},\"terminal_width\":28}" | strip_ansi)
    expected=$'very-long-project-name\nmain | 12%'
    ok "A5 wraps when terminal_width is tight" "$expected" "$plain"
fi

# A6: theme palette switching and unknown-theme fallback
CASE=A6; if want; then
    H="$SANDBOX/a6"
    mkdir -p "$H/.config" "$H/work"
    printf 'vitesse_light_soft\n' > "$H/.config/terminal-theme"
    v_out=$(run_sl "$H" "{\"workspace\":{\"current_dir\":\"$H/work\"},\"context_window\":{\"used_percentage\":10}}")
    case "$v_out" in
        *$'\033[38;2;41;106;163m'*) has_v=yes ;;
        *) has_v=no ;;
    esac
    ok "A6a reads active terminal-theme palette" "yes" "$has_v"

    printf 'no_such_theme\n' > "$H/.config/terminal-theme"
    fb_out=$(run_sl "$H" "{\"workspace\":{\"current_dir\":\"$H/work\"},\"context_window\":{\"used_percentage\":10}}")
    err=$(cat "$SANDBOX/err")
    case "$fb_out" in
        *$'\033[38;2;150;166;200m'*) has_fb=yes ;;
        *) has_fb=no ;;
    esac
    ok "A6b unknown theme falls back to gruber_darker" "yes" "$has_fb"
    ok "A6c unknown theme warns on stderr" "agy-statusline: unknown theme 'no_such_theme'" "$err"
fi

# A7: invalid or empty JSON exits non-zero
CASE=A7; if want; then
    H="$SANDBOX/a7"
    mkdir -p "$H"
    run_sl "$H" "" >/dev/null; rc_empty=$?
    run_sl "$H" "{not-json" >/dev/null; rc_bad=$?
    ok "A7a empty input exits 1" "1" "$rc_empty"
    ok "A7b invalid JSON exits 1" "1" "$rc_bad"
fi

echo "$PASS passed, $FAIL failed${FAILED:+ ($FAILED )}"
[ "$FAIL" -eq 0 ]
