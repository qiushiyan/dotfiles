#!/usr/bin/env zsh
# Programs inherit no saved key outside the checkouts that use it, an exported one from an older shell included; with-secrets passes the named ones.
# covers: zsh/.config/zsh/secrets.zsh scripts/.local/bin/with-secrets
#
# Runs under an empty environment and a throwaway HOME holding fake keys.

emulate -L zsh
setopt pipe_fail no_unset

DOT="${0:A:h:h:h:h:h}"
typeset -i PASS=0 FAIL=0
H=$(mktemp -d "${${TMPDIR:-/tmp}%/}/secrets-test.XXXXXX") || exit 1
trap 'rm -rf -- "$H"' EXIT
cd "$H" || exit 1
mkdir -p dev/itell/apps dev/.worktrees/itell/fix dev/planlab
print -rl -- 'export ITELL_STAGING_API_KEY=itell' 'export EXA_API_KEY="exa key"' 'export OP_ACCOUNT=acct' > .secrets.shared
print -r -- 'PLAIN_TOKEN=plain' > .secrets

eq() {  # eq <what> <expected> <actual>
  if [[ $2 == "$3" ]]; then (( PASS++ )) || true; print -r -- "PASS $1"
  else (( FAIL++ )) || true; print -r -- "FAIL $1: expected ${(qqq)2}, got ${(qqq)3}"; fi
}
# inherits <dir>: the names a program started there gets, from a shell whose parent exported a key.
inherits() {
  env -i HOME=$H PATH=/usr/bin:/bin EXA_API_KEY=stale zsh -fc \
    "source $DOT/zsh/.config/zsh/secrets.zsh; cd ~; _secrets_load; cd $1; env" | grep -oE '^(ITELL|EXA|OP|PLAIN)[A-Z_]*' | sort | tr '\n' ' '
}
eq "home: no key, the account id stays" "OP_ACCOUNT " "$(inherits '~')"
eq "another project: no key" "OP_ACCOUNT " "$(inherits '~/dev/planlab')"
eq "iTELL: its own keys" "ITELL_STAGING_API_KEY OP_ACCOUNT " "$(inherits '~/dev/itell/apps')"
eq "an iTELL worktree too" "ITELL_STAGING_API_KEY OP_ACCOUNT " "$(inherits '~/dev/.worktrees/itell/fix')"
eq "leaving iTELL takes them away" "OP_ACCOUNT " "$(inherits '~/dev/itell; cd ~')"
eq "the shell itself still has the key" "exa key" "$(env -i HOME=$H PATH=/usr/bin:/bin zsh -fc "source $DOT/zsh/.config/zsh/secrets.zsh; _secrets_load; print -rn -- \$EXA_API_KEY")"

ws() { env -i HOME=$H PATH=/usr/bin:/bin "$DOT/scripts/.local/bin/with-secrets" "$@" }
eq "with-secrets passes the named key and no other" "exa key|" "$(ws EXA_API_KEY -- sh -c 'printf "%s|%s" "$EXA_API_KEY" "${PLAIN_TOKEN:-}"')"
ws EXA_API_KEY MISSING_KEY -- sh -c 'exit 7' 2>/dev/null; eq "a missing key does not stop the command, whose status comes back" 7 $?
ws EXA_API_KEY 2>/dev/null; eq "no command is a usage error" 2 $?

print -- "----"
print -- "$PASS passed, $FAIL failed"
(( FAIL == 0 ))
