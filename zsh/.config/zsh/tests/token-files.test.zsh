#!/usr/bin/env zsh
# Commands and Reads that would print a file of saved tokens are refused with the token list; everything that uses a token passes.
# covers: claude/.claude/hooks/token_files.py claude/.claude/hooks/block-dangerous-git.py scripts/.local/bin/planlab-tokens claude/.claude/settings.json
#
# Drives the working-tree hooks with synthetic payloads under a throwaway HOME
# holding fake tokens. The refused rows are the shapes that printed tokens in
# December 2026; the passing rows are how agents used the file that month.

emulate -L zsh
setopt pipe_fail no_unset

DOT="${0:A:h:h:h:h:h}"
HOOKS="$DOT/claude/.claude/hooks"
typeset -i PASS=0 FAIL=0
RUN=$(mktemp -d "${${TMPDIR:-/tmp}%/}/token-files-test.XXXXXX") || exit 1
trap 'cd /; command rm -rf -- "$RUN"' EXIT
export HOME="$RUN/home"
mkdir -p "$HOME/.planlab" && cd "$HOME" || exit 1
SECRET=Zq7fakeSecretfakeSecretfakeSecret0123456789
print -rl -- "PLANLAB_BACKSTAGE_TOKEN=backstage.planlab.example:$SECRET" \
  "PLANLAB_TOKEN_DEMO=planlab.example:demo-space:$SECRET" "ODD_TOKEN=$SECRET" > .planlab/.env
print -r -- "export EXA_API_KEY=$SECRET" > .secrets.shared

ok() { (( PASS++ )) || true; print -r -- "PASS $1" }
no() { (( FAIL++ )) || true; print -r -- "FAIL $1"; [[ -n ${2:-} ]] && print -r -- "    $2" }

# t <want-exit> <command>
t() {
  local out rc
  out=$(jq -cn --arg c "$2" '{tool_name:"Bash",tool_input:{command:$c}}' | "$HOOKS/block-dangerous-git.py" 2>&1); rc=$?
  if (( rc != $1 )); then no "want=$1 got=$rc  ${2//$'\n'/⏎}" "$out"
  elif [[ $out == *fakeSecret* ]]; then no "the refusal shows a secret: $2"
  else ok "($rc) ${2//$'\n'/⏎}"; fi
}

t 2 "sed -E 's/(:[^:=]+:)[A-Za-z0-9_-]{16,}/\\1<hidden>/' ~/.planlab/.env | cut -c1-110"
t 2 'grep -rn demo-space notes.md ~/.planlab 2>/dev/null | head -4'
t 2 'for f in ~/.planlab/.env .env.local; do [ -f "$f" ] && grep -oE "^[A-Z_]*TOKEN[A-Z_]*=[^:]*:[^:]*" "$f"; done'
t 2 'planlab --help | head; grep -o "^[A-Z_]*TOKEN[A-Z_]*=[^:]*:[^:]*" ~/.planlab/.env .env.local 2>/dev/null | cut -c1-120'
t 2 'cat ~/.planlab/.env; exit 3'
t 2 'cd ~/.planlab && cat .env'
t 2 "ssh mini 'cat ~/.planlab/.env'"
t 2 'cat ~/.planlab/.env >/dev/null | head -5'            # zsh sends it to both
t 2 'cat ~/.secrets.shared'
t 2 'tail -2 ~/.bench/.env'

t 0 '. ~/.planlab/.env; curl -H "Authorization: Bearer ${T##*:}" https://x'
t 0 'pnpm exec tsx --env-file="$HOME/.planlab/.env" a.ts'
t 0 "T=\$(grep '^PLANLAB_TOKEN_DEMO=' ~/.planlab/.env | cut -d= -f2-); echo \${#T}"
t 0 'T="$(grep -m1 ^A= ~/.planlab/.env)"'
t 0 '( umask 077; { cat ~/.secrets.shared; echo; } > /tmp/lane.env )'
t 0 'cut -d= -f1 ~/.planlab/.env | sort'
t 0 "sed -E 's/=.*/=<hidden>/' ~/.planlab/.env"
t 0 'grep -c TOKEN ~/.planlab/.env; ls -la ~/.planlab; stat ~/.planlab/.env'
t 0 "grep -E '_(EXPIRES|MINTED)' ~/.planlab/.env"
t 0 "grep -n '~/.planlab/.env' docs/*.md"
t 0 'git commit -m "docs: cat ~/.planlab/.env prints tokens"'
t 0 'planlab --region us backstage loopy status | grep us.planlab.ai'
t 0 'echo "export NEW_KEY=1" >> ~/.secrets.shared'

# The refusal answers what the agent was after.
out=$(jq -cn '{tool_input:{command:"cat ~/.planlab/.env"}}' | "$HOOKS/block-dangerous-git.py" 2>&1)
[[ $out == *"PLANLAB_TOKEN_DEMO"*"planlab.example, workspace demo-space"* && $out == *"ODD_TOKEN"*"no host saved"* ]] \
  && ok "the refusal lists names, hosts and workspaces" || no "refusal text" "$out"

r() {
  local rc; jq -cn --arg p "$2" '{tool_name:"Read",tool_input:{file_path:$p}}' | "$HOOKS/token_files.py" >/dev/null 2>&1; rc=$?
  (( rc == $1 )) && ok "Read ($rc) $2" || no "Read want=$1 got=$rc $2"
}
r 2 "$HOME/.planlab/.env"
r 2 "$HOME/.secrets.shared"
r 0 "$HOME/dev/planlab/.env.example"

# A Read of each file reaches the hook; a Read of anything else starts nothing.
jq -e '[.hooks.PreToolUse[] | select(.matcher == "Read") | .hooks[] | select(.command | endswith("/token_files.py")) | .if]
  == ["Read(~/.planlab/**)","Read(~/.secrets)","Read(~/.secrets.shared)","Read(~/.bench/.env)"]' \
  "$DOT/claude/.claude/settings.json" >/dev/null && ok "settings.json wires the Read check" || no "settings.json Read wiring"

print -- "----"
print -- "$PASS passed, $FAIL failed"
(( FAIL == 0 ))
