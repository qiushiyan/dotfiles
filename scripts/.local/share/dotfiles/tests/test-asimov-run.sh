#!/usr/bin/env bash
# asimov/run runs both the cached home pass and a direct --no-cache scan of .worktrees; asimov/config validates and excludes custom .next* and skill-evals caches.
# covers: scripts/.local/share/dotfiles/asimov/run scripts/.config/asimov/config launchd-mini2/Library/LaunchAgents/com.qiushi.asimov.plist
set -euo pipefail

REPO="$(cd "$(dirname "$0")/../../../../.." && pwd -P)"
RUN_SCRIPT="$REPO/scripts/.local/share/dotfiles/asimov/run"
CONFIG_FILE="$REPO/scripts/.config/asimov/config"

SANDBOX="$(mktemp -d "${TMPDIR:-/tmp}/asimov-run-test.XXXXXX")"
trap 'rm -rf "$SANDBOX"' EXIT

PASS=0
FAIL=0
check() {
  local name="$1" expected="$2" actual="$3"
  if [[ "$expected" == "$actual" ]]; then
    PASS=$((PASS + 1))
  else
    FAIL=$((FAIL + 1))
    printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$name" "$expected" "$actual"
  fi
}

# T1: runs home pass then --no-cache <worktrees> when worktrees dir exists
LOG1="$SANDBOX/t1.log"
STUB="$SANDBOX/asimov-stub"
cat > "$STUB" <<EOF
#!/bin/sh
echo "CALL:\$*" >> "$LOG1"
EOF
chmod +x "$STUB"
WT="$SANDBOX/worktrees"
mkdir -p "$WT"

ASIMOV_BIN="$STUB" ASIMOV_WORKTREES_DIR="$WT" "$RUN_SCRIPT"
check "T1 calls" "$(printf 'CALL:\nCALL:--no-cache %s' "$WT")" "$(cat "$LOG1")"

# T2: skips --no-cache when worktrees dir is absent
LOG2="$SANDBOX/t2.log"
cat > "$STUB" <<EOF
#!/bin/sh
echo "CALL:\$*" >> "$LOG2"
EOF
ASIMOV_BIN="$STUB" ASIMOV_WORKTREES_DIR="$SANDBOX/missing" "$RUN_SCRIPT"
check "T2 calls" "CALL:" "$(cat "$LOG2")"

# T3: propagates failure from either pass while still running both
LOG3="$SANDBOX/t3.log"
cat > "$STUB" <<EOF
#!/bin/sh
echo "CALL:\$*" >> "$LOG3"
[ "\$1" = "--no-cache" ] && exit 1
exit 0
EOF
set +e
ASIMOV_BIN="$STUB" ASIMOV_WORKTREES_DIR="$WT" "$RUN_SCRIPT"
rc=$?
set -e
check "T3 exit" "1" "$rc"
check "T3 both ran" "2" "$(wc -l < "$LOG3" | tr -d ' ')"

# T4: config file parses cleanly with asimov doctor in an isolated HOME
if command -v asimov >/dev/null 2>&1; then
  TEST_HOME="$SANDBOX/home"
  mkdir -p "$TEST_HOME/.config/asimov"
  cp "$CONFIG_FILE" "$TEST_HOME/.config/asimov/config"
  doc_out="$(HOME="$TEST_HOME" asimov doctor 2>&1 || true)"
  if printf '%s\n' "$doc_out" | grep -Fq "config looks valid"; then
    PASS=$((PASS + 1))
  else
    FAIL=$((FAIL + 1))
    printf '  FAIL T4 doctor config check\n%s\n' "$doc_out"
  fi
fi

printf 'asimov-run: %d passed, %d failed\n' "$PASS" "$FAIL"
[[ "$FAIL" -eq 0 ]]
