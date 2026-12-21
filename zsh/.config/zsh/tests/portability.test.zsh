#!/usr/bin/env zsh
# Every machine's zsh starts silent from an empty environment, loads every module and its host file, keeps EQUALS off, takes Claude's bash globs and helper names, git.zsh's git(), one fpath, Homebrew first.
# covers: zsh/.zshenv zsh/.zshrc zsh/.config/zsh/*.zsh zsh/.config/zsh/hosts/*.zsh
#
#   zsh ~/.config/zsh/tests/portability.test.zsh
#
# Requires fzf, zoxide and oh-my-posh, which .zshrc runs on every machine.
#
# The case that bought this suite: the mini once hand-copied part of .zshrc and
# sourced a hand-kept list of modules. Everything added on the laptop after
# that — cout, the Ctrl-D guard, the planlab push wrapper, Claude Code's env —
# silently never reached it.

emulate -L zsh
setopt pipe_fail no_unset

DOT="${0:A:h:h:h:h:h}"
ZDOT="$DOT/zsh"
typeset -i PASS=0 FAIL=0
SB="" H=""
typeset -a CLEAN_ENV
# Every sandbox of this run lives under one parent, removed on exit, so a
# concurrent run of the same suite keeps its own.
RUN=$(mktemp -d "${${TMPDIR:-/tmp}%/}/port-test.XXXXXX") || exit 1
trap 'rm -rf -- "$RUN"' EXIT

[[ -f "$ZDOT/.zshenv" && -f "$ZDOT/.zshrc" ]] || {
  print -u2 "portability.test: no .zshenv/.zshrc at $ZDOT"; exit 1
}

