#!/usr/bin/env zsh
# Pins claude/.claude/hooks/pr-stage-check.py, the PreToolUse(Bash) hook that
# stops the first `gh pr create` of a session once when the branch diff
# warrants a review or prompt check that claude-steps has not recorded.
# Drives the WORKING-TREE hook with synthetic PreToolUse payloads on stdin.
# Exit 2 = the hook refused the call (Claude Code shows the model the stderr
# text), exit 0 with nothing printed = passed through.
#
#   zsh ~/.config/zsh/tests/pr-stage-check.test.zsh
#
# ISOLATION. The hook runs under `env -i` with HOME and XDG_STATE_HOME inside
# this suite's sandbox and a PATH of the sandbox's bin and /usr/bin:/bin, where
# `claude-steps` is a stub that prints a chosen document, sleeps, or is absent,
# so the real one never runs, while `/usr/bin/git` runs against real temporary
# git repositories created inside the sandbox so the hook's git invocation is
# pinned against the real binary. Session ids carry this run's pid, and the
# last case asserts none of them reached the real state directory.

emulate -L zsh
setopt pipe_fail no_unset
zmodload zsh/datetime

DOT="${0:A:h:h:h:h:h}"
HOOK="$DOT/claude/.claude/hooks/pr-stage-check.py"
typeset -i PASS=0 FAIL=0 NSID=0 RC=0
typeset OUT="" SID=""

[[ -x "$HOOK" ]] || { print -u2 "pr-stage-check.test: no executable hook at $HOOK"; exit 1 }

REAL_HOME="$HOME"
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
WT_BOTH="$H/dev/.worktrees/main/feat-both"
WT_PROMPT="$H/dev/.worktrees/main/feat-prompt"
WT_SKILLS_BIG="$H/dev/.worktrees/main/feat-skills-big"
WT_DOCS="$H/dev/.worktrees/main/feat-docs"
WT_TESTS="$H/dev/.worktrees/main/feat-tests"
WT_GEN="$H/dev/.worktrees/main/feat-gen"
WT_DEL="$H/dev/.worktrees/main/feat-del"
WT_SMALL="$H/dev/.worktrees/main/feat-small"
WT_CLEAN="$H/dev/.worktrees/main/feat-clean"
WT_BASE="$H/dev/.worktrees/main/feat-base"
WT_NOGIT="$H/dev/.worktrees/main/not-a-repo"
mkdir -p "$BIN" "$WT_NOGIT" "$H/dev/itell" "$H/dev/planlab/mainline" "$H/dev/.worktrees/dotfiles/feat-x"

typeset -a GIT_ENV=(HOME="$H" GIT_CONFIG_NOSYSTEM=1 GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t PATH="$BARE")
git_in() { local d="$1"; shift; env -i $GIT_ENV /usr/bin/git -C "$d" "$@" >/dev/null 2>&1; }
gen_lines() {
  local file="$1" n="$2" prefix="${3:-line}"
  mkdir -p "${file:h}"
  awk -v n="$n" -v p="$prefix" 'BEGIN { for (i = 1; i <= n; i++) print p " " i }' > "$file"
}
init_repo() {
  local d="$1" base="${2:-develop}"
  mkdir -p "$d"
  git_in "$d" init -b "$base"
  gen_lines "$d/src/existing.ts" 300 "old"
  git_in "$d" add -A
  git_in "$d" commit -m "base"
  git_in "$d" update-ref "refs/remotes/origin/$base" HEAD
  git_in "$d" checkout -b feature
}

# Build real git repos for each diff shape under $H/dev/planlab/main and worktrees.
init_repo "$MAIN"
gen_lines "$MAIN/src/app.ts" 220 "const x ="
git_in "$MAIN" add -A && git_in "$MAIN" commit -m "feat: big main change"

init_repo "$WT"
gen_lines "$WT/src/app.ts" 220 "const x ="
git_in "$WT" add -A && git_in "$WT" commit -m "feat: big worktree change"
ln -s "$WT" "$SBX/link"

