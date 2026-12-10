#!/usr/bin/env zsh
# A Planlab merge started by land-wait or `gh pr merge` is reminded once at a turn end that sees it merged, unless its closeout check ran.
# covers: claude/.claude/hooks/closeout-owed.py claude/.claude/hooks/block-dangerous-git.py
#
# Drives the WORKING-TREE hook with synthetic PostToolUse(Bash) and Stop
# payloads on stdin. Stop prints one JSON document with additionalContext when
# it reminds, nothing otherwise.
#
# ISOLATION. The hook runs under `env -i` with HOME and XDG_STATE_HOME inside
# this suite's sandbox and a PATH of the sandbox's bin and /usr/bin:/bin, where
# `gh` is a stub that prints a chosen state and logs its arguments, so the real
# gh never runs. Session ids carry this run's pid, and the last case asserts
# none of them reached the real state directory.

emulate -L zsh
setopt pipe_fail no_unset

DOT="${0:A:h:h:h:h:h}"
HOOK="$DOT/claude/.claude/hooks/closeout-owed.py"
PY=${commands[python3]}
typeset -i PASS=0 FAIL=0 NSID=0
typeset OUT="" SID=""

[[ -x "$HOOK" ]] || { print -u2 "closeout-owed.test: no executable hook at $HOOK"; exit 1 }
REAL_STATE="${XDG_STATE_HOME:-$HOME/.local/state}/claude-hooks/closeout-owed"
BARE=/usr/bin:/bin
if env -i PATH="$BARE" /bin/sh -c 'command -v gh' >/dev/null 2>&1; then
  print -u2 "closeout-owed.test: $BARE holds a gh, so no stub can stand in for it"; exit 1
fi

SBX=$(mktemp -d "${TMPDIR:-/tmp}/closeout-owed.XXXXXX") || exit 1
SBX=${SBX:A}
cleanup() {
  [[ -n "$SBX" && "$SBX" == /* && ( "$SBX" == /private/var/folders/* || "$SBX" == /private/tmp/* ) ]] \
    && rm -rf -- "$SBX"
}
trap cleanup EXIT
cd "$SBX" || exit 1

H="$SBX/home"; STATE="$SBX/state"; BIN="$SBX/bin"
WT="$H/dev/.worktrees/main/loopy/memory-saves"; MAIN="$H/dev/planlab/main"; OTHER="$H/dev/itell"
mkdir -p "$BIN" "$WT" "$MAIN" "$OTHER"
typeset -a HOOK_ENV=(HOME="$H" XDG_STATE_HOME="$STATE" PATH="$BIN:$BARE")

pass() { (( PASS++ )) || true; print -r -- "PASS $1" }
fail() { (( FAIL++ )) || true; print -r -- "FAIL $1"; [[ -z "${2-}" ]] || print -r -- "    $2" }

# gh_says <state> [number]: a gh stub answering `gh pr view` with that state.
gh_says() {
  print -r -- "#!/bin/sh
echo \"\$*\" >> '$SBX/gh.args'
echo '{\"number\": ${2:-12139}, \"state\": \"$1\"}'" > "$BIN/gh"
  chmod +x "$BIN/gh"
}

new_sid() { (( NSID++ )); SID="co-test-$$-$NSID" }

# bash_ran <cwd> <command> [stdout]: a PostToolUse(Bash) payload, its
# tool_response carrying the command's stdout.
bash_ran() {
  OUT=$(jq -cn --arg s "$SID" --arg d "$1" --arg c "$2" --arg o "${3-}" \
      '{hook_event_name:"PostToolUse",tool_name:"Bash",session_id:$s,cwd:$d,tool_input:{command:$c},tool_response:{stdout:$o,stderr:"",interrupted:false}}' \
    | env -i $HOOK_ENV "$PY" "$HOOK")
}
CHECKED='pr        done   #12139 merged 2026-11-22T13:03 as 9747bcdf7e8, head branch loopy/memory-saves: "x"'
stop() {
  OUT=$(jq -cn --arg s "$SID" --arg d "$1" '{hook_event_name:"Stop",session_id:$s,cwd:$d,stop_hook_active:false}' \
    | env -i $HOOK_ENV "$PY" "$HOOK")
}
# reminded <#N>: Stop printed one JSON document that adds Stop context (no
# decision), naming the PR and the closeout skill.
reminded() {
  [[ -n "$OUT" ]] || return 1
  print -r -- "$OUT" | jq -e --arg n "$1" '.hookSpecificOutput
    | .hookEventName == "Stop" and (has("decision") | not)
      and (.additionalContext | contains($n) and contains("pl-closeout"))' >/dev/null 2>&1
}

# H1: a background land-wait merge, then the turn ends with the PR merged: one reminder, then silence
new_sid; gh_says MERGED
bash_ran "$WT" '.agents/skills/pl-land/scripts/land-wait.sh 12139 --merge > /tmp/x/land-wait.txt 2>&1'
stop "$WT"
reminded '#12139' && pass "H1 the merged PR is reminded, naming the skill" || fail "H1 reminder" "$OUT"
stop "$WT"
[[ -z "$OUT" ]] && pass "H1 a second turn end is silent" || fail "H1 once" "$OUT"

# H2: still open at the turn end: silent and still owed; merged at a later turn end: reminded
new_sid; gh_says OPEN
bash_ran "$WT" 'land-wait.sh 12139 --merge'
stop "$WT"
[[ -z "$OUT" ]] && pass "H2 an open PR is silent" || fail "H2 open" "$OUT"
gh_says MERGED; stop "$WT"
reminded '#12139' && pass "H2 it is reminded once it merged" || fail "H2 later" "$OUT"

# H3: the closeout check ran for the PR: no reminder, and GitHub is not asked
new_sid; gh_says MERGED; : > "$SBX/gh.args"
bash_ran "$MAIN" 'gh pr merge 12139 --squash --match-head-commit abc'
bash_ran "$MAIN" 'python3 ~/.local/share/dotfiles/planlab-skills/pl-closeout/scripts/closeout_check.py 12139' "$CHECKED"
stop "$MAIN"
[[ -z "$OUT" && ! -s "$SBX/gh.args" ]] && pass "H3 a begun closeout is not reminded or asked" || fail "H3 begun" "$OUT $(cat $SBX/gh.args)"

# H4: outside every project nothing is recorded
new_sid; gh_says MERGED
bash_ran "$OTHER" 'gh pr merge 5 --squash'
stop "$OTHER"
[[ -z "$OUT" && ! -e "$STATE/claude-hooks/closeout-owed/$SID.json" ]] && pass "H4 another project is ignored" || fail "H4 other" "$OUT"

# H10: a plain `gh pr merge N` is a merge
new_sid; gh_says MERGED 777
bash_ran "$MAIN" 'gh pr merge 777 --squash'
stop "$MAIN"
reminded '#777' && pass "H10 gh pr merge names its PR" || fail "H10 gh merge" "$OUT"

stale=("$REAL_STATE"/co-test-$$-*(N))
(( $#stale == 0 )) && pass "H9 the real state directory holds no test record" || fail "H9 real state" "${stale[*]}"

print -r -- "PASS $PASS  FAIL $FAIL"
(( FAIL == 0 ))
