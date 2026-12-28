#!/usr/bin/env zsh
# Claude Code's dangerous-rm prompt is approved only when every removal stays inside a temp directory, a linked worktree or a handoff topic; unresolvable, rebound or find/xargs-fed targets are refused with a message.
# covers: claude/.claude/hooks/answer-rm-prompts.py claude/.claude/hooks/block-dangerous-git.py
#
# Drives the WORKING-TREE hook with synthetic PermissionRequest payloads on
# stdin. The hook prints an allow or deny decision, or nothing for a prompt
# that is not this safety check; it writes only its log,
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

# check <approve|refuse|silent> <payload> <label>
check() {
  local want="$1" json="$2" label="$3" out got
  out=$(print -r -- "$json" | "$HOOK" 2>&1)
  if [[ "$out" == *'"behavior": "allow"'* ]]; then got=approve
  elif [[ "$out" == *'"behavior": "deny", "message": "'* ]]; then got=refuse
  elif [[ -z "$out" ]]; then got=silent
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

# --- refused -----------------------------------------------------------
t refuse "Q=$T/q; L=$T/l; rm -rf \"\$L/\$(cat \$Q/lane.thread)\""   # quoted substitution
t refuse "rm -rf \$(cat files.txt)"                                 # unquoted substitution
t refuse "rm -f -- \"\$failed_root/\$sha\""                          # variable set elsewhere
t refuse "S=/tmp; rm -rf \$S/*"
t refuse "rm -rf /tmp"                                              # a temp root itself
t refuse "rm -rf /tmp/../Users/someone"
t refuse "rm -rf /tmp/claude-$U/some-project"                       # every session's scratchpads
t refuse "rm -rf ~/dev/scratch"
t refuse "rm -rf build"                                             # relative, cwd unknown
t refuse "(cd $T && true); rm -rf build"                            # a subshell cd does not leak
t refuse "S=$T; S=\$(pwd); rm -rf \$S/y"                             # rebound to a substitution
t refuse "S=$T; for S in / /etc; do rm -rf \$S/y; done"             # rebound by a loop
t refuse "find $T -name '*.o' -delete"
t refuse "ls | xargs rm -f"
t refuse "rm -rf $SBX/to-home/"                                     # a trailing slash follows the link

# --- worktrees and handoffs -------------------------------------------------------
# Under a HOME of the suite's own that is outside both temp roots: /tmp, and the
# TMPDIR these cases are given.
H=$(mktemp -d "$(getconf DARWIN_USER_TEMP_DIR)/answer-rm-prompts-home.XXXXXX") || exit 1
H=${H:A}
cleanup_home() { [[ "$H" == /private/var/folders/*/answer-rm-prompts-home.* ]] && rm -rf -- "$H" }
trap 'cleanup_home; cleanup' EXIT
W="$H/dev/.worktrees/repo/area/topic"
mkdir -p "$H/tmp" "$W/app/src" "$H/dev/repo/.git" "$H/dev/repo/app"
print 'gitdir: elsewhere' > "$W/.git"
h() { HOME="$H" TMPDIR="$H/tmp" t "$@" }

h approve "rm -f $W/app/zz-probe.test.ts"
h approve "cd $W && rm -f app/scripts/m13-*.ts app/.x.\$\$.sh"
h approve "E=~/dev/.handoffs/repo/topic; for r in \$E/x.evidence/runs/a-*; do rm -f \$r/l.log; done"
h refuse "rm -rf $W"
h refuse "cd $W && rm -rf *"
h refuse "rm -f $W/.git"
h refuse "rm -rf ~/dev/.worktrees/repo/area"
h refuse "for x in a b; do rm -rf $W/app/\$x; done"               # an empty value takes the folder's work
h refuse "rm -rf ~/dev/repo/app"                                   # a main checkout
h refuse "rm -rf ~/dev/.handoffs/repo/topic"
h refuse "rm -rf ~"

# --- parts known only at run time --------------------------------------------------
t approve "S=$T; for x in a b; do rm -rf \$S/\$x; done"
t approve "S=$T; run() { rm -rf \"\$S/\$1\"; }; run a"
t approve "case \$x in a) echo one;; esac; eval \"\$y\""             # names no removal
t refuse "S=/tmp; rm -rf \$S/\$x"
t refuse "S=$T; rm -rf \$S/\$x/../../.."
t refuse "for d in $T/a/b $T/c; do rm -rf \$d/../..; done"
t refuse "for d in $T/a ~/dev; do rm -rf \$d/x; done"
t refuse "cd $T; cd \$x; rm -rf build"
t refuse "S=$T; eval \"rm -rf \$S/x\""

# --- which prompts it answers ----------------------------------------------------
check silent "$(payload "rm -rf $T/x" '[{"type":"addRules","rules":[{"toolName":"Bash","ruleContent":"rm"}],"behavior":"allow","destination":"localSettings"}]')" "a prompt that offers a rule (not a safety check)"
check silent "$(jq -cn --arg c "rm -rf $T/x" '{tool_name:"Bash",tool_input:{command:$c}}')" "no permission_suggestions field"

print "\n$PASS passed, $FAIL failed"
(( FAIL == 0 ))