init_repo "$WT_BOTH"
gen_lines "$WT_BOTH/src/app.ts" 220 "const x ="
gen_lines "$WT_BOTH/.agents/skills/demo/SKILL.md" 15 "rule"
git_in "$WT_BOTH" add -A && git_in "$WT_BOTH" commit -m "feat: big code + skill"

init_repo "$WT_PROMPT"
gen_lines "$WT_PROMPT/src/fix.ts" 20 "const x ="
gen_lines "$WT_PROMPT/.agents/skills/demo/SKILL.md" 10 "rule"
git_in "$WT_PROMPT" add -A && git_in "$WT_PROMPT" commit -m "fix: small code + skill"

init_repo "$WT_SKILLS_BIG"
gen_lines "$WT_SKILLS_BIG/.agents/skills/demo/SKILL.md" 220 "skill line"
git_in "$WT_SKILLS_BIG" add -A && git_in "$WT_SKILLS_BIG" commit -m "refactor(skills): big skill rewrite"

init_repo "$WT_DOCS"
gen_lines "$WT_DOCS/docs/guide.md" 400 "doc line"
gen_lines "$WT_DOCS/README.md" 100 "readme line"
git_in "$WT_DOCS" add -A && git_in "$WT_DOCS" commit -m "docs: large doc update"

init_repo "$WT_TESTS"
gen_lines "$WT_TESTS/src/app.test.ts" 250 "test line"
gen_lines "$WT_TESTS/src/app.spec.ts" 150 "spec line"
gen_lines "$WT_TESTS/__tests__/helper.ts" 100 "helper"
gen_lines "$WT_TESTS/fixtures/sample.json" 100 "fixture"
git_in "$WT_TESTS" add -A && git_in "$WT_TESTS" commit -m "test: only tests"

init_repo "$WT_GEN"
gen_lines "$WT_GEN/pnpm-lock.yaml" 300 "lock"
gen_lines "$WT_GEN/src/api.gen.ts" 250 "gen"
gen_lines "$WT_GEN/prisma/migrations/001/migration.sql" 250 "sql"
git_in "$WT_GEN" add -A && git_in "$WT_GEN" commit -m "chore: generated only"

init_repo "$WT_DEL"
rm -f "$WT_DEL/src/existing.ts"
git_in "$WT_DEL" add -A && git_in "$WT_DEL" commit -m "refactor: pure deletion"

init_repo "$WT_SMALL"
gen_lines "$WT_SMALL/src/fix.ts" 120 "const x ="
git_in "$WT_SMALL" add -A && git_in "$WT_SMALL" commit -m "fix: small code change"

init_repo "$WT_CLEAN"

init_repo "$WT_BASE" "release-1"
gen_lines "$WT_BASE/src/release.ts" 220 "const r ="
git_in "$WT_BASE" add -A && git_in "$WT_BASE" commit -m "feat: release branch change"

typeset -a HOOK_ENV=(HOME="$H" XDG_STATE_HOME="$STATE" PATH="$BIN:$BARE")

# Every case runs under the PATH python3 and under macOS's /usr/bin/python3
# (3.9), the floor the hook must stay compatible with.
typeset -aU PYS=(${commands[python3]} /usr/bin/python3(N))

PROMPTS='revise-prompt' GUIDE='docs/loopy/prompting-guide.md'
VERIFY='pl-verify' ROUND='astra full review'
BOTH_HINT='in the background while verifying'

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
hook() { OUT=$(print -r -- "$2" | env -i $HOOK_ENV "$1" "$HOOK" 2>&1); RC=$? }
newsid() { SID="prsc-test-$$-$(( ++NSID ))" }

