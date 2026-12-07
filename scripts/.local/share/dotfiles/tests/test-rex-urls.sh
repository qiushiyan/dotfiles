#!/usr/bin/env bash
# test-rex-urls.sh — the picker behind Rex's prefix u (rex-urls): which URLs
# and files it finds in a pane, and what enter and ctrl-y do with the pick.
# Opening it on the Mac the person is at is Rex's `rex open`, stubbed here.
#
# Usage: bash test-rex-urls.sh [P1 P2 ...]
#
# ISOLATION. A sandbox HOME holds a link to the tool. Stubs at the head of PATH
# stand in for fzf (picks by a variable), rex (prints a fixture capture, and
# records what `rex open` was given, or fails as REX_OPEN_FAIL says) and sleep.
# No server is reached and nothing opens.

set -uo pipefail

REPO="$(cd "$(dirname "$0")/../../../../.." && pwd)"
PASS=0; FAIL=0; SKIP=0; FAILED=""
SANDBOX=$(cd "$(mktemp -d /tmp/rex-urls-test.XXXXXX)" && pwd -P)
cleanup() {
  [ -n "${KEEP:-}" ] && { echo "kept $SANDBOX"; return; }
  rm -rf "${SANDBOX:-}"
}
trap cleanup EXIT

ok() {  # ok <name> <expected> <actual>
  if [ "$2" = "$3" ]; then PASS=$((PASS+1))
  else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$1" "$2" "$3"; fi
}
want() { [ ${#ONLY[@]} -eq 0 ] && return 0; case " ${ONLY[*]} " in *" $CASE "*) return 0;; esac; return 1; }
yn() { "$@" && echo yes || echo no; }
ONLY=("$@")

BIN=$SANDBOX/bin; mkdir -p "$BIN"
export SANDBOX
# fzf: keeps the list, reports FZF_KEY and the FZF_LINE'th line; none is esc.
cat > "$BIN/fzf" <<'STUB'
#!/bin/sh
cat > "$SANDBOX/listed"
[ -n "${FZF_LINE:-}" ] || exit 130
printf '%s\n' "${FZF_KEY:-enter}"
sed -n "${FZF_LINE}p" "$SANDBOX/listed"
STUB
cat > "$BIN/rex" <<'STUB'
#!/bin/sh
case $1 in
  capture) cat "$SANDBOX/capture" ;;
  open) [ -n "${REX_OPEN_FAIL:-}" ] && { echo "$REX_OPEN_FAIL" >&2; exit 1; }
        shift; printf '%s\n' "$*" >> "$SANDBOX/opened" ;;
  *) exit 2 ;;
esac
STUB
printf '#!/bin/sh\nexit 0\n' > "$BIN/sleep"
chmod +x "$BIN"/*

mkdir -p "$SANDBOX/host/work/src" "$SANDBOX/host/out" "$SANDBOX/host/.local/bin"
ln -sf "$REPO/rex/.local/bin/rex-urls" "$SANDBOX/host/.local/bin/"
clean() { rm -f "$SANDBOX/opened" "$SANDBOX/listed"; }
on_host() { HOME="$SANDBOX/host" PATH="$BIN:$PATH" "$@"; }
URLS=$REPO/rex/.local/bin/rex-urls
pick() {  # pick <line> [key]: the picker on the host
  (cd "$SANDBOX/host/work" && FZF_LINE=$1 FZF_KEY=${2:-enter} on_host bash "$URLS" s b)
}
opened() { cat "$SANDBOX/opened" 2>/dev/null; }

# A screen as fullscreen Claude Code draws it, its renderer's own breaks kept.
L=$SANDBOX/host/work/a-rather-long-directory-name-to-force-wrapping-at-eighty/and-another-long-segment-here
mkdir -p "$L"
FULL=$L/report-final-version.png
for f in "$FULL" "$SANDBOX/host/work/short.txt" "$SANDBOX/host/work/src/app.ts" "$SANDBOX/host/work/src/line.ts" "$SANDBOX/host/out/tilde.txt"; do printf x > "$f"; done
P1=$SANDBOX/host/work/a-rather-long-direct
P2=ory-name-to-force-wrapping-at-eighty/and-another-long-segment-here/report-final
P3=-version.png
cat > "$SANDBOX/capture" <<SCREEN
❯ Run: ls

⏺ Bash(ls $P1
  $P2
  $P3)
  ⎿  ~/out/tilde.txt and a word
  see src/line.ts:12:3 then a/src/app.ts, and /no/such/file.png
⏺ https://example.com/old, then short.txt.
  A prose row that ends in a path that does not exist /no/such/
  next-row-word
  https://example.com/new
SCREEN

CASE=P1; if want; then clean
  pick "" >/dev/null 2>&1
  ok "P1 the list: newest first, each once, whole paths only, broken ones rejoined" \
"https://example.com/new
$SANDBOX/host/work/short.txt
https://example.com/old
$SANDBOX/host/work/src/app.ts
$SANDBOX/host/work/src/line.ts
$SANDBOX/host/out/tilde.txt
$FULL" "$(cat "$SANDBOX/listed" 2>/dev/null)"
fi

CASE=P2; if want; then clean
  pick 7 >/dev/null 2>&1
  ok "P2 enter on a rejoined file hands its whole path to rex open" "$FULL" "$(opened)"
  clean; pick 1 >/dev/null 2>&1
  ok "P2 enter on a URL hands it to rex open" "https://example.com/new" "$(opened)"
fi

CASE=P3; if want; then clean
  out=$(pick 2 ctrl-y 2>&1)
  ok "P3 ctrl-y copies the absolute path through the terminal" \
    "$(printf '\033]52;c;%s\a' "$(printf %s "$SANDBOX/host/work/short.txt" | base64 | tr -d '\n')")" "$out"
  ok "P3 and opens nothing" "" "$(opened)"
fi

has() { case "$1" in *"$2"*) echo yes ;; *) echo no ;; esac; }
CASE=P4; if want; then clean
  out=$(REX_OPEN_FAIL="no app to open it in" pick 2 2>&1)
  ok "P4 a failed open copies and names why" "yes yes" \
    "$(has "$out" $'\e]52;c;') $(has "$out" 'not opened, copied it instead: no app to open it in')"
fi

echo "$PASS passed, $FAIL failed${SKIP:+, $SKIP skipped}${FAILED:+ ($FAILED )}"
[ "$FAIL" -eq 0 ]
