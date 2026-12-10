#!/usr/bin/env bash
# Every machine in twin.toml starts its login at once, locally here and over ssh in a login shell elsewhere, and every link prints before any outcome.
# covers: scripts/.local/bin/planlab-login-all twin/.config/twin/twin.toml
#
# Usage: bash test-planlab-login-all.sh
#
# ISOLATION. ssh, zsh and planlab are stubs on PATH: ssh runs the remote
# command here through the stub zsh, and planlab prints a login transcript
# without reaching Planlab. HOME is a temporary directory holding a copy of
# the working tree's twin.toml, which is read live because it changes.

set -uo pipefail

TOOL="$(cd "$(dirname "$0")/../../../bin" && pwd)/planlab-login-all"
REPO="$(cd "$(dirname "$0")/../../../../.." && pwd)"
PASS=0; FAIL=0; FAILED=""

SANDBOX=$(mktemp -d "${TMPDIR:-/tmp}/planlab-login-all-test.XXXXXX")
cd "$SANDBOX" || exit 1
cleanup() { [ -n "${KEEP:-}" ] && { echo "kept $SANDBOX"; return; }; rm -rf "${SANDBOX:-}"; }
trap cleanup EXIT

ok() {  # ok <name> <expected> <actual>
    if [ "$2" = "$3" ]; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$1" "$2" "$3"; fi
}
line_of() { printf '%s\n' "$2" | grep -nF -- "$1" | head -n 1 | cut -d: -f1; }  # line_of <needle> <haystack>

want() { [ ${#ONLY[@]} -eq 0 ] && return 0; case " ${ONLY[*]} " in *" $CASE "*) return 0;; esac; return 1; }
ONLY=("$@")

mkdir -p "$SANDBOX/bin"
# Stub ssh: logs the call and runs the remote command here as that host.
cat > "$SANDBOX/bin/ssh" <<'EOF'
#!/bin/bash
printf 'ssh %s\n' "$*" >> "$STUB_LOG"
while [ $# -gt 0 ]; do case $1 in -o) shift 2 ;; -*) shift ;; *) break ;; esac; done
host=$1; shift
STUB_HOST=$host exec bash -c "$*"
EOF
# Stub zsh: only the login shell's -lc is expected.
cat > "$SANDBOX/bin/zsh" <<'EOF'
#!/bin/bash
printf 'zsh %s\n' "$1" >> "$STUB_LOG"
[ "$1" = -lc ] || exit 97
exec bash -c "$2"
EOF
# Stub planlab: logs each argument bracketed, prints login's transcript on
# stderr, and approves.
cat > "$SANDBOX/bin/planlab" <<'EOF'
#!/bin/bash
who=${STUB_HOST:-local}
# One write per line: two machines' logins append at the same time.
line="planlab@$who$(printf ' [%s]' "$@")"; printf '%s\n' "$line" >> "$STUB_LOG"
code=$(printf '%s' "$who" | tr a-z A-Z)-0001
cat >&2 <<EOT
Requesting a Backstage token for this device ($who).

  Open:  https://backstage.example/backstage/device
  Code:  $code        (expires in 10 minutes)

Or open https://backstage.example/backstage/device?code=$code
Waiting for approval…  (Ctrl-C to cancel)
EOT
echo "✓ Approved by you@example.com in your browser." >&2
echo "  Token \"$who\" saved, bound to this device." >&2
EOF
chmod +x "$SANDBOX/bin/"*
export PATH="$SANDBOX/bin:$PATH"

# A new HOME holding the working tree's twin.toml, as its first machine.
rm -rf "$SANDBOX/home" "$SANDBOX/log"; mkdir -p "$SANDBOX/home/.config/twin"
export HOME="$SANDBOX/home" STUB_LOG="$SANDBOX/log"
unset STUB_HOST TWIN_MANIFEST
: > "$STUB_LOG"
cp "$REPO/twin/.config/twin/twin.toml" "$HOME/.config/twin/twin.toml"
N=$(grep -c '^\[machines\.[A-Za-z0-9_-]*\]' "$HOME/.config/twin/twin.toml")
sed -n 's/^\[machines\.\([A-Za-z0-9_-]*\)\].*/\1/p' "$HOME/.config/twin/twin.toml" | head -n 1 > "$HOME/.config/machine"
log() { cat "$STUB_LOG"; }

CASE=L1; if want; then
    out=$("$TOOL" 2>&1); rc=$?
    ok "L1 exit 0" 0 "$rc"
    ok "L1 the manifest has machines" yes "$([ "$N" -ge 2 ] && echo yes || echo no)"
    ok "L1 one login per machine" "$N" "$(grep -c '^planlab@' "$STUB_LOG")"
    ok "L1 this machine logs in here" 1 "$(grep -cF 'planlab@local [backstage] [login]' "$STUB_LOG")"
    ok "L1 the others over ssh, without prompting" $((N - 1)) "$(grep -c '^ssh .*BatchMode=yes' "$STUB_LOG")"
    ok "L1 in a login shell" $((N - 1)) "$(grep -c '^zsh -lc$' "$STUB_LOG")"
    ok "L1 a link per machine" "$N" "$(printf '%s\n' "$out" | grep -c '?code=')"
    last_link=$(printf '%s\n' "$out" | grep -n '?code=' | tail -n 1 | cut -d: -f1)
    first_outcome=$(line_of ': approved' "$out")
    ok "L1 every link before any outcome" yes "$([ -n "$last_link" ] && [ -n "$first_outcome" ] && [ "$last_link" -lt "$first_outcome" ] && echo yes || echo no)"
    ok "L1 all approved" "$N" "$(printf '%s\n' "$out" | grep -c ': approved$')"
fi

echo "planlab-login-all: $PASS passed, $FAIL failed${FAILED:+ ($FAILED )}"
[ "$FAIL" -eq 0 ]
