#!/usr/bin/env zsh
# In a twin-listed main checkout, checkout or switch creating a branch is refused; gwt's worktree add, linked worktrees, unlisted repositories and own hooks still run.
# covers: git/.config/git/hooks/* git/.config/git/dev.gitconfig twin/.config/twin/twin.toml
#
# Drives the guard through the working tree's dev.gitconfig as an includeIf on
# ~/dev reaches it, in a throwaway HOME with its own global git config and twin
# manifest. The last section reads two live things and writes none: the
# working tree's manifest, and whether each repository on this machine with
# its own hooks path still runs the guard.

emulate -L zsh
setopt pipe_fail no_unset

DOT="${0:A:h:h:h:h:h}"
GUARD="$DOT/git/.config/git/hooks/reference-transaction"
[[ -x "$GUARD" ]] || { print -u2 "main-checkout-guard.test: no executable guard at $GUARD"; exit 1 }
typeset -i PASS=0 FAIL=0
SB=$(mktemp -d "${TMPDIR:-/tmp}/main-checkout-guard.XXXXXX") || exit 1
[[ -n "$SB" && -d "$SB" && "$SB" != "/" ]] || exit 1
SB=${SB:A}   # git reports real paths, and the guard matches the top against HOME
trap 'command rm -rf -- "$SB"' EXIT

REAL_HOME=$HOME
MANIFEST="$DOT/twin/.config/twin/twin.toml"
export HOME=$SB GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=$SB/gitconfig
unset GIT_DIR GIT_WORK_TREE
mkdir -p $SB/.config/git $SB/.config/twin $SB/dev
ln -s "$DOT/git/.config/git/hooks" $SB/.config/git/hooks
ln -s "$DOT/git/.config/git/dev.gitconfig" $SB/.config/git/dev.gitconfig
print -r -- "[user]
	name = t
	email = t@t
[init]
	defaultBranch = main
[includeIf \"gitdir:~/dev/\"]
	path = ~/.config/git/dev.gitconfig" > $GIT_CONFIG_GLOBAL
# The linked worktree ~/dev/.worktrees/e is listed too, so only the guard's
# git-dir check, not the manifest, lets a branch be made inside it.
print -r -- 'path = "~/dev/shared"
path = "~/dev/own-hooks"
path = "~/dev/forwarded"
path = "~/dev/.worktrees/e"' > $SB/.config/twin/twin.toml

repo() { mkdir -p "$1" && command git -C "$1" init -q && print x > "$1/f" && command git -C "$1" add f && command git -C "$1" commit -qm init }
repo $SB/dev/shared; repo $SB/dev/unlisted; repo $SB/dev/own-hooks; repo $SB/dev/forwarded
print -r -- '#!/bin/sh
exit 1' > $SB/dev/forwarded/.git/hooks/pre-commit
chmod +x $SB/dev/forwarded/.git/hooks/pre-commit
command git -C $SB/dev/own-hooks config core.hooksPath .githooks
mkdir -p $SB/dev/own-hooks/.githooks
print -r -- '#!/bin/sh
exec "$HOME/.config/git/hooks/reference-transaction" "$@"' > $SB/dev/own-hooks/.githooks/reference-transaction
chmod +x $SB/dev/own-hooks/.githooks/reference-transaction

ok()   { (( PASS++ )) || true; print -r -- "PASS $1" }
bad()  { (( FAIL++ )) || true; print -r -- "FAIL $1"; [[ -n "${2:-}" ]] && print -r -- "$2" | sed 's/^/    /' }
# refused <label> <dir> <branch> <git args...>: exit non-zero, no branch, HEAD still main, message names gwt
refused() {
  local label=$1 dir=$2 b=$3; shift 3
  local err; err=$(cd "$dir" && command git "$@" 2>&1 >/dev/null); local rc=$?
  if (( rc != 0 )) && ! command git -C "$dir" rev-parse -q --verify "refs/heads/$b" >/dev/null \
     && [[ $(command git -C "$dir" branch --show-current) == main && "$err" == *"gwt create -n $b"* ]]; then ok "$label"
  else bad "$label (rc=$rc)" "$err"; fi
}
allowed() {
  local label=$1 dir=$2; shift 2
  local err; err=$(cd "$dir" && command git "$@" 2>&1 >/dev/null) && ok "$label" || bad "$label" "$err"
}

refused "switch -c in a shared main checkout"           $SB/dev/shared a switch -c a
refused "checkout -b in a shared main checkout"         $SB/dev/shared b checkout -b b
refused "a repo with its own hooks path, via the wrapper" $SB/dev/own-hooks c switch -c c
allowed "git branch makes a branch without moving it"   $SB/dev/shared branch d
allowed "worktree add -b, as gwt runs it"               $SB/dev/shared worktree add -q -b e $SB/dev/.worktrees/e
allowed "switch -c inside a linked worktree"            $SB/dev/.worktrees/e switch -q -c f
allowed "a repo twin does not carry"                    $SB/dev/unlisted switch -q -c g
err=$(cd $SB/dev/forwarded && command git commit -q --allow-empty -m blocked 2>&1) \
  && bad "the repository's own pre-commit still runs" "$err" || ok "the repository's own pre-commit still runs"
err=$(mkdir -p $SB/dev/fresh && command git -C $SB/dev/fresh init -q 2>&1)
[[ -z $err ]] && ok "git init under ~/dev prints nothing" || bad "git init under ~/dev prints nothing" "$err"

# The guard reads the working tree's manifest as twin writes it.
command rm -f $SB/.config/twin/twin.toml; ln -s "$MANIFEST" $SB/.config/twin/twin.toml
repo $SB/dev/gwt
refused "a repository the working tree's manifest lists" $SB/dev/gwt n switch -c n

# Live, read-only: each manifest repository on this machine with its own hooks
# path still runs the guard there. A regenerated hooks directory drops the
# wrapper, and twin carries the deletion, so the guard would go quiet.
for top in ${(f)"$(awk -F= '/^[ \t]*path[ \t]*=/ { gsub(/[ \t"\047]/, "", $2); print $2 }' "$MANIFEST")"}; do
  dir=${top/#\~/$REAL_HOME}
  [[ -d $dir/.git ]] || continue
  own=$(HOME=$REAL_HOME command git -C "$dir" config --local --get core.hooksPath) || continue
  [[ $own == /* ]] || own="$dir/$own"
  if [[ -x $own/reference-transaction ]] && grep -q '.config/git/hooks/reference-transaction' "$own/reference-transaction"; then
    ok "live: ${top} runs the guard from its own hooks path"
  else
    bad "live: ${top} has no guard wrapper in $own (copy one from another such repository, then twin files sync)"
  fi
done

print -- "----"
print -- "main-checkout-guard.test: $PASS passed, $FAIL failed"
(( FAIL == 0 ))