# refused <label> <cwd> <command> <missing-csv>: exit 2, message names exactly
# the missing asks in <missing-csv> (subset of review,verify,prompts), marker
# records missing + diff facts, and claude-steps was asked.
refused() {
  local label="$1" cwd="$2" cmd="$3" want_csv="$4" py
  local -a missing=(${(s:,:)want_csv})
  local want=$(jq -cn '$ARGS.positional' --args $missing)
  for py in $PYS; do
    newsid; hook "$py" "$(payload "$SID" "$cwd" "$cmd")"
    if (( RC != 2 )); then fail "want refused, got rc=$RC [$py]  $label" "$OUT"
    elif (( ${missing[(Ie)review]} )) && [[ "$OUT" != *"\`$ROUND\`"* ]]; then fail "review missing but round not named [$py]  $label" "$OUT"
    elif (( ! ${missing[(Ie)review]} )) && [[ "$OUT" == *"\`$ROUND\`"* ]]; then fail "review not missing yet round named [$py]  $label" "$OUT"
    elif (( ${missing[(Ie)verify]} )) && [[ "$OUT" != *"$VERIFY"* ]]; then fail "verify missing but skill not named [$py]  $label" "$OUT"
    elif (( ! ${missing[(Ie)verify]} )) && [[ "$OUT" == *"$VERIFY"* ]]; then fail "verify not missing yet skill named [$py]  $label" "$OUT"
    elif (( ${missing[(Ie)review]} && ${missing[(Ie)verify]} )) && [[ "$OUT" != *"$BOTH_HINT"* ]]; then fail "review+verify missing but parallel hint absent [$py]  $label" "$OUT"
    elif (( ! (${missing[(Ie)review]} && ${missing[(Ie)verify]}) )) && [[ "$OUT" == *"$BOTH_HINT"* ]]; then fail "parallel hint printed without both review and verify [$py]  $label" "$OUT"
    elif (( ${missing[(Ie)prompts]} )) && [[ "$OUT" != *"$PROMPTS"* || "$OUT" != *"$GUIDE"* ]]; then fail "prompts missing but skill/guide not named [$py]  $label" "$OUT"
    elif (( ! ${missing[(Ie)prompts]} )) && [[ "$OUT" == *"$PROMPTS"* ]]; then fail "prompts not missing yet skill named [$py]  $label" "$OUT"
    elif [[ ! -e "$MARKERS/$SID" ]]; then fail "refused without a marker [$py]  $label"
    elif ! jq -e --argjson w "$want" '.missing == $w and (.added_code | type == "number") and (.files | type == "number") and (.prompt_files | type == "number") and (.repo | type == "string")' "$MARKERS/$SID" >/dev/null 2>&1; then
      fail "marker schema mismatch (want $want) [$py]  $label" "$(cat "$MARKERS/$SID")"
    elif ! asked "$SID"; then fail "refused without asking claude-steps [$py]  $label"
    else pass "(refused: $want_csv) $label"; fi
  done
}

# silent <asked|unasked> <label> <cwd> <command>
silent() {
  local want="$1" label="$2" cwd="$3" cmd="$4" py got
  for py in $PYS; do
    newsid; hook "$py" "$(payload "$SID" "$cwd" "$cmd")"
    if asked "$SID"; then got=asked; else got=unasked; fi
    if (( RC != 0 )) || [[ -n "$OUT" ]]; then fail "want silent, got rc=$RC [$py]  $label" "$OUT"
    elif [[ -e "$MARKERS/$SID" ]]; then fail "silent, but left a marker [$py]  $label"
    elif [[ "$got" != "$want" ]]; then fail "silent, but claude-steps was $got (want $want) [$py]  $label"
    else pass "(silent, $want) $label"; fi
  done
}

quiet() {
  local label="$1" json="$2" py before after
  for py in $PYS; do
    before="$(cat "$SBX/steps.args" 2>/dev/null | wc -l) $(ls -A "$STATE/claude-hooks" "$MARKERS" 2>/dev/null | wc -l)"
    hook "$py" "$json"
    after="$(cat "$SBX/steps.args" 2>/dev/null | wc -l) $(ls -A "$STATE/claude-hooks" "$MARKERS" 2>/dev/null | wc -l)"
    if (( RC != 0 )) || [[ -n "$OUT" ]]; then fail "want silent, got rc=$RC [$py]  $label" "$OUT"
    elif [[ "$before" != "$after" ]]; then fail "silent, but asked or left a marker [$py]  $label"
    else pass "(silent, unasked) $label"; fi
  done
}

