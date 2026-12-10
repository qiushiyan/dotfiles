#!/usr/bin/env bash
# Ctrl+G drafts open beside the newest Claude reply with turns and branches parsed right, keep focus, and :wq exits with the draft byte-exact.
# covers: nvim/.config/nvim/init.lua nvim/.config/nvim/lua/* nvim/.config/nvim/after/*
# covers: nvim/.config/nvim/lazy-lock.json nvim/.config/nvim/lazyvim.json
#
# Driven end to end: the working tree's full Neovim config, a fixture Claude
# config dir whose sessions/<pid>.json names THIS script as the claude
# process, and RPC keystrokes. Runs whole.
#
# Isolation: CLAUDE_CONFIG_DIR, XDG state/cache and the prompt file live in a
# temp dir; TMUX/TMUX_PANE are unset so neither the pane fallback nor the
# path-publishing autocmd can reach the live tmux server. Plugins are read
# from the real ~/.local/share/nvim.

set -u
REPO_NVIM=$(cd "$(dirname "$0")/.." && pwd)
T=$(cd "$(mktemp -d)" && pwd -P) # resolved: nvim reports /private/var, not /var
trap 'rm -rf "$T"' EXIT
FAIL=0

mkdir -p "$T/ccd/sessions" "$T/ccd/projects/-proj" "$T/claude-501" "$T/proj" "$T/cfg" "$T/state" "$T/cache"
ln -s "$REPO_NVIM" "$T/cfg/nvim"
echo "{\"pid\":$$,\"sessionId\":\"sid-1\"}" >"$T/ccd/sessions/$$.json"

