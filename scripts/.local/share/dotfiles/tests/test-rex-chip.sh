#!/usr/bin/env bash
# A Rex-pane statusline render sets the header chip once per change, keeping the pane's own name, with right account, live quota, throttled refresher, and line.
# covers: rex/.local/bin/rex-chip claude/.claude/commands/statusline-*.sh claude/.claude/commands/claude-quota-refresh.sh
#
# Usage: bash test-rex-chip.sh [K1 K3 ...]     # requires jq and git
#
# ISOLATION. A throwaway HOME holds the state directory, the quota cache and a
# stub `rex` that records each call and keeps the block's label in a file;
# rex-chip reaches Rex only through $HOME/.local/bin/rex, so the stub is the
# only server there is. The statusline and the tools are the working tree's.
# REX_*, CLAUDE_PID and XDG_STATE_HOME are stripped from every command.
# The quota refresher is off (CLAUDE_CTX_REFRESH_CMD=) except in K15, which
# points it at a stub, and K16, which runs the real one against a fake
# `headroom` at the head of PATH; their lanes are fake names, so Z1 can say
# none reached the real ~/.cache/claude-ctx.

set -uo pipefail
unset CLAUDE_PID

HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../../../.." && pwd)"
STATUSLINE="$REPO/claude/.claude/commands/statusline-command.sh"
REFRESHER="$REPO/claude/.claude/commands/claude-quota-refresh.sh"
CHIP="$REPO/rex/.local/bin/rex-chip"
PASS=0; FAIL=0; FAILED=""

command -v jq >/dev/null || { echo "rex-chip: skipped, needs jq"; exit 0; }

SANDBOX=$(mktemp -d /tmp/rex-chip-test.XXXXXX)
case "$SANDBOX" in /tmp/rex-chip-test.?*) ;; *) echo "bad sandbox [$SANDBOX]"; exit 1 ;; esac
SANDBOX=$(cd "$SANDBOX" && pwd -P)
H="$SANDBOX/home"
STATE="$H/.local/state/rex-lab/chip"
cleanup() { [ -n "${KEEP:-}" ] && { echo "kept $SANDBOX"; return; }; rm -rf "$SANDBOX"; }
trap cleanup EXIT

# The live state directory and quota cache. Sessions running on this machine
# write their own files there while the suite runs, so Z1 looks for this
# suite's block and lanes, which no live session has.
FAKE_LANES="muji@example.test lane@x.test recovery@example.test"
real_state() {
  local l
  ls "$HOME/.local/state/rex-lab/chip"/block_t1.* 2>/dev/null
  for l in $FAKE_LANES; do ls "$HOME/.cache/claude-ctx/$l.quota" 2>/dev/null; done
}
REAL_AT_START=$(real_state)

mkdir -p "$H/.local/bin" "$H/work"
ln -s "$CHIP" "$H/.local/bin/rex-chip"
# The stub server: one block, block:t1 in session:t, whose label lives in
# $SANDBOX/label. whoami finds the session of the block REX_BLOCK names, as
# Rex's does; the block's environment carries no REX_SESSION.
cat > "$H/.local/bin/rex" <<STUB
#!/bin/bash
printf '%s\n' "\$*" >> "$SANDBOX/rex.log"
case " \$* " in *" whoami "*)
  [ "\$REX_BLOCK" = block:t1 ] && echo '{"session_id":"session:t"}' || echo '{}'; exit 0 ;;
esac
while [ \$# -gt 0 ] && [ "\$1" != call ]; do shift; done
case "\${2:-}" in
  session.list_blocks)
    jq -nc --arg l "\$(cat "$SANDBOX/label")" '{blocks: [{block_id: "block:t1", label: \$l}]}' ;;
  session.set_block_label)
    jq -rj '.label' <<< "\$3" > "$SANDBOX/label"; echo '{"revision":1}' ;;
esac
STUB
# The rex-chip the statusline starts: the working tree's, then a line in
# chip.done, so a render can wait for exactly the sync it started.
cat > "$SANDBOX/rex-chip-run" <<STUB
#!/bin/bash
echo start >> "$SANDBOX/chip.started"
"$CHIP" "\$@"
echo done >> "$SANDBOX/chip.done"
STUB
chmod +x "$H/.local/bin/rex" "$SANDBOX/rex-chip-run"