# --- substantial code diff (no model-facing files): review + companion verify ----
says ok
refused "main checkout, big code diff, nothing ran" "$MAIN" "gh pr create --fill" "review,verify"
refused "worktree, big code diff, nothing ran" "$WT" "gh pr create --fill" "review,verify"
refused "below worktree root" "$WT/src" "gh pr create --fill" "review,verify"
refused "cwd through symlink" "$SBX/link" "gh pr create --fill" "review,verify"

says ok verify
refused "verify ran, review missing: review alone" "$WT" "gh pr create --fill" "review"

# verify alone NEVER refuses once review has run
says ok review
silent asked "review ran, verify missing, no prompt files: silent" "$WT" "gh pr create --fill"
says ok review docs
silent asked "review + docs ran, verify missing: silent" "$WT" "gh pr create --fill"

# --- two-ask behaviour: big code + model-facing files ----------------------------
says ok
refused "big code + skill, nothing ran: review, verify, prompts" "$WT_BOTH" "gh pr create --fill" "review,verify,prompts"
says ok prompts
refused "big code + skill, prompts ran: review, verify" "$WT_BOTH" "gh pr create --fill" "review,verify"
says ok review
refused "big code + skill, review ran, prompts missing: prompts alone" "$WT_BOTH" "gh pr create --fill" "prompts"
says ok review prompts
silent asked "big code + skill, review + prompts ran (no verify): silent" "$WT_BOTH" "gh pr create --fill"

# --- small diff touching model-facing files: prompt check alone ------------------
says ok
refused "small code + skill, nothing ran: prompts alone" "$WT_PROMPT" "gh pr create --fill" "prompts"
says ok prompts
silent asked "small code + skill, prompts ran: silent" "$WT_PROMPT" "gh pr create --fill"

# --- large model-facing rewrite counts toward review floor (not docs) ------------
says ok prompts
refused "220 added lines in SKILL.md, prompts ran: review + verify" "$WT_SKILLS_BIG" "gh pr create --fill" "review,verify"
says ok review prompts
silent asked "220 added lines in SKILL.md, review + prompts ran: silent" "$WT_SKILLS_BIG" "gh pr create --fill"

# --- diff gate: zero-weight and sub-floor diffs skip before claude-steps ---------
says ok
silent unasked "docs-only diff (500 lines)" "$WT_DOCS" "gh pr create --fill"
silent unasked "test-only diff (600 lines)" "$WT_TESTS" "gh pr create --fill"
silent unasked "generated/lock/migration-only diff" "$WT_GEN" "gh pr create --fill"
silent unasked "pure deletion diff (-300 lines)" "$WT_DEL" "gh pr create --fill"
silent unasked "small code diff (+120 lines, below 200 floor)" "$WT_SMALL" "gh pr create --fill"
silent unasked "clean branch (0 ahead of origin/develop)" "$WT_CLEAN" "gh pr create --fill"
silent unasked "non-git directory fails open without calling claude-steps" "$WT_NOGIT" "gh pr create --fill"

# --- docs title skip: skips before git and claude-steps even on big code repo ----
says ok
silent unasked "title starts with docs:" "$WT" "gh pr create --title 'docs: update guide'"
silent unasked "title starts with docs(scope):" "$WT" "gh pr create --title 'docs(loopy): scaling stream'"
silent unasked "title starts with Docs!:" "$WT" "gh pr create --title 'Docs!: overhaul'"
silent unasked "short -t docs:" "$WT" "gh pr create -t 'docs(search): rollout'"
silent unasked "inline --title=docs:" "$WT" "gh pr create --title='docs: inline'"
silent unasked "clustered short -dt docs:" "$WT" "gh pr create -dt 'docs: clustered'"
refused "docstore: is not a docs title" "$WT" "gh pr create --title 'docstore: fix index'" "review,verify"
refused "dynamic title \$T falls through to diff" "$WT" 'gh pr create --title "$T"' "review,verify"
refused "--title inside --body value does not fool parser" "$WT" "gh pr create --body '--title docs: fake' --title 'feat: real'" "review,verify"

