# secrets.zsh — the keys in ~/.secrets.shared and ~/.secrets stay in the shell
# that loads them. .zshrc calls _secrets_load; a key typed at the prompt
# ($EXA_API_KEY) works, and programs started from the shell do not inherit it,
# so an agent that prints its environment prints no key.
#
# A program gets a key in one of two ways: it runs in a checkout below that
# uses the key, or it is started through `with-secrets` (Codex's context7
# server, `ctx7`, `pi`). docs/zsh.md § Toolchain conventions.

# <checkout pattern> → the keys its programs and agents read from the environment.
typeset -gA SECRET_SCOPES=(
  "$HOME/dev/(|.worktrees/)itell*"     'ITELL_*|MOODLE_*|POSTHOG_MCP_API_KEY'
  "$HOME/dev/(|.worktrees/)slackkit*"  'OPENROUTER_API_KEY'
)

# Load both files. Names that hold no credential (an account id, a URL without
# a password) stay exported as the file wrote them.
_secrets_load() {
  emulate -L zsh -o extended_glob
  local file line name
  typeset -gaU _SECRET_NAMES=()
  for file in ~/.secrets.shared ~/.secrets; do
    [[ -r $file ]] || continue
    source $file
    for line in "${(@f)$(<$file)}"; do
      name=${${line##[[:space:]]#(export[[:space:]]##|)}%%=*}
      [[ $line == *=* && $name == [A-Za-z_][A-Za-z0-9_]# ]] || continue
      [[ $name == *(TOKEN|KEY|SECRET|PASSWORD|DATABASE_URL)* ]] && _SECRET_NAMES+=($name)
    done
  done
  autoload -Uz add-zsh-hook
  add-zsh-hook chpwd _secrets_scope
  _secrets_scope
}

# Export the keys the current checkout uses, and no other.
_secrets_scope() {
  emulate -L zsh -o extended_glob
  local dir name keys=''
  for dir in ${(k)SECRET_SCOPES}; do
    [[ $PWD/ == ${~dir}/* ]] && keys+="|${SECRET_SCOPES[$dir]}"
  done
  for name in $_SECRET_NAMES; do
    if [[ -n $keys && $name == (${~keys#\|}) ]]; then typeset -gx $name; else typeset -g +x $name; fi
  done
}

# Pi reads its provider keys from the environment, wherever it is started.
pi() { with-secrets OPENROUTER_API_KEY EXA_API_KEY -- pi "$@" }
