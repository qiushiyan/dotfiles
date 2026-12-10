# Command records belong to a shell session; the pane recorder owns output.
# The `cout` binary on PATH (~/dev/cout, whose README owns the design) is the
# recorder and the copy command; these hooks mark where each command starts
# and ends in the pane's output stream. The pane is a Rex block.

_cout_mark() {
  # Private OSC frames travel in the same ordered byte stream as program output.
  # Ordinary OSC 133 prompts from nested/remote shells are just recorded text.
  print -rn -- $'\e]777;cout;'"${_cout_store:t};$1"$'\a'
}

_cout_preexec() {
  emulate -L zsh
  (( _cout_broken )) && return 0
  local -a words=("${(@z)1}")
  local word copying=0
  if [[ $words[1] == cout ]]; then
    copying=1
    for word in "${words[@]}"; do
      case $word in
        ';'|'&'|'&&'|'|'|'||'|$'\n') copying=0 ;;
      esac
    done
  fi
  # cout is standalone; inside a compound command the readiness gate refuses it.
  (( copying )) && return 0
  if [[ -z $_cout_store ]] && ! _cout_start; then
    _cout_broken=1
    return 0
  fi
  _cout_publish 0
  (( ++_cout_sequence ))
  _cout_last="$_cout_session-$_cout_sequence"
  # The command text and the directory it runs from, both in place before the
  # start marker.
  if ! (umask 077; print -rn -- "$1" > "$_cout_store/$_cout_last.command" &&
      print -rn -- "$PWD" > "$_cout_store/$_cout_last.cwd") 2>/dev/null; then
    print -u2 'cout: recording stopped; run zshreload to restart it.'
    _cout_pending=0
    _cout_broken=1
    return 0
  fi
  _cout_pending=1
  _cout_mark "B;$_cout_last;${COLUMNS:-80};${LINES:-24}"
  return 0
}

_cout_finish() {
  if (( _cout_pending )); then
    _cout_mark "E;$_cout_last"
    _cout_pending=0
  fi
}

_cout_precmd() {
  emulate -L zsh
  if (( ! _cout_broken )) && [[ -n $_cout_store ]]; then
    _cout_finish
    # Publish the expected completion ID. Readers wait for that exact record;
    # recorder lag must never make cout silently select the previous command.
    _cout_publish 1
  fi
  return 0
}

# The shell's state goes to the store as "<ready> <session> <latest id>",
# replaced by rename so a copy never reads half of it. zf_mv is zsh/files' mv as a builtin: the prompt forks nothing.
_cout_publish() {
  print -rn -- "$1 $_cout_session $_cout_last" > "$_cout_store/state.tmp" &&
    zf_mv -f "$_cout_store/state.tmp" "$_cout_store/state"
} 2>/dev/null

_cout_start() {
  emulate -L zsh
  local -a setup=("${(@f)$(command cout setup --pane "$_cout_pane")}")
  (( ${#setup} == 2 )) || return 1
  typeset -g _cout_store=$setup[1] _cout_session=$setup[2]
  _cout_mark "S;$_cout_session;$$"
}

_cout_setup() {
  emulate -L zsh
  [[ -o interactive ]] || return 0
  [[ $TERM_PROGRAM == rex && -n ${REX_BLOCK:-} ]] || return 0
  zmodload -F zsh/files b:zf_mv || return 0
  # Initialize on the first real command, keeping setup's process out of
  # shell startup.
  typeset -g _cout_store='' _cout_session='' _cout_pending=0 _cout_pane=$REX_BLOCK
  typeset -g _cout_sequence=0 _cout_last=- _cout_broken=0
  autoload -Uz add-zsh-hook
  add-zsh-hook preexec _cout_preexec
  add-zsh-hook precmd _cout_precmd
  add-zsh-hook zshexit _cout_finish
}
