#!/usr/bin/env zsh
# Claude Code's dangerous-rm prompt is approved only when every removal provably stays inside a temp directory; unresolvable, rebound or find/xargs-fed targets keep it.
# covers: claude/.claude/hooks/answer-rm-prompts.py claude/.claude/hooks/block-dangerous-git.py
#
# Drives the WORKING-TREE hook with synthetic PermissionRequest payloads on
# stdin. The hook prints an allow decision or nothing; it writes only its log,
# which CLAUDE_RM_PROMPTS_LOG points into this suite's sandbox. A sandbox HOME
# cannot replace that lever: a HOME under $TMPDIR is itself a temp root, which
# would turn the `~/…` row into an approval.

emulate -L zsh
setopt pipe_fail no_unset

DOT="${0:A:h:h:h:h:h}"
HOOK="$DOT/claude/.claude/hooks/answer-rm-prompts.py"
typeset -i PASS=0 FAIL=0

[[ -x "$HOOK" ]] || { print -u2 "answer-rm-prompts.test: no executable hook at $HOOK"; exit 1 }

# The sandbox holds the log and the symlink fixture; the suite runs from it,
# and it is removed only once it is checked to be a temp directory.
SBX=$(mktemp -d "${TMPDIR:-/tmp}/answer-rm-prompts.XXXXXX") || exit 1
SBX=${SBX:A}
cleanup() {
  [[ -n "$SBX" && "$SBX" == /* && ( "$SBX" == /private/var/folders/* || "$SBX" == /private/tmp/* ) ]] \
    && rm -rf -- "$SBX"
}
trap cleanup EXIT
cd "$SBX" || exit 1
export CLAUDE_RM_PROMPTS_LOG="$SBX/log.jsonl"
ln -s "$HOME" "$SBX/to-home"

T=/tmp/answer-rm-prompts-cases   # targets are only read, never created
U=$(id -u)

payload() { jq -cn --arg c "$1" --argjson s "${2:-[]}" '{tool_name:"Bash",tool_input:{command:$c},permission_suggestions:$s,cwd:"/tmp"}' }

# check <approve|defer> <payload> <label>
check() {
  local want="$1" json="$2" label="$3" out got
  out=$(print -r -- "$json" | "$HOOK" 2>&1)
  if [[ "$out" == *'"behavior": "allow"'* ]]; then got=approve
  elif [[ -z "$out" ]]; then got=defer
  else got="output: $out"; fi
  if [[ "$got" == "$want" ]]; then
    (( PASS++ )) || true; print -r -- "PASS ($want) ${label//$'\n'/⏎}"
  else
    (( FAIL++ )) || true; print -r -- "FAIL want=$want got=$got  ${label//$'\n'/⏎}"
  fi
}
t() { check "$1" "$(payload "$2")" "$2" }

# --- no removal: what Claude Code would have run had it parsed the command ----
t approve "python3 - <<'EOF'
p='src/universal-index/search-corpus.ts'
s=open(p).read()
a='''  const typeFilter = sourceTypes?.length ? (params.push([...sourceTypes]), \`AND d.\"sourceType\" = ANY(\$\${params.length}::text[])\`) : '';'''
assert a in s; s=s.replace(a,'x',1)
open(p,'w').write(s)
EOF
sed -n 780,830p src/universal-index/search.test.ts"

# --- removals inside a temp directory ------------------------------------------
t approve "X=$T; rm -rf \$X/junk"
t approve "S=$T/scratch; du -sh \$S/*; rm -rf \$S/mut \$S/*.bak \$S/g-*.json"
t approve "cd $T && rm -rf build node_modules"
t approve "rm -rf \$TMPDIR/answer-rm-prompts-case"
t approve "rm -rf /tmp/claude-$U/some-project/some-session"

# --- the prompt stays -----------------------------------------------------------
t defer "Q=$T/q; L=$T/l; rm -rf \"\$L/\$(cat \$Q/lane.thread)\""   # quoted substitution
t defer "rm -rf \$(cat files.txt)"                                 # unquoted substitution
t defer "rm -f -- \"\$failed_root/\$sha\""                          # variable set elsewhere
t defer "S=/tmp; rm -rf \$S/*"
t defer "rm -rf /tmp"                                              # a temp root itself
t defer "rm -rf /tmp/../Users/someone"
t defer "rm -rf /tmp/claude-$U/some-project"                       # every session's scratchpads
t defer "rm -rf ~/dev/scratch"
t defer "rm -rf build"                                             # relative, cwd unknown
t defer "(cd $T && true); rm -rf build"                            # a subshell cd does not leak
t defer "S=$T; S=\$(pwd); rm -rf \$S/y"                             # rebound to a substitution
t defer "S=$T; for S in / /etc; do rm -rf \$S/y; done"             # rebound by a loop
t defer "find $T -name '*.o' -delete"
t defer "ls | xargs rm -f"
t defer "rm -rf $SBX/to-home/"                                     # a trailing slash follows the link

# --- which prompts it answers ----------------------------------------------------
check defer "$(payload "rm -rf $T/x" '[{"type":"addRules","rules":[{"toolName":"Bash","ruleContent":"rm"}],"behavior":"allow","destination":"localSettings"}]')" "a prompt that offers a rule (not a safety check)"
check defer "$(jq -cn --arg c "rm -rf $T/x" '{tool_name:"Bash",tool_input:{command:$c}}')" "no permission_suggestions field"

print "\n$PASS passed, $FAIL failed"
(( FAIL == 0 ))
