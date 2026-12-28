#!/usr/bin/env bash
# A merge that changes dependencies installs them, by the hook planlab.gitconfig defines, and nothing else does.
# covers: git/.config/git/install-after-merge git/.config/git/planlab.gitconfig zsh/.config/zsh/hosts/mini2.zsh
#
# ISOLATION. A sandbox HOME whose .gitconfig includes the real planlab.gitconfig,
# sandbox repositories, and a pnpm that only records its call. The suite cds into
# its sandbox first.

set -uo pipefail

GITDIR="${GIT_CONFIG_DIR_UNDER_TEST:-$(cd "$(dirname "$0")/../../../../../git/.config/git" && pwd)}"
PASS=0; FAIL=0; FAILED=""

SANDBOX=$(mktemp -d "${TMPDIR:-/tmp}/install-after-merge-test.XXXXXX")
cd "$SANDBOX" || exit 1
SANDBOX=$(pwd -P)
cleanup() { case "$SANDBOX" in */install-after-merge-test.*) rm -rf "$SANDBOX" ;; esac; }
trap cleanup EXIT

export HOME="$SANDBOX/home" GIT_CONFIG_NOSYSTEM=1 CALLS="$SANDBOX/calls" PATH="$SANDBOX/bin:$PATH"
unset XDG_CONFIG_HOME GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
mkdir -p "$HOME/.config" bin
ln -s "$GITDIR" "$HOME/.config/git"
printf '[user]\n\tname = test\n\temail = test@example.com\n[init]\n\tdefaultBranch = develop\n[include]\n\tpath = ~/.config/git/planlab.gitconfig\n' > "$HOME/.gitconfig"
# The real host files, and this one the machine whose file turns pnpm's check off.
ln -s "$(cd "$GITDIR/../../../zsh/.config/zsh" && pwd)" "$HOME/.config/zsh"
echo mini2 > "$HOME/.config/machine"
printf '#!/bin/sh\necho "${PWD#"%s"/} $*" >> "$CALLS"\n[ -z "${PNPM_FAILS:-}" ] || { echo "ERR_PNPM_OUTDATED"; exit 1; }\n' "$SANDBOX" > bin/pnpm
chmod +x bin/pnpm

ok() {  # ok <name> <expected> <actual>
    if [ "$2" = "$3" ]; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED\n  $1\n    expected: $2\n    actual:   $3"; fi
}
calls() { [ -f "$CALLS" ] && tr '\n' ';' < "$CALLS"; rm -f "$CALLS"; }
put() { mkdir -p "$(dirname "$1")"; echo "$2" > "$1"; git add -f "$1"; }

git init -q repo && cd repo || exit 1
# As planlab has it: its own hooks path, with a post-merge of its own.
mkdir .githooks && printf '#!/bin/sh\necho own-hook >> "$CALLS"\n' > .githooks/post-merge && chmod +x .githooks/post-merge
git config core.hooksPath .githooks
echo node_modules > .gitignore
for d in . bench tests/e2e; do put $d/pnpm-lock.yaml 1; put $d/package.json 1; done
for d in . bench; do put $d/pnpm-workspace.yaml 1; done
put packages/a/package.json 1; put code.ts 1
git add -A && git commit -qm base
mkdir node_modules
git switch -qc feature

on_develop() {  # on_develop <file> [text]: a commit there, then back
    git switch -q develop && put "$1" "${2:-$RANDOM}" && git commit -qm "$1" && git switch -q feature
}
ROOT='repo install --frozen-lockfile;'

on_develop pnpm-lock.yaml; calls > /dev/null
git merge -q develop 2>/dev/null; ok "a fast-forward that moves the lockfile" "${ROOT}own-hook;" "$(calls)"

put code.ts mine; git commit -qm mine; ok "a commit of code" "" "$(calls)"
on_develop packages/a/package.json
git merge -q --no-edit develop 2>/dev/null; ok "a merge that moves a workspace package.json, the repository's own hook still run" "${ROOT}own-hook;" "$(calls)"

on_develop other.ts
git merge -q --no-edit develop 2>/dev/null; ok "a merge of code alone" "own-hook;" "$(calls)"

put pnpm-lock.yaml by-hand; git commit -qm lock; ok "a commit that is no merge" "" "$(calls)"
on_develop pnpm-lock.yaml theirs
git merge -q --no-edit develop >/dev/null 2>&1; ok "a merge stopped on a conflict" "" "$(calls)"
put pnpm-lock.yaml both; git commit -q --no-edit 2>/dev/null; ok "the commit that ends it" "$ROOT" "$(calls)"

on_develop bench/pnpm-lock.yaml
git merge -q --no-edit develop 2>/dev/null; ok "a directory of its own lockfile, not installed" "own-hook;" "$(calls)"
mkdir bench/node_modules tests/e2e/node_modules
on_develop bench/package.json; on_develop tests/e2e/pnpm-lock.yaml
git merge -q --no-edit develop 2>/dev/null
ok "two that are, each its own way" "repo/bench install --frozen-lockfile;repo/tests/e2e install --frozen-lockfile --ignore-workspace;own-hook;" "$(calls)"

on_develop packages/a/package.json
said=$(PNPM_FAILS=1 git merge -q --no-edit develop 2>&1); status=$?
ok "a merge stands when its install fails" 0 "$status"
ok "and says what to run" 1 "$(printf '%s' "$said" | grep -c "THE INSTALL FAILED.*Run: cd $SANDBOX/repo && pnpm install --frozen-lockfile$")"
calls > /dev/null

git worktree add -q ../linked -b linked develop~3 2>/dev/null; calls > /dev/null
cd ../linked && git merge -q --no-edit develop 2>/dev/null; ok "a new worktree with nothing installed" "" "$(calls | sed 's/own-hook;//')"
mkdir node_modules; cd ../repo && on_develop pnpm-lock.yaml && cd ../linked
git merge -q --no-edit develop 2>/dev/null; ok "an installed linked worktree installs itself" "linked install --frozen-lockfile;" "$(calls | sed 's/own-hook;//')"

for machine in mac mini ''; do
    echo "$machine" > "$HOME/.config/machine"; [ -n "$machine" ] || rm "$HOME/.config/machine"
    cd ../repo && on_develop pnpm-lock.yaml && cd ../linked
    git merge -q --no-edit develop 2>/dev/null; ok "nothing on '${machine:-a machine with no name}', where pnpm still looks" "" "$(calls | sed 's/own-hook;//')"
done

echo "$PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ] || { printf "FAILED:$FAILED\n"; exit 1; }
