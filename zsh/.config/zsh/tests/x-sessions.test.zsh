#!/usr/bin/env zsh
# x-sessions resumes the picked id through x where claude-sessions says, and a session a running claude holds only on a typed yes.
# covers: zsh/.config/zsh/claude.zsh scripts/.local/bin/claude-sessions
#
# Which sessions are listed and where each resumes is claude-sessions'
# contract (test_claude_sessions.py). Each probe is a `zsh -f` sourcing the
# working tree's claude.zsh, with a throwaway $HOME holding fixture
# transcripts, the working tree's claude-sessions, a stub fzf that picks the
# row it is told to, and a stub headroom that only records its arguments and
# directory, so no session starts and no real store is read.

emulate -L zsh
setopt pipe_fail no_unset

DOT="${0:A:h:h:h:h:h}"
MODS="$DOT/zsh/.config/zsh"
ZSH_BIN=$(whence -p zsh)
PYTHON=$(whence -p python3)
typeset -i PASS=0 FAIL=0

t() {
  local name="$1"; shift
  local log; log=$(mktemp "${TMPDIR:-/tmp}/xs-test-log.XXXXXX")
  if "$@" >"$log" 2>&1; then
    (( PASS++ )) || true
    print -r -- "PASS $name"
  else
    (( FAIL++ )) || true
    print -r -- "FAIL $name"
    sed 's/^/    /' "$log"
  fi
  rm -f "$log"
}

# A fresh $HOME and the stubs. Sets SB and H.
sandbox() {
  SB=$(mktemp -d "${${TMPDIR:-/tmp}%/}/xs-test.XXXXXX") || return 1
  SB=${SB:A}
  H="$SB/home"
  mkdir -p "$SB/bin" "$SB/start" "$H/.claude/projects" "$H/.claude-accounts"
  ln -s "$DOT/scripts/.local/bin/claude-sessions" "$SB/bin/claude-sessions"
  ln -s "$PYTHON" "$SB/bin/python3"
  cat >"$SB/bin/headroom" <<EOS
#!/bin/sh
pwd -P > "$SB/headroom.pwd"
printf '%s\n' "\$*" > "$SB/headroom.log"
EOS
  # FZF_PICK: the id of the row to pick, or esc.
  cat >"$SB/bin/fzf" <<EOS
#!/bin/sh
printf '%s\n' "\$@" > "$SB/fzf.args"
[ "\${FZF_PICK-}" = esc ] && exit 130
while IFS= read -r line; do
  case "\$line" in "\$FZF_PICK"*) printf '%s\n' "\$line"; exit 0 ;; esac
done
exit 1
EOS
  chmod +x "$SB/bin/headroom" "$SB/bin/fzf"
}

# session <id> <cwd>: an interactive transcript that last ran in <cwd>.
session() {
  local id=$1 cwd=$2
  local dir="$H/.claude/projects/${cwd//[^A-Za-z0-9]/-}"
  mkdir -p $dir
  print -r -- '{"type":"user","entrypoint":"cli","cwd":"'$cwd'","sessionId":"'$id'","gitBranch":"main","message":{"role":"user","content":"hi"}}' >$dir/$id.jsonl
  print -r -- '{"type":"ai-title","aiTitle":"Session '${id[1,8]}'","sessionId":"'$id'"}' >>$dir/$id.jsonl
}

# probe <script>: claude.zsh sourced as .zshenv does, then <script>, from
# $SB/start; prints the shell's directory and the script's status after it.
probe() {
  env -u TMUX -u TMUX_PANE -u XDG_CACHE_HOME -u CLAUDE_CONFIG_DIR -u REX_BLOCK -u REX_SERVER \
      -u TERM_PROGRAM -u CLAUDE_PID -u NO_COLOR \
      HOME="$H" PATH="$SB/bin:/usr/bin:/bin" "$ZSH_BIN" -f -c '
    cd -q -- $2/start || exit 1
    source $1/claude.zsh
    eval $3
    print -r -- "status => $?"
    print -r -- "pwd => ${PWD:A}"
    ' zsh "$MODS" "$SB" "$1"
}

launched() { [[ -e "$SB/headroom.log" ]] && print -r -- "$(<$SB/headroom.log) @ $(<$SB/headroom.pwd)" }

A=11111111-1111-4111-8111-111111111111
D=44444444-4444-4444-8444-444444444444

# The pick resumes by id after x's args, at the checkout root of where it ran,
# and the shell stays there.
test_pick_resumes_in_its_checkout() {
  sandbox || return 1
  mkdir -p "$H/dev/alpha/.git" "$H/dev/alpha/apps/web"
  session $A "$H/dev/alpha/apps/web"
  local out; out=$(FZF_PICK=$A probe 'x-sessions --fast')
  local want="launch -- --settings {\"fastMode\":true} --dangerously-skip-permissions --resume $A @ $H/dev/alpha"
  [[ "$(launched)" == "$want" ]] || { print -r -- "launched: $(launched)"; print -r -- "want:     $want"; return 1 }
  [[ "$out" == *"status => 0"* && "$out" == *"pwd => $H/dev/alpha"* ]] || { print -r -- "$out"; return 1 }
}

# A session a running claude has open: no yes, no resume; a y at the
# terminal resumes it.
test_an_open_session_asks_first() {
  sandbox || return 1
  mkdir -p "$H/dev/alpha/.git" "$H/.claude-accounts/a@example.com/sessions"
  session $D "$H/dev/alpha"
  sleep 60 &!
  local pid=$!
  local ms; ms=$("$PYTHON" -c 'import sys, time; print(int(time.mktime(time.strptime(sys.argv[1].strip(), "%a %b %d %H:%M:%S %Y")) * 1000))' \
    "$(LC_ALL=C ps -o lstart= -p $pid)") || return 1
  print -r -- '{"pid":'$pid',"sessionId":"'$D'","cwd":"'$H'/dev/alpha","startedAt":'$ms'}' \
    >"$H/.claude-accounts/a@example.com/sessions/$pid.json"
  local out rc=0
  out=$(FZF_PICK=$D probe 'x-sessions' 2>&1 </dev/null)
  rm -f "$SB/fzf.args"
  [[ ! -e "$SB/headroom.log" && "$out" == *"has this session open"* && "$out" == *"status => 1"* ]] \
    || { print -r -- "without a yes: $out / $(launched)"; rc=1 }
  # On a pty, the y reaches read -q. It is sent once fzf has run; the pty
  # holds it as typeahead until the prompt reads it.
  (for _ in {1..100}; do [[ -e $SB/fzf.args ]] && break; sleep 0.05; done; print -n y) | FZF_PICK=$D script -q /dev/null "$ZSH_BIN" -f -c "$(functions probe)
    $(typeset -p SB H MODS ZSH_BIN); probe x-sessions" >/dev/null 2>&1
  [[ "$(launched)" == *"--resume $D @ $H/dev/alpha" ]] || { print -r -- "with a yes: $(launched)"; rc=1 }
  kill $pid 2>/dev/null
  return rc
}

t "the pick resumes by id in its checkout, after x's args"   test_pick_resumes_in_its_checkout
t "an open session resumes only on a yes"                    test_an_open_session_asks_first

rm -rf "${TMPDIR:-/tmp}"/xs-test.*(N)
print -r -- "----"
print -r -- "$PASS passed, $FAIL failed"
(( FAIL == 0 ))