ok() {  # ok <name> <expected> <actual>
  if [ "$2" = "$3" ]; then PASS=$((PASS+1))
  else FAIL=$((FAIL+1)); FAILED="$FAILED ${1%% *}"; printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$1" "$2" "$3"; fi
}
has() {  # has <name> <token> <text>: yes when text holds token
  case "$3" in *"$2"*) PASS=$((PASS+1)) ;;
  *) FAIL=$((FAIL+1)); FAILED="$FAILED ${1%% *}"; printf '  FAIL %s\n    missing: %s\n    in:      %s\n' "$1" "$2" "$3" ;; esac
}
lacks() {  # lacks <name> <token> <text>
  case "$3" in *"$2"*) FAIL=$((FAIL+1)); FAILED="$FAILED ${1%% *}"; printf '  FAIL %s\n    unwanted: %s\n    in:       %s\n' "$1" "$2" "$3" ;;
  *) PASS=$((PASS+1)) ;; esac
}
want() { [ ${#ONLY[@]} -eq 0 ] && return 0; case " ${ONLY[*]} " in *" $CASE "*) return 0;; esac; return 1; }
ONLY=("$@")
# until_true SECONDS COMMAND...: poll COMMAND every 0.05 s until it holds.
until_true() {
  local i n; n=$(awk -v s="$1" 'BEGIN { print int(s * 20) }'); shift
  for (( i = 0; i < n; i++ )); do "$@" && return 0; sleep 0.05; done
  return 1
}
lines() { if [ -e "$1" ]; then wc -l < "$1" | tr -d ' '; else echo 0; fi; }
grown() { [ "$(lines "$1")" -gt "$2" ]; }   # grown FILE N: FILE has more than N lines

CLEAN=(env -u REX_SERVER -u REX_SESSION -u REX_BLOCK -u REX_BIN_DIR -u CLAUDE_PID
  -u CLAUDE_CONFIG_DIR -u XDG_STATE_HOME -u COLUMNS -u ANTHROPIC_BASE_URL -u REX_CHIP_CMD)
IN_REX=(HOME="$H" REX_BLOCK=block:t1 LC_ALL=en_US.UTF-8)

# fresh [LABEL]: a block with no chip, labelled LABEL ("shell" by default).
fresh() {
  rm -rf "$H/.local/state" "$H/.cache" "$H/.claude.json" "$H/.claude-accounts"
  : > "$SANDBOX/rex.log"
  printf '%s' "${1:-shell}" > "$SANDBOX/label"
  printf '{"oauthAccount":{"emailAddress":"yan@planlab.ai"}}' > "$H/.claude.json"
}
label() { cat "$SANDBOX/label"; }
chip() { "${CLEAN[@]}" "${IN_REX[@]}" /bin/bash "$CHIP" "$@"; }

# quota LANE ATTEMPTED-AGO PCT MODEL RESETS-IN: the line claude-quota-refresh.sh
# leaves for LANE, its instants relative to now ("-" for unknown fields).
quota() {
  local now; now=$(date +%s)
  mkdir -p "$H/.cache/claude-ctx"
  printf '%s %s %s %s %s %s\n' "$((now - $2))" "$1" "$3" "$4" "$now" \
    "$([ "$5" = - ] && echo - || echo $((now + $5)))" > "$H/.cache/claude-ctx/$1.quota"
}

# render CTX FIVE SEVEN [COLS] [VAR=value ...]: one statusline render in the
# Rex pane, with CTX percent of context used; prints the line, colours
# stripped and rows joined by " ⏎ ". When the render changed the chip's state
# it started rex-chip, detached: then wait for that sync to finish.
# CACHE, when set, is the prompt cache in minutes left; DIR is the directory.
render() {
  local ctx=$1 five=$2 seven=$3 cols=${4:-200}; shift $(( $# < 4 ? $# : 4 ))
  local windows="" extra="" state before done
  [ -n "${CACHE:-}" ] && extra=$(printf ',"prompt_cache":{"warm":true,"expires_at":%s}' "$(( $(date +%s) + CACHE * 60 - 30 ))")
  [ -n "$five" ] && windows=$(printf '"five_hour":{"used_percentage":%s,"resets_at":9999999999}' "$five")
  [ -n "$seven" ] && windows="${windows:+$windows,}$(printf '"seven_day":{"used_percentage":%s,"resets_at":9999999999}' "$seven")"
  [ -n "$windows" ] && extra="$extra,\"rate_limits\":{$windows}"
  state=$(cat "$STATE/block_t1.chip" 2>/dev/null)
  done=$(lines "$SANDBOX/chip.done")
  printf '{"session_id":"sid-K","model":{"id":"claude-fable-5-2"},"effort":{"level":"xhigh"},"workspace":{"current_dir":"%s"},"context_window":{"context_window_size":1000000,"current_usage":{"input_tokens":%s,"output_tokens":0,"cache_read_input_tokens":0,"cache_creation_input_tokens":0}}%s}' \
      "${DIR:-$H/work}" "$((ctx * 10000))" "$extra" |
    "${CLEAN[@]}" "${IN_REX[@]}" COLUMNS="$cols" TERMINAL_THEME=gruber_darker CLAUDE_CTX_REFRESH_CMD= \
      REX_CHIP_CMD="$SANDBOX/rex-chip-run" GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 "$@" bash "$STATUSLINE" 2>/dev/null |
    sed $'s/\033\\[[0-9;]*m//g' | awk 'NR > 1 { printf " ⏎ " } { printf "%s", $0 }'
  [ "$(cat "$STATE/block_t1.chip" 2>/dev/null)" = "$state" ] ||
    until_true 5 grown "$SANDBOX/chip.done" "$done"
}

CASE=K1; if want; then
  fresh
  render 31 12 30 >/dev/null
  l=$(label)
  has "K1 a render puts the account in the header" "yan@planlab.ai" "$l"
  has "K1 and the model with its effort" "fable-5-2:xhigh" "$l"
  has "K1 and the context used" "31%" "$l"
fi

CASE=K3; if want; then
  fresh
  render 31 12 30 >/dev/null
  ok "K3 the first render sets the label once" "1" "$(grep -c 'session.set_block_label' "$SANDBOX/rex.log")"
  ok "K3 the label is set in the session whoami found" "1" "$(grep -c 'set_block_label {"session_id":"session:t"' "$SANDBOX/rex.log")"
  calls=$(lines "$SANDBOX/rex.log"); started=$(lines "$SANDBOX/chip.started")
  render 31 12 30 >/dev/null
  # A start, if one came, writes chip.started at once: give it half a second.
  until_true 0.5 grown "$SANDBOX/chip.started" "$started"
  ok "K3 an unchanged render starts nothing and calls Rex no more" "$started $calls" \
    "$(lines "$SANDBOX/chip.started") $(lines "$SANDBOX/rex.log")"
  render 32 12 30 >/dev/null
  ok "K3 a changed value sets it once more" "2" "$(grep -c 'session.set_block_label' "$SANDBOX/rex.log")"
fi

CASE=K5; if want; then
  fresh "api server"
  render 31 '' '' >/dev/null
  l=$(label)
  ok "K5 the pane's own name leads the chip" "api server" "${l%% · *}"
  has "K5 beside the chip" "fable-5-2:xhigh" "$l"
  chip rename block:t1 "worker"
  l=$(label)
  ok "K5 a rename through rex-chip leads the chip" "worker" "${l%% · *}"
  has "K5 and keeps it" "fable-5-2:xhigh" "$l"
  chip clear block:t1
  ok "K5 clear gives the pane its name back" "worker" "$(label)"
fi

# K12: a pane Rex restored still wears the last session's chip as its label
# when the next session renders: that chip is no name.
CASE=K12; if want; then
  fresh 'old@example.com · 💠 opus-5-5:high · 🟩⬜⬜⬜⬜⬜⬜⬜⬜⬜ 4%'
  render 31 '' '' >/dev/null
  lacks "K12 a stale chip is not taken as the pane's name" "old@example.com" "$(label)"
  ok "K12 its own name is shell" "shell" "$(cat "$STATE/block_t1.base")"
  # A chip saved as the name before the guard: repaired at the next render.
  printf '%s\n' 'old@example.com · 💠 opus-5-5:high · 🟩⬜⬜⬜⬜⬜⬜⬜⬜⬜ 4%' > "$STATE/block_t1.base"
  render 32 '' '' >/dev/null
  ok "K12 a chip saved as the name is repaired" "shell" "$(cat "$STATE/block_t1.base")"
  printf '%s\n' 'old@example.com · 💠 opus-5-5:high · 🟩⬜⬜⬜⬜⬜⬜⬜⬜⬜ 4%' > "$STATE/block_t1.base"
  chip clear block:t1
  ok "K12 clear never puts a chip back as the label" "shell" "$(label)"
fi

# K13: the account lane comes from CLAUDE_CONFIG_DIR (headroom's launch
# contract), so a session on an extra account never wears the primary's email.
CASE=K13; if want; then
  fresh
  mkdir -p "$H/.claude-accounts/muji@example.test"
  render 31 12 30 200 CLAUDE_CONFIG_DIR="$H/.claude-accounts/muji@example.test" >/dev/null
  l=$(label)
  has "K13 an extra account's session names its own account" "muji@example.test" "$l"
  lacks "K13 not the primary's" "yan@planlab.ai" "$l"
fi

# K14: the model's weekly comes off the refresher's cache. Inside its window a
# stale figure only understates; once the window has rolled over it reads as
# quota nobody is spending against, so it is not drawn.
CASE=K14; if want; then
  fresh
  quota yan@planlab.ai 10 51 Fable 3600
  render 31 12 30 >/dev/null
  has "K14 a live window's weekly is drawn" "Fable 51%" "$(label)"
  quota yan@planlab.ai 10 51 Fable -60
  render 32 12 30 >/dev/null
  lacks "K14 a window that has rolled over draws no weekly" "Fable" "$(label)"
fi

# K15: the refresher trigger. A render never waits on headroom, and a window
# full of panes must not spawn one refresher per pane per render, so the
# trigger is throttled on the last attempt, which the refresher stamps before
# it fetches (K16). A stub stands in for the refresher and logs its lane.
CASE=K15; if want; then
  fresh
  mkdir -p "$H/.claude-accounts/lane@x.test"
  stub="$SANDBOX/refresh-stub.sh" marker="$SANDBOX/refreshed"
  printf '#!/bin/bash\nprintf "%%s\\n" "$1" >> "%s"\n' "$marker" > "$stub"; chmod +x "$stub"
  lane=(CLAUDE_CONFIG_DIR="$H/.claude-accounts/lane@x.test" CLAUDE_CTX_REFRESH_CMD="$stub")
  rm -f "$marker"
  render 31 12 30 200 "${lane[@]}" >/dev/null
  until_true 3 test -s "$marker"
  ok "K15 a cold lane triggers a refresh" "lane@x.test" "$(head -1 "$marker" 2>/dev/null)"
  # The stub spawns ahead of rex-chip, whose sync render waits for.
  rm -f "$marker"; quota lane@x.test 10 - - -
  render 32 12 30 200 "${lane[@]}" >/dev/null
  ok "K15 a recent attempt suppresses the next" "0" "$(lines "$marker")"
  rm -f "$marker"; quota lane@x.test 400 51 Fable 3600
  render 33 12 30 200 "${lane[@]}" >/dev/null
  until_true 3 test -s "$marker"
  ok "K15 a stale attempt re-arms it" "lane@x.test" "$(head -1 "$marker" 2>/dev/null)"
fi

# K16: the real refresher against a fake headroom. It stamps its attempt
# before the fetch, so concurrent renders stop re-spawning it, and it reads
# headroom's claude row for the lane's email: the fake lists a codex row with
# the same email first, as a live `headroom limits` does. The store holds 55
# until the fetch, held open until the case releases it, turns it into 79.
CASE=K16; if want; then
  fresh
  mkdir -p "$H/.claude-accounts/recovery@example.test" "$SANDBOX/fakebin"
  store="$SANDBOX/headroom-store" release="$SANDBOX/headroom-release"
  echo 55 > "$store"; rm -f "$release"
  quota recovery@example.test 86400 67 Fable -60
  cat > "$SANDBOX/fakebin/headroom" <<STUB
#!/bin/bash
case "\$*" in
limits*) printf '{"accounts":[{"email":"recovery@example.test","vendor":"codex","usage":{"limits":[]}},{"email":"recovery@example.test","vendor":"claude","usage":{"observed_at":"2026-01-01T00:00:00Z","limits":[{"kind":"weekly_scoped","percent_state":"ok","identity_state":"ok","percent":%s,"model":"Fable","resets_at":"2099-01-01T00:00:00Z"}]}}]}\n' "\$(cat '$store')" ;;
"refresh --vendor claude")
  for _ in \$(seq 200); do [ -e '$release' ] && break; sleep 0.05; done
  echo 79 > '$store' ;;
esac
STUB
  chmod +x "$SANDBOX/fakebin/headroom"
  acct=(CLAUDE_CONFIG_DIR="$H/.claude-accounts/recovery@example.test" PATH="$SANDBOX/fakebin:$PATH")
  cache="$H/.cache/claude-ctx/recovery@example.test.quota"
  stamped() { local at; read -r at _ < "$cache"; [ $(( $(date +%s) - at )) -lt 60 ]; }
  render 31 12 30 200 "${acct[@]}" CLAUDE_CTX_REFRESH_CMD="$REFRESHER" >/dev/null
  ok "K16 the attempt is stamped while the fetch is still out" "yes" "$(until_true 3 stamped && echo yes || echo no)"
  : > "$release"
  until_true 5 sh -c 'read -r _ _ pct _ < "$1"; [ "$pct" = 79 ]' _ "$cache"
  render 32 12 30 200 "${acct[@]}" >/dev/null
  has "K16 the refreshed claude row reaches the header" "Fable 79%" "$(label)"
fi

# K17: the line's branch is the porcelain header minus any "...upstream", so
# a dotted name keeps its dots (release-1.2 once lost everything after its
# first dot); the counts are staged files, +added -removed lines against HEAD,
# and untracked files. A linked worktree shows as its main checkout, wearing
# the linked-copy glyph (statusline-path.sh, which the line sources
# silently: a helper it cannot find leaves the raw path).
CASE=K17; if want; then
  fresh
  repo="$H/dev/proj"
  g() { env GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git -c user.name=t -c user.email=t@t "$@" >/dev/null 2>&1; }
  mkdir -p "$repo"; g -C "$repo" init -b main
  printf '1\n2\n3\n' > "$repo/a.txt"; g -C "$repo" add -A; g -C "$repo" commit -m init
  g -C "$repo" checkout -b release-1.2; g -C "$repo" branch -u main
  printf '1\n2\nx\ny\n' > "$repo/a.txt"                  # unstaged: +2 -1
  printf 'b\n' > "$repo/b.txt"; g -C "$repo" add b.txt   # staged new file: +1
  printf 'c\n' > "$repo/c.txt"                           # untracked
  line=$(DIR=$repo render 31 12 30)
  has "K17 a dotted branch keeps its dots and drops its upstream" "proj | release-1.2 | " "$line"
  has "K17 staged, added, removed and untracked counts" "+1 +3 -1 ?1" "$line"
  g -C "$repo" worktree add -b feat "$H/dev/.worktrees/proj/feat"
  line=$(DIR="$H/dev/.worktrees/proj/feat" render 31 12 30)
  ok "K17 a linked worktree shows its main checkout" $'\xef\x89\x8d proj | feat' "${line%% | feat*} | feat"
  rm -rf "$H/dev"
fi

# K18: a theme the palette has no arm for (one that reached theme-set but not
# statusline-palette.sh) once ended the statusline: the line went blank.
CASE=K18; if want; then
  fresh
  has "K18 an unknown theme still draws the line" "31%" "$(render 31 12 30 200 TERMINAL_THEME=no_such_theme)"
fi

CASE=Z1; if want; then
  ok "Z1 the live state and quota cache hold nothing of this suite's block or lanes" "" "$REAL_AT_START$(real_state)"
fi

echo "rex-chip: $PASS passed, $FAIL failed${FAILED:+ —$FAILED}"
[ "$FAIL" = 0 ]