# --- custom --base and dynamic --base --------------------------------------------
says ok
refused "custom --base release-1" "$WT_BASE" "gh pr create --base release-1 --title 'feat: rel'" "review,verify"
refused "custom -B release-1" "$WT_BASE" "gh pr create -B release-1 --title 'feat: rel'" "review,verify"
refused "custom --base=release-1" "$WT_BASE" "gh pr create --base=release-1 --title 'feat: rel'" "review,verify"
silent unasked "missing default base develop in release-1 repo fails open" "$WT_BASE" "gh pr create --title 'feat: rel'"
silent unasked "dynamic --base \$BASE fails open" "$WT_BASE" 'gh pr create --base "$BASE" --title "feat: rel"'

# --- cd resolution & subshell scoping --------------------------------------------
says ok
refused "cd from clean repo into big worktree" "$WT_CLEAN" "cd $WT && gh pr create --fill" "review,verify"
refused "cd from /tmp outside project into big worktree" "/tmp" "cd $WT && gh pr create --fill" "review,verify"
silent unasked "cd from big worktree to /tmp outside project" "$WT" "cd /tmp && gh pr create --fill"
silent unasked "cd with variable does not fall back to payload cwd" "$WT" 'cd "$OTHER" && gh pr create --fill'
silent unasked "cd - does not fall back to payload cwd" "$WT" "cd - && gh pr create --fill"
refused "subshell cd does not leak to outer gh pr create" "$WT" "(cd $WT_CLEAN && echo ok) && gh pr create --fill" "review,verify"
refused "cd inside subshell applies to gh pr create inside it" "$WT_CLEAN" "(cd $WT && gh pr create --fill)" "review,verify"

# --- mention kind counts as no step ----------------------------------------------
stub "echo '{\"status\":\"ok\",\"labels\":[{\"name\":\"review\",\"latest\":{\"at\":\"x\",\"kind\":\"mention\"}},{\"name\":\"verify\",\"latest\":{\"at\":\"x\",\"kind\":\"mention\"}},{\"name\":\"prompts\",\"latest\":{\"at\":\"x\",\"kind\":\"mention\"}}]}'"
refused "all labels only mentioned on big code + skill" "$WT_BOTH" "gh pr create --fill" "review,verify,prompts"

# --- once per session ------------------------------------------------------------
says ok
for py in $PYS; do
  newsid
  hook "$py" "$(payload "$SID" "$WT" "gh pr create --fill")"; r1=$RC
  hook "$py" "$(payload "$SID" "$WT" "gh pr create --fill")"; r2=$RC; o2="$OUT"
  hook "$py" "$(payload "$SID" "$MAIN" "gh pr create --draft --title later")"; r3=$RC; o3="$OUT"
  newsid
  hook "$py" "$(payload "$SID" "$WT" "gh pr create --fill")"; r4=$RC
  if (( r1 == 2 && r2 == 0 && r3 == 0 && r4 == 2 )) && [[ -z "$o2$o3" ]]; then
    pass "(2 0 0 2) refused once, later calls silent, another session refused again"
  else
    fail "once per session: got $r1 $r2 $r3 $r4 [$py]" "$o2$o3"
  fi
done

