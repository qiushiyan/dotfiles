#!/usr/bin/env bash
# A held untracked cache is never rewritten; a stale one is rewritten in every linked worktree of each maintenance.repo clone.
# covers: scripts/.local/bin/git-warm
#
# Usage: bash test-git-warm.sh [W1 W2 ...]
#
# ISOLATION. git-warm finds its clones through `git config --global`, so a
# sandbox HOME holds a .gitconfig naming sandbox clones only. The script
# writes only to stdout and to those clones' indexes. Run from anywhere: the suite cds into its sandbox first.

set -uo pipefail

# GIT_WARM_BIN grades another build (a negative control: the previous script).
WARM="${GIT_WARM_BIN:-$(cd "$(dirname "$0")/../../../bin" && pwd)/git-warm}"
PASS=0; FAIL=0; FAILED=""

SANDBOX=$(mktemp -d "${TMPDIR:-/tmp}/git-warm-test.XXXXXX")
cd "$SANDBOX" || exit 1
cleanup() {
    [ -n "${KEEP:-}" ] && { echo "kept $SANDBOX"; return; }
    case "$SANDBOX" in */git-warm-test.*) rm -rf "$SANDBOX" ;; esac
}
trap cleanup EXIT

export HOME="$SANDBOX/home" GIT_CONFIG_NOSYSTEM=1
unset XDG_CONFIG_HOME GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
mkdir -p "$HOME"
cat > "$HOME/.gitconfig" <<'EOF'
[user]
	name = test
	email = test@example.com
[init]
	defaultBranch = main
[core]
	untrackedCache = true
	fsmonitor = false
EOF

ok() {  # ok <name> <expected> <actual>
    if [ "$2" = "$3" ]; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$1" "$2" "$3"; fi
}
want() { [ $# -eq 0 ] || [[ " $* " == *" $CASE "* ]]; }

# 1,500 tracked files in 150 directories: past the 100 directories that make a
# read stale, and past the 1,000 lstats a read without fsmonitor always costs.
git init -q base
for d in $(seq 1 150); do
    mkdir "base/d$d"
    for f in 0 1 2 3 4 5 6 7 8 9; do : > "base/d$d/f$f"; done
done
git -C base add . && git -C base commit -qm base

# The cache trusts a directory only once its mtime is safely older than the
# index, so a fresh checkout's mtimes are set a minute back instead of waiting.
PAST=$(date -v-1M +%Y%m%d%H%M.%S)
settle() {  # settle <worktree>: backdate its files, then let status write the cache
    find "$1" -path "$1/.git" -prune -o -exec touch -h -t "$PAST" {} +
    git -C "$1" status --porcelain >/dev/null
    git -C "$1" status --porcelain >/dev/null
}
fresh() {  # fresh <name>: a clone only git-warm's config names, its cache settled
    DIR="$SANDBOX/$1"
    cp -R base "$DIR"
    git config --global --replace-all maintenance.repo "$DIR"
    settle "$DIR"
}
read_trace() { GIT_OPTIONAL_LOCKS=0 GIT_TRACE2_PERF=1 git -C "$1" status --porcelain 2>&1 >/dev/null; }
opendir() { read_trace "$1" | sed -n 's/.*opendir:\([0-9]*\).*/\1/p' | head -1; }
lstats() { read_trace "$1" | sed -n 's/.*sum_lstat:\([0-9]*\).*/\1/p' | head -1; }
index_sum() { shasum "$1/.git/index" | cut -d' ' -f1; }
stale_it() { echo 'matches-nothing' >> "$1/.git/info/exclude"; }

CASE=W1; if want "$@"; then
    # The fixture must be the case: a held cache and a read past 1,000 lstats.
    fresh w1
    ok "W1 fixture: the cache held" 0 "$(opendir "$DIR")"
    ok "W1 fixture: the read lstats every file" 1 "$([ "$(lstats "$DIR")" -gt 1000 ] && echo 1 || echo 0)"
    before=$(index_sum "$DIR")
    ok "W1 a held cache prints nothing" "" "$("$WARM")"
    ok "W1 a held cache is not rewritten" "$before" "$(index_sum "$DIR")"
fi

CASE=W2; if want "$@"; then
    fresh w2
    stale_it "$DIR"
    ok "W2 fixture: the read walked" 1 "$([ "$(opendir "$DIR")" -gt 100 ] && echo 1 || echo 0)"
    out=$("$WARM")
    ok "W2 a stale cache is rewritten" 1 "$(grep -c 'rewrote .*w2' <<<"$out")"
    ok "W2 the rewrite repaired it" 0 "$(opendir "$DIR")"
    ok "W2 the next run has nothing to do" "" "$("$WARM")"
fi

CASE=W9; if want "$@"; then
    # info/exclude is shared, so one change invalidates every linked worktree.
    fresh w9
    git -C "$DIR" worktree add -q "$SANDBOX/w9-linked" -b linked
    settle "$SANDBOX/w9-linked"
    stale_it "$DIR"
    out=$("$WARM")
    ok "W9 every linked worktree is rewritten" 2 "$(grep -c ' rewrote ' <<<"$out")"
fi

echo "$PASS passed, $FAIL failed${FAILED:+:$FAILED}"
[ "$FAIL" -eq 0 ]
