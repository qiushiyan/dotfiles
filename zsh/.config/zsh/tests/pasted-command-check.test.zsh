#!/usr/bin/env zsh
# A collapsed paste whose first line is a command this session has is blocked; typed commands, text before the paste, and unknown names pass.
# covers: claude/.claude/hooks/pasted-command-check.py
#
# Drives the WORKING-TREE hook with synthetic UserPromptSubmit payloads on
# stdin, shaped as Claude Code 2.1.331 gave them to a probe hook. The skills
# it looks for are fixtures under a throwaway HOME, account config dir and
# project; the hook writes nothing.

emulate -L zsh
setopt pipe_fail no_unset

DOT="${0:A:h:h:h:h:h}"
HOOK="$DOT/claude/.claude/hooks/pasted-command-check.py"
typeset -i PASS=0 FAIL=0

[[ -x "$HOOK" ]] || { print -u2 "pasted-command-check.test: no executable hook at $HOOK"; exit 1 }

SBX=$(mktemp -d "${TMPDIR:-/tmp}/pasted-command-check.XXXXXX") || exit 1
SBX=${SBX:A}
cleanup() {
  [[ -n "$SBX" && "$SBX" == /* && ( "$SBX" == /private/var/folders/* || "$SBX" == /private/tmp/* ) ]] \
    && rm -rf -- "$SBX"
}
trap cleanup EXIT
cd "$SBX" || exit 1

# Fixtures: a personal skill and a project skill; the account dir is empty.
H="$SBX/home" P="$SBX/project" C="$SBX/account"
mkdir -p "$H/.claude/skills/strategic-review" "$P/.claude/skills/pl-verify" "$C"
touch "$H/.claude/skills/strategic-review/SKILL.md" "$P/.claude/skills/pl-verify/SKILL.md"
git -C "$P" init -q || exit 1

tag() { print -rn -- $'\n\n<pasted_content id="d61f">\n'"$1"$'\n</pasted_content id="d61f">\n' }
payload() { jq -cn --arg p "$1" --arg c "$P" '{hook_event_name:"UserPromptSubmit",prompt:$p,cwd:$c}' }

# check <block|pass> <prompt> <label>
check() {
  local want="$1" prompt="$2" label="$3" out got
  out=$(payload "$prompt" | env -u CLAUDE_CONFIG_DIR HOME="$H" CLAUDE_CONFIG_DIR="$C" "$HOOK" 2>&1)
  if [[ "$out" == *'"decision": "block"'* ]]; then got=block
  elif [[ -z "$out" ]]; then got=pass
  else got="output: $out"; fi
  if [[ "$got" == "$want" ]]; then
    (( PASS++ )) || true; print -r -- "PASS ($want) $label"
  else
    (( FAIL++ )) || true; print -r -- "FAIL want=$want got=$got  $label"
  fi
}

BRIEF=$'Build session: 9b18\n\nOne generated commit moves 1,079 files.'

# --- a collapsed paste that opens with a command this session has: stopped ---
check block "$(tag "/strategic-review 12384"$'\n'"$BRIEF")" "personal skill under ~/.claude"
check block "$(tag "/pl-verify 12384"$'\n'"$BRIEF")" "project skill, session at the checkout root"

# --- anything else: passed --------------------------------------------------
check pass $'/strategic-review 12384\n'"$BRIEF" "expanded paste or typed command: Claude Code runs it"
check pass "please look at this$(tag "/strategic-review 12384"$'\n'"$BRIEF")" "words typed before the paste"
check pass "$(tag "/nonexistent-skill 1"$'\n'"$BRIEF")" "a name this session has no command for"

print -r -- "pasted-command-check: $PASS passed, $FAIL failed"
(( FAIL == 0 ))