t() {
  local name="$1"; shift
  local log; log=$(mktemp "$RUN/log.XXXXXX")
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

# A bare machine: a throwaway $HOME holding only what stow links from the zsh
# package, plus stand-ins for the two plugin checkouts .zshrc sources from
# $HOME. No ~/.cargo, ~/.bun, ~/.orbstack, ~/.secrets or ~/.config/machine —
# the laptop-only state every guard must tolerate. ~/.config/zsh links into
# the working tree as stow links it; nothing here writes through it.
sandbox() {
  SB=$(mktemp -d "$RUN/sb.XXXXXX")
  H="$SB/home"
  mkdir -p "$H/.config" "$H/.oh-my-zsh" "$H/zsh-syntax-highlighting"
  ln -s "$ZDOT/.config/zsh" "$H/.config/zsh"
  # oh-my-zsh's one duty .zshrc depends on: compinit, so compdef exists.
  print -r -- 'autoload -Uz compinit && compinit -u -d "$HOME/.zcompdump"' \
    >"$H/.oh-my-zsh/oh-my-zsh.sh"
  : >"$H/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
  CLEAN_ENV=(env -i HOME="$H" ZDOTDIR="$ZDOT" USER="${USER:-}"
    TERM=xterm-256color TMPDIR="${TMPDIR:-/tmp}" XDG_CACHE_HOME="$H/.cache"
    PATH=/usr/bin:/bin:/usr/sbin:/sbin)
}

# A zsh started from an empty environment: no SSH_CONNECTION, PROMPT_MACHINE
# or NVM_DIR leaks in from the shell running the suite (on the mini that shell
# has PROMPT_MACHINE=mini). Caches land in the sandbox.
probe() { command "${CLEAN_ENV[@]}" zsh "$@"; }

# An interactive zsh on a pty, as a terminal starts one. Without a terminal,
# fzf's init fails to set `zle` on any machine, which is noise, not a finding.
# The outer zsh sends the inner one's stderr to $SB/err, so only startup
# errors land there; stdout comes back through script(1) with CRs stripped.
# Prints the line of the result tagged RESULT: and nothing else.
probe_tty() {
  : >"$SB/err"
  script -q /dev/null "${CLEAN_ENV[@]}" zsh -c 'exec 2>"$1"; exec zsh -i -c "$2"' \
    _ "$SB/err" "print -r -- RESULT:$1" </dev/null | tr -d '\r' | sed -n 's/.*RESULT://p'
}

# `ssh host cmd`, agents and scripts: .zshenv alone must be silent, because
# its stderr lands in every tool call's output.
test_noninteractive_startup_is_silent() {
  sandbox
  local err rc
  err=$(probe -c true 2>&1 >/dev/null) && rc=0 || rc=$?
  eq "" "$err" "stderr of a non-interactive start" || return 1
  eq "0" "$rc" "exit status"
}

# zsh's EQUALS expansion turns `echo ====`, a separator every agent writes out
# of bash habit, into a lookup for a command named `===`. That fails, and
# because the tool wraps the whole string in `eval`, the rest of the line
# silently never runs: 947 truncated tool calls across 260 sessions before
# anyone read the last line. Red if EQUALS comes back, from .zshenv or any
# module, or moves to .zshrc, where non-interactive shells never see it. The
# whole output is asserted: a truncated run can still exit 0.
test_separator_does_not_truncate() {
  sandbox
  local out rc
  out=$(probe -c 'eval "echo A; echo ====; echo B"') && rc=0 || rc=$?
  eq $'A\n====\nB' "$out" "output of an eval'd command with a ==== separator" || return 1
  eq "0" "$rc" "exit status"
}

# A non-zero last statement in .zshenv silently breaks `source ~/.zshenv && …`
# chains (docs/zsh.md, "Lessons learned").
test_zshenv_exits_zero() {
  sandbox
  eq "ok" "$(probe -c 'source $ZDOTDIR/.zshenv && print -r -- ok')" "source .zshenv && …"
}

# No allowlist: every module that defines a function reaches every shell. The
# first function each module defines stands in for the module.
test_every_module_loads() {
  sandbox
  local f name
  local -a names
  for f in "$ZDOT"/.config/zsh/*.zsh(N); do
    name=$(sed -nE 's/^([A-Za-z_][A-Za-z0-9_.:-]*)\(\) *\{.*/\1/p' "$f" | head -n 1)
    [[ -n $name ]] && names+=("$name")
  done
  (( ${#names} >= 5 )) || { print -r -- "found only ${#names} module functions"; return 1; }
  local missing
  missing=$(probe -c 'for n in "$@"; do (( $+functions[$n] )) || print -r -- $n; done' _ "${names[@]}")
  eq "" "$missing" "module functions missing after .zshenv"
}

# An interactive shell on the bare machine: .zshrc must reach its last line
# with nothing on stderr. The laptop-only tool lines are what this guards.
test_interactive_startup_is_silent() {
  sandbox
  eq "reached-end" "$(probe_tty reached-end)" "result of an interactive start" || return 1
  eq "" "$(<$SB/err)" "stderr of an interactive start"
}

# git.zsh's git() carries the branch guard and the planlab push; a git()
# defined in .zshrc once replaced it in every interactive shell, silently
# disabling `gitguard on`. tests/git-wrapper.test.zsh covers what it does.
test_interactive_git_is_git_zsh() {
  sandbox
  eq "$H/.config/zsh/git.zsh" "$(probe_tty '${functions_source[git]}')" \
    "file that defines the interactive shell's git()"
}

# oh-my-zsh rebuilds its completion dump whenever fpath differs from the one
# it recorded, so an interactive shell must reach it with one fpath whatever
# it inherited. `brew shellenv` exports FPATH; a parent's oh-my-zsh entries
# and duplicates must not come back, and FPATH must not leave the shell.
test_fpath_ignores_inheritance() {
  sandbox
  local want got
  want=$(probe_tty '${(j.:.)fpath} exported=$(env | grep -c "^FPATH=")')
  [[ $want == *" exported=0" ]] || { print -r -- "FPATH exported: ${(qqq)want}"; return 1 }
  CLEAN_ENV+=(FPATH="$H/.oh-my-zsh/plugins/history:$H/.oh-my-zsh/functions:${want% *}:${want%%:*}")
  got=$(probe_tty '${(j.:.)fpath} exported=$(env | grep -c "^FPATH=")')
  eq "$want" "$got" "fpath after inheriting oh-my-zsh entries and a duplicate"
}

# The marker selects its tracked host file, in non-interactive shells too.
test_marker_loads_its_host() {
  sandbox
  print mini >"$H/.config/machine"
  eq "mini 1" "$(probe -c 'print -r -- ${PROMPT_MACHINE:-unset} $+functions[aws]')" \
    "PROMPT_MACHINE and the mini's aws wrapper"
  print mini2 >"$H/.config/machine"
  eq "mini2 1" "$(probe -c 'print -r -- ${PROMPT_MACHINE:-unset} $+functions[aws]' 2>&1)" \
    "PROMPT_MACHINE and mini2's aws wrapper, with stderr"
}

# Claude Code draws OSC 8 links on its own screen only when told the terminal
# takes them: in a Rex pane, or over ssh to the mini. A shell Claude Code runs
# a tool in must not pass that on, inherited or set again by a module or the
# host file: every program that reads the variable writes OSC 8 into output
# the model then reads as text. Both triggers are present and the variable is
# inherited, so a shell that ignored CLAUDECODE would print 1.
test_hyperlinks_reach_claude_not_its_tools() {
  sandbox
  print mini >"$H/.config/machine"
  local read='print -r -- ${FORCE_HYPERLINK:-unset}'
  local ssh='SSH_CONNECTION=10.0.0.1 1 10.0.0.2 22'
  eq "unset" "$(command "${CLEAN_ENV[@]}" REX_BLOCK=block:t "$ssh" CLAUDECODE=1 FORCE_HYPERLINK=1 \
    zsh -c "$read")" "a Claude Code tool shell in a Rex pane on the mini"
}

# Claude writes bash: a glob that matches nothing is an argument, and a helper
# may be named c or g. Both aborted the eval'd line. A person's shell keeps
# zsh's error and the aliases.
test_claude_shell_takes_bash_habits() {
  sandbox
  local cmd='eval "echo --include=*.nope; c() { echo helper }; c"'
  eq $'--include=*.nope\nhelper' "$(command "${CLEAN_ENV[@]}" CLAUDECODE=1 zsh -c "$cmd" 2>&1)" \
    "an unmatched glob and a helper named c, in Claude's shell" || return 1
  eq "nomatch cursor" "$(probe -c 'print -r -- ${${options[nomatch]/on/nomatch}} $aliases[c]')" "a person's shell"
}

# Homebrew's environment is toolchain.zsh's, set without running brew, so a
# machine needs no `brew shellenv` line in ~/.zprofile (the bare $HOME has no
# ~/.zprofile at all). A login shell runs /etc/zprofile's path_helper, which
# puts /usr/bin first, and must still find Homebrew ahead of it, or macOS's
# Python 3.9 shadows Homebrew's.
test_homebrew_leads_without_a_profile_line() {
  [[ -x /opt/homebrew/bin/brew ]] || return 0
  sandbox
  local read='print -r -- $(( ${path[(i)/opt/homebrew/bin]} < ${path[(i)/usr/bin]} )) $HOMEBREW_PREFIX'
  local want="1 /opt/homebrew" mode
  for mode in -c -lc; do
    eq "$want" "$(probe $mode "$read")" "zsh $mode from an empty environment" || return 1
  done
  eq "1 /opt/homebrew" "$(probe_tty '$(( ${path[(i)/opt/homebrew/bin]} < ${path[(i)/usr/bin]} )) $HOMEBREW_PREFIX')" \
    "an interactive shell"
}

# fzf's and zoxide's shell init is sourced from a cache, not printed by the
# tool at every start. The cache's first line names the binary it came from,
# so one that no longer matches (a Homebrew upgrade moves the path) is
# written again instead of being sourced.
test_tool_init_is_cached_and_follows_the_binary() {
  sandbox
  eq "1 1" "$(probe_tty '$+widgets[fzf-history-widget] $+functions[__zoxide_z]')" "fzf and zoxide after a first start" || return 1
  local f=$H/.cache/zsh-init/fzf.zsh sig now
  [[ -s $f && -s $H/.cache/zsh-init/zoxide.zsh ]] || { print -r -- "no cache under $H/.cache/zsh-init"; return 1; }
  IFS= read -r sig <$f
  print -r -- "# /gone/fzf 1"$'\n'"print -r -- RESULT:stale-cache-sourced" >|$f
  eq "1" "$(probe_tty '$+widgets[fzf-history-widget]')" "fzf after a start that found its cache stale" || return 1
  IFS= read -r now <$f
  eq "$sig" "$now" "the cache's first line, written again"
}

t "non-interactive startup is silent on a bare machine"    test_noninteractive_startup_is_silent
t "a ==== separator does not truncate an eval'd command"   test_separator_does_not_truncate
t ".zshenv still exits 0"                                  test_zshenv_exits_zero
t "every module loads, with no allowlist"                  test_every_module_loads
t "interactive startup is silent on a bare machine"        test_interactive_startup_is_silent
t "interactive git() is git.zsh's, not shadowed"           test_interactive_git_is_git_zsh
t "fpath ignores what the shell inherited"                 test_fpath_ignores_inheritance
t "~/.config/machine loads its tracked host file"          test_marker_loads_its_host
t "FORCE_HYPERLINK reaches Claude, not its tool shells"   test_hyperlinks_reach_claude_not_its_tools
t "Claude's shell takes bash globs and helper names"       test_claude_shell_takes_bash_habits
t "Homebrew leads /usr/bin with no ~/.zprofile line"       test_homebrew_leads_without_a_profile_line
t "tool init is cached and follows the binary"             test_tool_init_is_cached_and_follows_the_binary

print -r -- "----"
print -r -- "$PASS passed, $FAIL failed"
(( FAIL == 0 ))