# --- gh pr create wherever the shell runs it -------------------------------------
says ok
runs() { refused "$1" "$WT" "$1" "review,verify" }
runs "gh pr create"
runs "gh pr create --title 'Fix the parser' --body 'what and why' --draft"
runs "cd $WT && gh pr create --fill"
runs "git push -u origin HEAD && gh pr create --fill"
runs "git push -u origin HEAD; gh pr create --fill"
runs "GH_PAGER= gh pr create --fill"
runs "env GH_TOKEN=x gh pr create --fill"
runs "timeout 60 gh pr create --fill"
runs "command gh pr create --fill"
runs "/opt/homebrew/bin/gh pr create --fill"
runs 'url=$(gh pr create --fill)'
runs 'echo "opened $(gh pr create --fill)"'
runs "if git push; then gh pr create --fill; fi"
runs "gh pr -R acme/planlab create --fill"
runs "gh pr create -R acme/planlab --fill"
runs "gh pr new --fill"
runs $'gh pr create --title "Fix the parser" --body "$(cat <<\'EOF\'\n## Summary\nwhy\nEOF\n)"'
runs $'cat <<EOF\n$(gh pr create --fill)\nEOF'

# --- other gh commands, and text that only mentions it ---------------------------
inert() { silent unasked "$1" "$WT" "$1" }
inert "gh pr view"
inert "gh pr view --json url,state"
inert "gh pr edit 12 --title 'create the index'"
inert "gh pr list --search create"
inert "gh pr checks --watch"
inert "gh pr comment 12 --body 'gh pr create'"
inert "gh issue create --title 'gh pr create fails'"
inert "gh repo create acme/pr"
inert "gh pr create --help"
inert "gh pr create -h"
inert "gh pr create --dry-run --fill"
inert "git pr create"
inert "echo 'gh pr create'"
inert 'echo "then gh pr create --fill"'
inert 'echo "\$(gh pr create --fill)"'
inert "git commit -m 'next: gh pr create'"
inert "git status  # then gh pr create --fill"
inert $'cat <<\'EOF\'\ngh pr create --fill\nEOF'
inert $'cat <<\'EOF\'\n$(gh pr create --fill)\nEOF'
inert $'git commit -F - <<"EOF"\nopen it with gh pr create\nEOF'
inert $'cat <<EOF\nnext: gh pr create --fill\nEOF'

# --- outside the table's projects ------------------------------------------------
outside() { silent unasked "outside: ${1/#$SBX/…}" "$1" "gh pr create --fill" }
outside "$H/dev/itell"
outside "$H/dev/.worktrees/dotfiles/feat-x"
outside "$H/dev/planlab/mainline"
outside "$H/dev/planlab"
outside "$H/dev/.worktrees"
outside "$H"
outside "/tmp"
silent unasked "outside: the real home's checkout under another HOME" "$REAL_HOME/dev/planlab/main" "gh pr create --fill"

# --- whatever claude-steps cannot establish passes -------------------------------
for st in partial unreadable missing; do
  says "$st"
  silent asked "status $st" "$MAIN" "gh pr create --fill"
done
stub "echo 'claude-steps: this is not JSON'"
silent asked "an answer that is not JSON" "$MAIN" "gh pr create --fill"
stub "echo '{\"status\":\"ok\"}'"
silent asked "JSON without labels" "$MAIN" "gh pr create --fill"
stub "echo '[]'"
silent asked "JSON that is not an object" "$MAIN" "gh pr create --fill"
stub "echo '{\"status\":\"ok\",\"labels\":[{\"name\":\"build\"},{\"name\":\"prompts\"}]}'"
silent asked "labels without review on code-only diff" "$MAIN" "gh pr create --fill"
stub "echo '{\"status\":\"ok\",\"labels\":[{\"name\":\"review\"},\"prompts\"]}'"
silent asked "a malformed label entry: no refusal, none remembered" "$MAIN" "gh pr create --fill"
stub "echo 'claude-steps: error: no session matches' >&2; exit 1"
silent asked "claude-steps fails" "$MAIN" "gh pr create --fill"
says ok
stub "cat '$SBX/steps.json'; exit 1"
silent asked "claude-steps fails after printing a view that would refuse" "$MAIN" "gh pr create --fill"

