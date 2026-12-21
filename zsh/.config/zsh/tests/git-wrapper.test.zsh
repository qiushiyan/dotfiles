#!/usr/bin/env zsh
# Under the real git config, planlab clone and worktree pushes get `repo.pushArgs` and skip the pre-push hook; pushes elsewhere run their hook. In Claude's shell a discard saves uncommitted work first.
# covers: zsh/.config/zsh/git.zsh git/.gitconfig git/.config/git/planlab.gitconfig
#
# Every repository is local (a bare origin in the sandbox), so no case needs
# the network.

emulate -L zsh
setopt pipe_fail no_unset

DOT="${0:A:h:h:h:h:h}"
MODULE="$DOT/zsh/.config/zsh/git.zsh"
# The push cases run under the working tree's own global git config, whose
# includeIf decides which repositories get repo.pushArgs.
GLOBAL="$DOT/git/.gitconfig"
typeset -i PASS=0 FAIL=0
SB="" H=""

[[ -f "$MODULE" ]] || { print -u2 "git-wrapper.test: no git.zsh at $MODULE"; exit 1 }

# Setup git in this process and every probe: no user or system config (a
# global core.hooksPath or LFS filter would change what the push cases see),
# a fixed identity, and nothing inherited that points git at the caller's
# repositories.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=Test GIT_AUTHOR_EMAIL=test@example.invalid
export GIT_COMMITTER_NAME=Test GIT_COMMITTER_EMAIL=test@example.invalid
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR PLANLAB_DIR

t() {
  local name="$1"; shift
  local log; log=$(mktemp "${TMPDIR:-/tmp}/gw-test-log.XXXXXX")
  if "$@" >"$log" 2>&1; then
    (( PASS++ )) || true
    print -r -- "PASS $name"
  else
    (( FAIL++ )) || true
    print -r -- "FAIL $name"
    sed 's/^/    /' "$log"
  fi
  rm -f "$log"
}

eq() {  # eq <expected> <actual> <what>
  [[ "$1" == "$2" ]] && return 0
  print -r -- "$3: expected ${(qqq)1}, got ${(qqq)2}"
  return 1
}

# A throwaway $HOME with a bare origin, a planlab clone at the path
# git/.gitconfig's includeIf names (~/dev/planlab/main, ~ being this $HOME),
# the include file it points at, and an unrelated clone. Each clone's pre-push
# hook leaves a mark, so a push shows whether git ran it. A HOME that did not
# take finds no planlab clone and fails the planlab case.
sandbox() {
  SB=$(mktemp -d "${${TMPDIR:-/tmp}%/}/gw-test.XXXXXX"); SB=${SB:A}
  H="$SB/home"
  mkdir -p "$H/.config/git" "$H/dev/planlab"
  cp "$DOT/git/.config/git/planlab.gitconfig" "$H/.config/git/"
  command git init -q --bare -b main "$SB/origin.git"
  command git clone -q "$SB/origin.git" "$SB/seed" 2>/dev/null
  command git -C "$SB/seed" commit -q --allow-empty -m initial
  command git -C "$SB/seed" push -q origin main
  command git clone -q "$SB/origin.git" "$H/dev/planlab/main"
  command git clone -q "$SB/origin.git" "$SB/other"
  local repo
  for repo in "$H/dev/planlab/main" "$SB/other"; do
    print -r -- "#!/bin/sh
: > '$SB/hook-ran-${repo:t}'" >"$repo/.git/hooks/pre-push"
    chmod +x "$repo/.git/hooks/pre-push"
  done
}

# One zsh with nothing loaded but the module, run in <dir> against the
# sandbox $HOME and the working tree's global config. The working tree's
# git.zsh, never the stowed copy.
probe() {  # probe <dir> <command>
  ( cd "$1" && HOME="$H" GIT_CONFIG_GLOBAL="$GLOBAL" \
      command zsh -f -c 'source "$1"; eval "$2"' _ "$MODULE" "$2" )
}

# A push from the planlab clone and from one of its worktrees lands without
# running the pre-push hook: the real includeIf gives both
# repo.pushArgs = --no-verify, and git() applies it.
test_planlab_push_skips_hook() {
  sandbox
  local clone="$H/dev/planlab/main" err
  command git -C "$clone" commit -q --allow-empty -m from-clone
  err=$(probe "$clone" 'git push -q origin HEAD:refs/heads/from-clone' 2>&1 >/dev/null) || {
    print -r -- "push from the clone failed: ${(qqq)err}"; return 1
  }
  command git -C "$clone" worktree add -q -b wt "$SB/wt"
  command git -C "$SB/wt" commit -q --allow-empty -m from-worktree
  probe "$SB/wt" 'git push -q origin HEAD:refs/heads/from-worktree' >/dev/null 2>&1 || {
    print -r -- "push from the worktree failed"; return 1
  }
  [[ ! -e "$SB/hook-ran-main" ]] || { print -r -- "the planlab pre-push hook ran"; return 1 }
  eq "2" "$(command git -C "$SB/origin.git" for-each-ref refs/heads/from-clone refs/heads/from-worktree | wc -l | tr -d ' ')" \
    "branches the two pushes created on origin"
}

