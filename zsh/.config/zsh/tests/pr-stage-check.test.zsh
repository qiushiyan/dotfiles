#!/usr/bin/env zsh
# A Planlab session's first `gh pr create` is refused once when a ≥200-line code diff lacks review or model-facing changes lack a prompt check.
# covers: claude/.claude/hooks/pr-stage-check.py claude/.claude/hooks/block-dangerous-git.py
#
# Drives the WORKING-TREE hook with synthetic PreToolUse payloads on stdin.
# Exit 2 = the hook refused the call, exit 0 with nothing printed = passed.
#
# ISOLATION. The hook runs under `env -i` with HOME and XDG_STATE_HOME inside
# this suite's sandbox and a PATH of the sandbox's bin and /usr/bin:/bin, where
# `claude-steps` is a stub that prints a chosen document, so the real one never
# runs, while `/usr/bin/git` runs against real temporary git repositories
# created inside the sandbox. Session ids carry this run's pid, and the last
# case asserts none of them reached the real state directory.

emulate -L zsh
setopt pipe_fail no_unset

DOT="${0:A:h:h:h:h:h}"
HOOK="$DOT/claude/.claude/hooks/pr-stage-check.py"
PY=${commands[python3]}
typeset -i PASS=0 FAIL=0 NSID=0 RC=0
typeset OUT="" SID=""

[[ -x "$HOOK" ]] || { print -u2 "pr-stage-check.test: no executable hook at $HOOK"; exit 1 }

REAL_STATE="${XDG_STATE_HOME:-$HOME/.local/state}/claude-hooks/pr-stage-check"
BARE=/usr/bin:/bin
if env -i PATH="$BARE" /bin/sh -c 'command -v claude-steps' >/dev/null 2>&1; then
  print -u2 "pr-stage-check.test: $BARE holds a claude-steps, so no stub can stand in for it"; exit 1