# Two replies on the active branch. The second turn has progress text, a tool
# call, a tool result and a meta record (none of which may split the turn); a
# rewound branch off the first reply must not appear.
cat >"$T/ccd/projects/-proj/sid-1.jsonl" <<'EOF'
{"type":"user","uuid":"u1","parentUuid":null,"message":{"role":"user","content":"first"}}
{"type":"assistant","uuid":"a1","parentUuid":"u1","message":{"content":[{"type":"text","text":"**Decision 1:** earlier question?"}]}}
{"type":"user","uuid":"x1","parentUuid":"a1","message":{"role":"user","content":"abandoned prompt"}}
{"type":"assistant","uuid":"x2","parentUuid":"x1","message":{"content":[{"type":"text","text":"ABANDONED reply"}]}}
{"type":"user","uuid":"u2","parentUuid":"a1","message":{"role":"user","content":[{"type":"text","text":"go"}]}}
{"type":"assistant","uuid":"a2","parentUuid":"u2","message":{"content":[{"type":"text","text":"Let me look around."}]}}
{"type":"assistant","uuid":"a3","parentUuid":"a2","message":{"content":[{"type":"tool_use","id":"t1","name":"Bash","input":{}}]}}
{"type":"user","uuid":"u3","parentUuid":"a3","message":{"content":[{"type":"tool_result","tool_use_id":"t1","content":"ok"}]}}
{"type":"user","uuid":"m1","parentUuid":"u3","isMeta":true,"message":{"role":"user","content":"<system-reminder>x</system-reminder>"}}
{"type":"assistant","uuid":"a4","parentUuid":"m1","message":{"content":[{"type":"text","text":"**Decision 2:** newest question?"}]}}
{"type":"user","uuid":"p1","parentUuid":"a4","message":{"role":"user","content":"partial li
EOF

export CLAUDE_CONFIG_DIR="$T/ccd" XDG_CONFIG_HOME="$T/cfg" XDG_STATE_HOME="$T/state" XDG_CACHE_HOME="$T/cache"
unset TMUX TMUX_PANE
SOCK="$T/n.sock"

ok() { echo "ok   $1"; }
bad() { echo "FAIL $1: $2"; FAIL=1; }
R() { nvim --server "$SOCK" --remote-expr "$1" 2>/dev/null; }
keys() { nvim --server "$SOCK" --remote-send "$1"; }
ref_text() { R 'join(getbufline(winbufnr(win_getid(1)), 1, "$"), "|")'; }
# wait_for <command> <value>: poll until the command prints the value, 5 s at most.
wait_for() { for _ in $(seq 100); do [ "$(eval "$1")" = "$2" ] && return 0; sleep 0.05; done; return 1; }
# exited: poll until nvim has exited, 3 s at most.
exited() { for _ in $(seq 60); do kill -0 "$NVIM_PID" 2>/dev/null || return 0; sleep 0.05; done; return 1; }

# Start nvim on $1 as a direct child of this script; wait for VimEnter.
start() {
  rm -f "$SOCK"
  nvim --headless --listen "$SOCK" "$1" >/dev/null 2>&1 &
  NVIM_PID=$!
  for _ in $(seq 100); do
    [ -S "$SOCK" ] && [ "$(R 'v:vim_did_enter')" = 1 ] && break
    sleep 0.05
  done
}
stop() { kill "$NVIM_PID" 2>/dev/null; wait "$NVIM_PID" 2>/dev/null; }

NEWEST="**Decision 2:** newest question?"
EARLIER="**Decision 1:** earlier question?"

# R1: a Ctrl+G-shaped file opens the reference on the newest reply's final
# message, cursor left in the draft (the reference opens synchronously at
# VimEnter, focus restored in the same call).
DRAFT="$T/claude-501/claude-prompt-abc.md"
: >"$DRAFT"
start "$DRAFT"
wait_for ref_text "$NEWEST"
got=$(ref_text)
[ "$got" = "$NEWEST" ] && ok R1 || bad R1 "reference shows [$got]"
[ "$(R 'bufname("%")')" = "$DRAFT" ] && ok R1-focus || bad R1-focus "focus on [$(R 'bufname("%")')]"

# R2: history from the draft, whole-turn toggle from the reference (tool
# records and meta don't split the turn); the rewound branch is not a reply.
keys '[r'
wait_for ref_text "$EARLIER"
got=$(ref_text)
[ "$got" = "$EARLIER" ] && ok R2-prev || bad R2-prev "[$got]"
keys ']r<C-w>tf<C-w>p'
wait_for ref_text "Let me look around.||$NEWEST"
got=$(ref_text)
[ "$got" = "Let me look around.||$NEWEST" ] && ok R2-full || bad R2-full "[$got]"

# R3: :wq in the draft ends nvim (Claude is waiting on it) and the file holds
# exactly what was typed.
wait_for "R 'bufname(\"%\")'" "$DRAFT"
keys 'i1. yes<Esc>'
wait_for "R 'getline(1)'" "1. yes"
printf '1. yes\n' >"$T/expected"
keys ':wq<CR>' 2>/dev/null
if exited; then ok R3-exit; else bad R3-exit "nvim still running after :wq"; stop; fi
cmp -s "$DRAFT" "$T/expected" && ok R3-draft || bad R3-draft "draft is [$(cat "$DRAFT")]"

# R5: closing the draft window (<C-w>c) leaves the draft on screen, not a lone
# reference Claude would wait behind; :wq then still ends nvim.
DRAFT2="$T/claude-501/claude-prompt-def.md"
: >"$DRAFT2"
start "$DRAFT2"
wait_for "R 'len(nvim_list_wins())'" 2
keys '<C-w>c'
wait_for "R 'len(nvim_list_wins())'" 1
[ "$(R 'len(nvim_list_wins())')" = 1 ] && [ "$(R 'bufname("%")')" = "$DRAFT2" ] &&
  ok R5-draft-close || bad R5-draft-close "$(R 'len(nvim_list_wins())') windows showing [$(R 'bufname("%")')]"
keys ':wq<CR>' 2>/dev/null
if exited; then ok R3-exit-after-close; else bad R3-exit-after-close "nvim still running"; stop; fi

exit $FAIL