# Anywhere else a push is plain: the same global config gives an unrelated
# repository no push flags, so its hook runs.
test_other_push_runs_hook() {
  sandbox
  local err
  command git -C "$SB/other" commit -q --allow-empty -m other
  err=$(probe "$SB/other" 'git push -q origin HEAD:refs/heads/other' 2>&1 >/dev/null) || {
    print -r -- "push failed: ${(qqq)err}"; return 1
  }
  [[ -e "$SB/hook-ran-other" ]] || { print -r -- "the other repo's pre-push hook did not run"; return 1 }
}

# Every spelling the hook lets through leaves the uncommitted line in a recovery
# ref gwt can expire (<epoch>.<pid>/<n>-<name>), run from outside the repository
# too, and from a merge conflict, where `git stash create` would fail.
test_claude_discards_are_saved() {
  sandbox
  local repo="$SB/other" cmd ref out
  print base >"$repo/f"; command git -C "$repo" add f; command git -C "$repo" commit -qm f
  command git -C "$repo" branch side
  for cmd in 'git reset --hard' 'git checkout .' 'git checkout HEAD -- .' 'git restore :/' \
             'git checkout -qf side' 'git switch --discard-changes main' 'cd /; git -C '"$repo"' checkout -- ./'; do
    print -r -- "work: $cmd" >"$repo/f"
    out=$(CLAUDECODE=1 probe "$repo" "$cmd" 2>&1) || { print -r -- "$cmd failed: $out"; return 1 }
    eq "base" "$(<$repo/f)" "f after $cmd" || return 1
    ref=${${out#*--source=}%% *}
    [[ "$ref" == refs/wt-trash/<->.<->/<->-discarded ]] || { print -r -- "$cmd named no ref: $out"; return 1 }
    eq "work: $cmd" "$(command git -C "$repo" show "$ref:f")" "what $cmd saved" || return 1
  done
  command git -C "$repo" switch -q side; print theirs >"$repo/f"; command git -C "$repo" commit -qam theirs
  command git -C "$repo" switch -q main; print ours >"$repo/f"; command git -C "$repo" commit -qam ours
  command git -C "$repo" merge side >/dev/null 2>&1
  CLAUDECODE=1 probe "$repo" 'git reset -q --hard' 2>/dev/null || { print -r -- "reset in a conflict failed"; return 1 }
  eq "ours" "$(<$repo/f)" "f after a reset in a conflict"
}

# Nothing to lose, nothing discarded, or not Claude: no ref and no output.
test_other_checkouts_save_nothing() {
  sandbox
  local repo="$SB/other" cmd out
  print base >"$repo/f"; command git -C "$repo" add f; command git -C "$repo" commit -qm f
  out=$(CLAUDECODE=1 probe "$repo" 'git reset -q --hard' 2>&1)
  eq "" "$out" "a reset of a clean tree" || return 1
  print work >"$repo/f"
  for cmd in 'git restore --staged .' 'git checkout -q -b feat' 'git reset -q --soft HEAD'; do
    out=$(CLAUDECODE=1 probe "$repo" "$cmd" 2>&1); eq "" "$out" "$cmd" || return 1
  done
  (unset CLAUDECODE; probe "$repo" 'git reset -q --hard' 2>/dev/null)
  eq "" "$(command git -C "$repo" for-each-ref refs/wt-trash)" "recovery refs"
}

# A save that cannot be made stops the discard.
test_failed_save_stops_the_discard() {
  sandbox
  local repo="$SB/other"
  print base >"$repo/f"; command git -C "$repo" add f; command git -C "$repo" commit -qm f
  print work >"$repo/f"
  CLAUDECODE=1 TMPDIR=/nonexistent probe "$repo" 'git reset -q --hard' 2>/dev/null && {
    print -r -- "the reset ran"; return 1
  }
  eq "work" "$(<$repo/f)" "f after the refused reset"
}

t "planlab pushes (clone and worktree) skip the hook"      test_planlab_push_skips_hook
t "other pushes run the hook"                              test_other_push_runs_hook
t "Claude's discards save uncommitted work"                test_claude_discards_are_saved
t "other checkouts save nothing"                           test_other_checkouts_save_nothing
t "a failed save stops the discard"                        test_failed_save_stops_the_discard

rm -rf "${TMPDIR:-/tmp}"/gw-test.*(N)
print -r -- "----"
print -r -- "$PASS passed, $FAIL failed"
(( FAIL == 0 ))