stub "exec sleep 30"
for py in $PYS; do
  newsid; t0=$EPOCHREALTIME
  hook "$py" "$(payload "$SID" "$MAIN" "gh pr create --fill")"
  dt=$(( EPOCHREALTIME - t0 ))
  if (( RC == 0 && dt >= 4 && dt < 20 )) && [[ -z "$OUT" && ! -e "$MARKERS/$SID" ]] && asked "$SID"; then
    pass "(silent, asked) a claude-steps slower than the limit, given up on after $(printf '%.1f' $dt)s"
  else
    fail "slow claude-steps: rc=$RC after $(printf '%.1f' $dt)s [$py]" "$OUT"
  fi
done

rm -f "$BIN/claude-steps"
silent unasked "no claude-steps on PATH" "$MAIN" "gh pr create --fill"

says ok
quiet "no session id" "$(jq -cn --arg d "$MAIN" '{cwd: $d, tool_name: "Bash", tool_input: {command: "gh pr create --fill"}}')"
quiet "an empty session id" "$(payload "" "$MAIN" "gh pr create --fill")"
quiet "a session id that is a path" "$(payload "../prsc-test-$$-escape" "$MAIN" "gh pr create --fill")"
quiet "a session id that is an option" "$(payload "--help" "$MAIN" "gh pr create --fill")"
quiet "no cwd" "$(jq -cn --arg s "prsc-test-$$-nocwd" '{session_id: $s, tool_name: "Bash", tool_input: {command: "gh pr create --fill"}}')"
quiet "a relative cwd" "$(payload "prsc-test-$$-rel" "home/dev/planlab/main" "gh pr create --fill")"
quiet "no command" "$(jq -cn --arg s "prsc-test-$$-nocmd" --arg d "$MAIN" '{session_id: $s, cwd: $d, tool_name: "Write", tool_input: {file_path: "/tmp/x"}}')"
quiet "unreadable input" "not json"

# --- where it remembers ----------------------------------------------------------
print -r -- "a file where the state directory would go" > "$SBX/afile"
HOOK_ENV=(HOME="$H" XDG_STATE_HOME="$SBX/afile" PATH="$BIN:$BARE")
silent asked "a state directory that cannot be made" "$MAIN" "gh pr create --fill"
MARKERS="$H/.local/state/claude-hooks/pr-stage-check"
HOOK_ENV=(HOME="$H" PATH="$BIN:$BARE")
refused "XDG_STATE_HOME unset: the marker is under ~/.local/state" "$MAIN" "gh pr create --fill" "review,verify"
HOOK_ENV=(HOME="$H" XDG_STATE_HOME= PATH="$BIN:$BARE")
refused "XDG_STATE_HOME empty: the same" "$MAIN" "gh pr create --fill" "review,verify"

# --- the labels it reads ---------------------------------------------------------
labels_out=$(python3 - "$HOOK" "$DOT/claude-steps/.config/claude-steps/config.toml" <<'PY' 2>&1
import importlib.util, sys, tomllib
spec = importlib.util.spec_from_file_location("hook", sys.argv[1]); hook = importlib.util.module_from_spec(spec); spec.loader.exec_module(hook)
labels = {l["name"]: l for l in tomllib.load(open(sys.argv[2], "rb"))["label"]}
for p in hook.PROJECTS:
    if p["verify"] not in labels["verify"].get("skills", []): print(f'{p["name"]}: {p["verify"]} is not a verify skill')
    if p["prompt_check"] not in labels["prompts"].get("skills", []): print(f'{p["name"]}: {p["prompt_check"]} is not a prompts skill')
PY
)
if [[ $? == 0 && -z "$labels_out" ]]; then pass "the board's labels hold every name the hook prints"
else fail "the board's labels and the hook's names disagree" "$labels_out"; fi

# --- the real state directory ----------------------------------------------------
leaked=("$REAL_STATE"/prsc-test-*$$*(N) "$REAL_STATE:h"/prsc-test-*$$*(N))
if (( $#leaked == 0 )); then pass "no session of this run left a marker in $REAL_STATE"
else fail "markers reached the real state directory" "${(F)leaked}"; fi

print -- "----"
print -- "$PASS passed, $FAIL failed"
(( FAIL == 0 ))
