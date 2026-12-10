#!/usr/bin/env zsh
# An interactive zsh started in a deleted directory moves to ~ before any prompt; a non-interactive one is left where it started.
# covers: zsh/.config/zsh/cwd-guard.zsh
#
# Every probe is a real `zsh -f` started from a directory the case has just
# deleted, against a throwaway $HOME, sourcing the module the way .zshenv does.
# The case that bought this suite: `zshreload` from a pane whose git worktree
# had been removed. The exec'd zsh came up with PWD="." and
# zsh-syntax-highlighting's path check spun forever on `.:h == .` at the first
# keystroke — 100% CPU, pane unresponsive, for six hours.

emulate -L zsh
setopt pipe_fail no_unset

DOT="${0:A:h:h:h:h:h}"
MOD="$DOT/zsh/.config/zsh/cwd-guard.zsh"
typeset -i PASS=0 FAIL=0
SB="" H=""

[[ -f "$MOD" ]] || { print -u2 "cwd-guard.test: no cwd-guard.zsh at $MOD"; exit 1 }

t() {
  local name="$1"; shift
  local log; log=$(mktemp "${TMPDIR:-/tmp}/cg-test-log.XXXXXX")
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

eq() {  # eq <expected> <actual> <what>
  [[ "$1" == "$2" ]] && return 0
  print -r -- "$3: expected ${(qqq)1}, got ${(qqq)2}"
  return 1
}

# A throwaway $HOME, because the guard's recovery target IS $HOME: without the
# override a case would `cd` the probe into the user's real home — harmless
# for a probe, but the point of the suite is to see where it lands, and the
# real home can't be told apart from "the guard did nothing in a shell that
# started there". $SB is resolved (:A) once so $PWD comparisons don't trip on
# macOS's /var → /private/var symlink.
sandbox() {
  SB=$(mktemp -d "${${TMPDIR:-/tmp}%/}/cg-test.XXXXXX"); SB=${SB:A}
  H="$SB/home"
  mkdir -p "$H"
}

# probe <mode> <script>: one zsh with no startup files (-f), interactive (-i)
# or not (-c), sourcing the working tree's module first — never the stowed
# copy. Prompt noise from -i and the guard's message go to stderr, which is
# dropped.
probe() {
  case "$1" in
    interactive) HOME="$H" command zsh -f -i 2>/dev/null <<<"source $MOD
$2
exit" ;;
    script)      HOME="$H" command zsh -f -c "source $MOD; $2" 2>/dev/null ;;
  esac
}

# dead_probe <mode> <script>: the probe, started from a directory that no
# longer exists. Runs in a subshell so the deletion never touches the suite's
# own cwd. The zsh that starts there is the reload case exactly: getcwd fails,
# PWD=".".
dead_probe() {
  local dead="$SB/dead/nested"
  mkdir -p "$dead"
  ( cd "$dead" && rm -rf "$SB/dead" && probe "$1" "$2" )
}

# The guard: an interactive shell that starts in a dead directory is in ~ by
# the time its startup script runs the next line — i.e. before any prompt.
test_interactive_dead_cwd_moves_home() {
  sandbox
  eq "$H" "$(dead_probe interactive 'print -r -- $PWD')" "PWD after the module"
}

# Scripts are left where they started, dead or not: a Claude Bash command in a
# removed worktree moved to ~ would run its relative paths (`rm -rf build`) there.
test_script_dead_cwd_left_alone() {
  sandbox
  eq "." "$(dead_probe script 'print -r -- $PWD')" "PWD of a non-interactive shell"
}

t "interactive shell in a dead cwd is moved to ~"                test_interactive_dead_cwd_moves_home
t "non-interactive shell in a dead cwd is left alone"            test_script_dead_cwd_left_alone

rm -rf "${TMPDIR:-/tmp}"/cg-test.*(N)
print -r -- "----"
print -r -- "$PASS passed, $FAIL failed"
(( FAIL == 0 ))