fi
stale=("$REAL_STATE"/prsc-test-$$-*(N))
(( $#stale == 0 )) || { print -u2 "pr-stage-check.test: $REAL_STATE already holds this pid's test markers"; exit 1 }

# The sandbox holds the home, the state directory, real temp repos and the stub;
# the suite runs from it, and it is removed only once checked to be a temp dir.
SBX=$(mktemp -d "${TMPDIR:-/tmp}/pr-stage-check.XXXXXX") || exit 1
SBX=${SBX:A}
cleanup() {
  [[ -n "$SBX" && "$SBX" == /* && ( "$SBX" == /private/var/folders/* || "$SBX" == /private/tmp/* ) ]] \
    && rm -rf -- "$SBX"
}
trap cleanup EXIT
cd "$SBX" || exit 1

H="$SBX/home"; STATE="$SBX/state"; BIN="$SBX/bin"
MARKERS="$STATE/claude-hooks/pr-stage-check"
MAIN="$H/dev/planlab/main"
WT="$H/dev/.worktrees/main/feat-big"
WT_PROMPT="$H/dev/.worktrees/main/feat-prompt"
WT_DOCS="$H/dev/.worktrees/main/feat-docs"
WT_SMALL="$H/dev/.worktrees/main/feat-small"
mkdir -p "$BIN" "$H/dev/.worktrees/dotfiles/feat-x"

typeset -a GIT_ENV=(HOME="$H" GIT_CONFIG_NOSYSTEM=1 GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t PATH="$BARE")
git_in() { local d="$1"; shift; env -i $GIT_ENV /usr/bin/git -C "$d" "$@" >/dev/null 2>&1; }
gen_lines() {
  local file="$1" n="$2" prefix="${3:-line}"
  mkdir -p "${file:h}"
  awk -v n="$n" -v p="$prefix" 'BEGIN { for (i = 1; i <= n; i++) print p " " i }' > "$file"
}
init_repo() {
  local d="$1"
  mkdir -p "$d"
  git_in "$d" init -b develop
  gen_lines "$d/src/existing.ts" 300 "old"
  git_in "$d" add -A
  git_in "$d" commit -m "base"
  git_in "$d" update-ref "refs/remotes/origin/develop" HEAD
  git_in "$d" checkout -b feature
}

# Real git repos for each diff shape, in the main checkout and in worktrees.
init_repo "$MAIN"
gen_lines "$MAIN/src/app.ts" 220 "const x ="
git_in "$MAIN" add -A && git_in "$MAIN" commit -m "feat: big main change"

init_repo "$WT"
gen_lines "$WT/src/app.ts" 220 "const x ="
git_in "$WT" add -A && git_in "$WT" commit -m "feat: big worktree change"

init_repo "$WT_PROMPT"
gen_lines "$WT_PROMPT/src/fix.ts" 20 "const x ="
gen_lines "$WT_PROMPT/.agents/skills/demo/SKILL.md" 10 "rule"
git_in "$WT_PROMPT" add -A && git_in "$WT_PROMPT" commit -m "fix: small code + skill"

init_repo "$WT_DOCS"
gen_lines "$WT_DOCS/docs/guide.md" 400 "doc line"
gen_lines "$WT_DOCS/README.md" 100 "readme line"
git_in "$WT_DOCS" add -A && git_in "$WT_DOCS" commit -m "docs: large doc update"

init_repo "$WT_SMALL"
gen_lines "$WT_SMALL/src/fix.ts" 120 "const x ="
gen_lines "$WT_SMALL/.claude/settings.json" 5 "setting"         # agents' settings and scripts are code
gen_lines "$WT_SMALL/.agents/skills/demo/scripts/run.py" 5 "x ="
git_in "$WT_SMALL" add -A && git_in "$WT_SMALL" commit -m "fix: small code change"

typeset -a HOOK_ENV=(HOME="$H" XDG_STATE_HOME="$STATE" PATH="$BIN:$BARE")

pass() { (( PASS++ )) || true; print -r -- "PASS ${1//$'\n'/⏎}" }
fail() {
  (( FAIL++ )) || true; print -r -- "FAIL ${1//$'\n'/⏎}"
  [[ -z "${2-}" ]] || print -r -- "$2" | sed 's/^/    /'
}

# stub <sh>: a `claude-steps` that logs its arguments, then runs <sh>.
stub() {
  print -r -- "#!/bin/sh
echo \"\$*\" >> '$SBX/steps.args'
$1" > "$BIN/claude-steps"
  chmod +x "$BIN/claude-steps"
}
# view <status> [label ...]: the document `claude-steps show --json` prints for
# a session whose named labels have a step.
view() {
  local st="$1"; shift
  jq -cn --arg s "$st" '
    {id: "x", status: $s, unread_lines: 0, events: [], notes: [],
     labels: (["onboard", "consult", "spec", "build", "review", "verify", "docs", "pr-review", "prompts", "closeout"]
       | map(. as $n | {name: $n}
           + (if any($ARGS.positional[]; . == $n)
              then {latest: {at: "2026-11-10T12:00:00+08:00", kind: "snippet", key: "k"}} else {} end)))}' --args "$@"
}
says() { view "$@" > "$SBX/steps.json"; stub "cat '$SBX/steps.json'" }
asked() { [[ -r "$SBX/steps.args" ]] && grep -qxF -- "show $1 --json" "$SBX/steps.args" }

payload() {
  jq -cn --arg s "$1" --arg d "$2" --arg c "$3" \
    '{session_id: $s, cwd: $d, hook_event_name: "PreToolUse", tool_name: "Bash", tool_input: {command: $c}}'
}
hook() { OUT=$(print -r -- "$1" | env -i $HOOK_ENV "$PY" "$HOOK" 2>&1); RC=$? }
newsid() { SID="prsc-test-$$-$(( ++NSID ))" }

# refused <label> <cwd> <command> <missing-csv>: exit 2, a marker whose
# `.missing` is exactly <missing-csv> (of review,verify,prompts), and
# claude-steps was asked.
refused() {
  local label="$1" cwd="$2" cmd="$3" want_csv="$4"
  local want=$(jq -cn '$ARGS.positional' --args ${(s:,:)want_csv})
  newsid; hook "$(payload "$SID" "$cwd" "$cmd")"
  if (( RC != 2 )); then fail "want refused, got rc=$RC  $label" "$OUT"
  elif [[ ! -e "$MARKERS/$SID" ]]; then fail "refused without a marker  $label"
  elif ! jq -e --argjson w "$want" '.missing == $w' "$MARKERS/$SID" >/dev/null 2>&1; then
    fail "marker's missing is not $want  $label" "$(cat "$MARKERS/$SID")"
  elif ! asked "$SID"; then fail "refused without asking claude-steps  $label"
  else pass "(refused: $want_csv) $label"; fi
}

# silent <asked|unasked> <label> <cwd> <command>
silent() {
  local want="$1" label="$2" cwd="$3" cmd="$4" got
  newsid; hook "$(payload "$SID" "$cwd" "$cmd")"
  if asked "$SID"; then got=asked; else got=unasked; fi
  if (( RC != 0 )) || [[ -n "$OUT" ]]; then fail "want silent, got rc=$RC  $label" "$OUT"
  elif [[ -e "$MARKERS/$SID" ]]; then fail "silent, but left a marker  $label"
  elif [[ "$got" != "$want" ]]; then fail "silent, but claude-steps was $got (want $want)  $label"
  else pass "(silent, $want) $label"; fi
}

# --- substantial code diff: review (with its companion verify) is asked --------
says ok
refused "main checkout, big code diff, nothing ran" "$MAIN" "gh pr create --fill" "review,verify"
refused "worktree, big code diff, nothing ran" "$WT" "gh pr create --fill" "review,verify"
says ok review
silent asked "review ran: silent" "$WT" "gh pr create --fill"

# a label that is only mentioned is no step (038b7779: naming review passed)
stub "echo '{\"status\":\"ok\",\"labels\":[{\"name\":\"review\",\"latest\":{\"at\":\"x\",\"kind\":\"mention\"}},{\"name\":\"verify\",\"latest\":{\"at\":\"x\",\"kind\":\"mention\"}}]}'"
refused "review and verify only mentioned" "$WT" "gh pr create --fill" "review,verify"

# --- model-facing files: the prompt check is asked whatever the size ----------
says ok
refused "small code + skill, nothing ran: prompts alone" "$WT_PROMPT" "gh pr create --fill" "prompts"
says ok prompts
silent asked "small code + skill, prompts ran: silent" "$WT_PROMPT" "gh pr create --fill"

# --- diffs that warrant nothing skip before claude-steps --------------------------
says ok
silent unasked "docs-only diff (500 lines)" "$WT_DOCS" "gh pr create --fill"
silent unasked "small code diff with agent settings and a script (+130 lines, below the 200 floor)" "$WT_SMALL" "gh pr create --fill"
silent unasked "a docs: title" "$WT" "gh pr create --title 'docs: update guide'"
silent unasked "outside the projects: a dotfiles worktree" "$H/dev/.worktrees/dotfiles/feat-x" "gh pr create --fill"
silent unasked "another gh pr command" "$WT" "gh pr view --json url,state"

# --- the forms agents run ---------------------------------------------------------
refused "cd from outside into a big worktree" "/tmp" "cd $WT && gh pr create --fill" "review,verify"
refused "after a push" "$WT" "git push -u origin HEAD && gh pr create --fill" "review,verify"
refused "a heredoc body" "$WT" $'gh pr create --title "Fix the parser" --body "$(cat <<\'EOF\'\n## Summary\nwhy\nEOF\n)"' "review,verify"

# --- once per session: a broken marker would refuse every retry -----------------
newsid
hook "$(payload "$SID" "$WT" "gh pr create --fill")"; r1=$RC
hook "$(payload "$SID" "$WT" "gh pr create --fill")"; r2=$RC; o2="$OUT"
hook "$(payload "$SID" "$MAIN" "gh pr create --draft --title later")"; r3=$RC; o3="$OUT"
newsid
hook "$(payload "$SID" "$WT" "gh pr create --fill")"; r4=$RC
if (( r1 == 2 && r2 == 0 && r3 == 0 && r4 == 2 )) && [[ -z "$o2$o3" ]]; then
  pass "(2 0 0 2) refused once, later calls silent, another session refused again"
else
  fail "once per session: got $r1 $r2 $r3 $r4" "$o2$o3"
fi

# --- the real state directory ----------------------------------------------------
leaked=("$REAL_STATE"/prsc-test-*$$*(N) "$REAL_STATE:h"/prsc-test-*$$*(N))
if (( $#leaked == 0 )); then pass "no session of this run left a marker in $REAL_STATE"
else fail "markers reached the real state directory" "${(F)leaked}"; fi

print -- "----"
print -- "$PASS passed, $FAIL failed"
(( FAIL == 0 ))
