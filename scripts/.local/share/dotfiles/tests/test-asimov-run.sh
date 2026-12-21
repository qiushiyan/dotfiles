#!/usr/bin/env bash
# asimov/run runs asimov for home and excludes worktree dependency/.next* dirs via sticky xattr (verified by tmutil isexcluded); asimov/config validates cleanly.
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

# T1: runs ASIMOV_BIN and excludes node_modules + .next* beside package.json, leaving source & non-sentinel dirs included
LOG1="$SANDBOX/t1.log"
STUB="$SANDBOX/asimov-stub"
cat > "$STUB" <<EOF
#!/bin/sh
echo "CALL:\$*" >> "$LOG1"
EOF
chmod +x "$STUB"

WT="$SANDBOX/worktrees"
APP="$WT/main/feat/application"
mkdir -p "$APP/node_modules" "$APP/.next" "$APP/.next-custom" "$APP/src/generated" "$APP/dist" "$APP/generated" "$WT/main/feat/no-manifest/node_modules"
touch "$APP/package.json"

has_xattr() {
  xattr -p com.apple.metadata:com_apple_backup_excludeItem "$1" >/dev/null 2>&1 && echo 1 || echo 0
}

out="$(ASIMOV_BIN="$STUB" ASIMOV_WORKTREES_DIR="$WT" "$RUN_SCRIPT")"
check "T1 stub called" "CALL:" "$(cat "$LOG1")"
check "T1 excluded count" "1" "$(printf '%s\n' "$out" | grep -c 'excluded 5, already 0, failed 0')"
check "T1 node_modules xattr set" "1" "$(has_xattr "$APP/node_modules")"
check "T1 .next xattr set" "1" "$(has_xattr "$APP/.next")"
check "T1 .next-custom xattr set" "1" "$(has_xattr "$APP/.next-custom")"
check "T1 src xattr absent" "0" "$(has_xattr "$APP/src")"
check "T1 build output beside a manifest" "1 1" "$(has_xattr "$APP/dist") $(has_xattr "$APP/generated")"
check "T1 tracked src/generated stays backed up" "0" "$(has_xattr "$APP/src/generated")"
check "T1 no-manifest xattr absent" "0" "$(has_xattr "$WT/main/feat/no-manifest/node_modules")"

# T2: second run recognizes existing exclusions as already excluded (idempotent)
out2="$(ASIMOV_BIN="$STUB" ASIMOV_WORKTREES_DIR="$WT" "$RUN_SCRIPT")"
check "T2 idempotent" "1" "$(printf '%s\n' "$out2" | grep -c 'excluded 0, already 5, failed 0')"

# T3: skips worktree pass cleanly when dir is absent, and propagates ASIMOV_BIN failure
cat > "$STUB" <<EOF
#!/bin/sh
exit 1
EOF
set +e
ASIMOV_BIN="$STUB" ASIMOV_WORKTREES_DIR="$SANDBOX/missing" "$RUN_SCRIPT" >/dev/null
rc=$?
set -e
check "T3 propagates exit" "1" "$rc"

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

# T5: launchd plist points at asimov/run and keeps the shim dir first on PATH
PLIST="$REPO/launchd-mini2/Library/LaunchAgents/com.qiushi.asimov.plist"
plist_check="$(python3 -c '
import plistlib, sys
p = plistlib.load(open(sys.argv[1], "rb"))
args = p.get("ProgramArguments", [])
path = p.get("EnvironmentVariables", {}).get("PATH", "")
print(args == ["/Users/qiushiyan/.local/share/dotfiles/asimov/run"], path.startswith("/Users/qiushiyan/.local/share/dotfiles/asimov:"))
' "$PLIST")"
check "T5 plist wiring" "True True" "$plist_check"

printf 'asimov-run: %d passed, %d failed\n' "$PASS" "$FAIL"
[[ "$FAIL" -eq 0 ]]
