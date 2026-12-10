#!/usr/bin/env zsh
# Tab on `brief start <word>` completes to the slug brief resolve returns, and keeps a typed word its matches do not prefix.
# covers: zsh/.config/zsh/git.zsh
#
# Both cases broke before (13cb3643): zsh's matchers filtered out the
# binary's answer, and compadd -U then erased a word no match starts with.
# Which slugs a word reaches is tested in ~/dev/brief. Each case types into an
# interactive zsh on a pty (script(1)) under a throwaway $HOME whose
# ~/.local/bin/brief is a stub serving fixed answers and logging each call,
# so no case reads a real corpus. The completion styles are oh-my-zsh's,
# which this config runs: menu select and its case-insensitive matcher-list.

emulate -L zsh
setopt pipe_fail no_unset

DOT="${0:A:h:h:h:h:h}"
MODULE="$DOT/zsh/.config/zsh/git.zsh"
typeset -i PASS=0 FAIL=0
SB="" H=""

[[ -f "$MODULE" ]] || { print -u2 "brief-completion.test: no git.zsh at $MODULE"; exit 1 }

t() {
  local name="$1"; shift
  local log; log=$(mktemp "${TMPDIR:-/tmp}/brief-comp-log.XXXXXX")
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

# The stub answers as the binary does: candidates on stdout at exit 0, a
# reason on stderr at exit 1.
sandbox() {
  SB=$(mktemp -d "${${TMPDIR:-/tmp}%/}/brief-comp-test.XXXXXX")
  H="$SB/home"
  mkdir -p "$H/.local/bin"
  cat >"$H/.local/bin/brief" <<'EOF'
#!/bin/sh
printf '%s\n' "$*" >>"$HOME/calls"
case "$*" in
  'resolve sandbox-utf') echo sandbox-textdecoder-utf16le ;;
  'resolve wording') printf '%s\n' degraded-platform-wording long-read-wording ;;
  *) echo "brief: error: no brief matching \"${2-}\"" >&2; exit 1 ;;
esac
EOF
  chmod +x "$H/.local/bin/brief"
  : >"$H/calls"
}

# lines <file>: how many lines it holds (0 when absent).
lines() {
  [[ -s $1 ]] || { print 0; return }
  local -a l=("${(@f)$(<$1)}")
  print -r -- $#l
}

# until_lines <file> <n>: wait, up to 5 s, until <file> holds <n> lines.
until_lines() {
  local i
  for i in {1..250}; do (( $(lines $1) >= $2 )) && return 0; sleep 0.02; done
  return 1
}

# drive <text> <tabs>: type <text> into a fresh interactive zsh once its line
# editor is up (zle-line-init, not precmd: keys sent before zle takes the tty
# meet the cooked line discipline), then press Tab <tabs> times; after each
# Tab ^Xd appends $BUFFER to the sandbox, and the next key waits for that
# line, so each Tab runs on a settled line as a person types. Prints the last
# buffer.
drive() {
  local text=$1 i
  local -i tabs=$2
  rm -f "$H/ready" "$H/buffer"
  {
    print -r -- "zmodload zsh/complist; autoload -Uz compinit; compinit -u -D"
    print -r -- "zstyle ':completion:*:*:*:*:*' menu select"
    print -r -- "zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'"
    print -r -- "source ${(q)MODULE}; compdef _brief brief b"
    print -r -- 'dumpbuf() { print -r -- "$BUFFER" >>"$HOME/buffer" }; zle -N dumpbuf; bindkey "^Xd" dumpbuf'
    print -r -- 'zle-line-init() { : >"$HOME/ready" }; zle -N zle-line-init'
    for i in {1..250}; do [[ -e $H/ready ]] && break; sleep 0.02; done
    print -rn -- "$text"
    for (( i = 1; i <= tabs; i++ )); do
      print -rn -- $'\t\x18d'
      until_lines "$H/buffer" $i || break
    done
    print -rn -- $'\x15'
    print -r -- 'exit'
  } | script -q /dev/null env -i HOME="$H" TERM=xterm USER="${USER:-}" \
      TMPDIR="${TMPDIR:-/tmp}" PATH=/usr/bin:/bin:/usr/sbin:/sbin zsh -f -i >/dev/null 2>&1
  [[ -s $H/buffer ]] || return 0
  local -a got=("${(@f)$(<"$H/buffer")}")
  print -r -- "$got[-1]"
}

calls() { print -r -- "$(<"$H/calls")"; }

# A word no slug starts with completes to the one slug the binary returns:
# zsh's matchers would have filtered it out. The one call proves the stub,
# not a real brief, answered.
test_gapped_word_completes() {
  sandbox
  eq "brief start sandbox-textdecoder-utf16le " "$(drive 'brief start sandbox-utf' 1)" "buffer" || return 1
  eq "resolve sandbox-utf" "$(calls)" "calls to the stub"
}

# Matches that do not all start with the word keep it on the first Tab, where
# zsh would replace it with their empty common prefix; the second Tab starts
# the menu on the first match.
test_unprefixed_matches_keep_the_word() {
  sandbox
  eq "brief start wording" "$(drive 'brief start wording' 1)" "after one Tab" || return 1
  eq "brief start degraded-platform-wording " "$(drive 'brief start wording' 2)" "after two Tabs"
}

t "a gapped word completes to the slug the binary returns"             test_gapped_word_completes
t "matches the word does not prefix keep it; the next Tab cycles"      test_unprefixed_matches_keep_the_word

rm -rf "${TMPDIR:-/tmp}"/brief-comp-test.*(N)
print -r -- "----"
print -r -- "$PASS passed, $FAIL failed"
(( FAIL == 0 ))
