#!/usr/bin/env bash
# Rotation writes production secrets only from a proven clipboard token, changing just its line; no secret reaches argv; a due token sends one DM.
# covers: scripts/.local/bin/planlab-tokens
#
# Usage: bash test-planlab-tokens.sh [P2 R1 R2 ...]
#
# ISOLATION. curl, slack, aws and pbpaste are stubs on PATH that log every
# call and answer from sandbox files, and HOME is a temporary directory, so
# nothing reaches Planlab, Slack or AWS (the slack stub stays even though no
# case takes the own-DM path, so a regression into it cannot post for real).
# Z1 asserts the real state directory, the one thing the tool writes, is
# untouched.

set -uo pipefail

TOOL="$(cd "$(dirname "$0")/../../../bin" && pwd)/planlab-tokens"
PASS=0; FAIL=0; FAILED=""

SANDBOX=$(mktemp -d "${TMPDIR:-/tmp}/planlab-tokens-test.XXXXXX")
cd "$SANDBOX" || exit 1
real_before() { ls -la "$HOME/.local/state/planlab-tokens" 2>/dev/null | shasum; }
REAL_HOME=$HOME
REAL_BEFORE=$(real_before)
cleanup() { [ -n "${KEEP:-}" ] && { echo "kept $SANDBOX"; return; }; rm -rf "${SANDBOX:-}"; }
trap cleanup EXIT

ok() {  # ok <name> <expected> <actual>
    if [ "$2" = "$3" ]; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$1" "$2" "$3"; fi
}
has() { printf '%s' "$2" | grep -qF -- "$1" && echo yes || echo no; }  # has <needle> <haystack>

want() { [ ${#ONLY[@]} -eq 0 ] && return 0; case " ${ONLY[*]} " in *" $CASE "*) return 0;; esac; return 1; }
ONLY=("$@")

LOCAL_SECRET=localSecretAAAA1111
EVAL_SECRET=evalSecretBBBB2222
WALL_SECRET=wallSecretCCCC3333
NOW=$(date +%s)
iso() { date -u -r $(( NOW + $1 )) +%Y-%m-%dT%H:%M:%S.000Z; }  # iso <seconds from now>
DAY=86400

mkdir -p "$SANDBOX/bin"
# Stub curl: the bearer arrives on stdin (-H @-) and is logged apart from
# argv. The token list answers 200 to an accepted secret, else 401; the wall
# accepts its token; Slack answers auth.test and records the
# chat.postMessage body.
cat > "$SANDBOX/bin/curl" <<'EOF'
#!/bin/bash
printf 'curl %s\n' "$*" >> "$STUB_ARGV"
hdr=""; case " $* " in *" @- "*) hdr=$(cat); printf '%s\n' "$hdr" >> "$STUB_STDIN" ;; esac
bearer=$(printf '%s' "$hdr" | sed -n 's/^Authorization: Bearer //p')
url=${!#}; data=""
while [ $# -gt 0 ]; do [ "$1" = --data-binary ] && data=$2; shift; done
case $url in
  */api/admin/backstage-tokens)
    case " $STUB_ACCEPT " in *" $bearer "*) cat "$STUB_LIST"; printf '\n200' ;; *) printf 'unauthorized\n401' ;; esac ;;
  */api/loopy-status)
    echo '{"window":"24h","configured":true,"data":{"ok":true}}' ;;
  */auth.test)
    if [ "$bearer" = xoxp-test ]; then echo '{"ok":true,"user_id":"UTEST"}'; else echo '{"ok":false,"error":"invalid_auth"}'; fi ;;
  */chat.postMessage)
    printf '%s' "$data" > "$STUB_POSTED"
    if [ "$bearer" = xoxb-test ]; then echo '{"ok":true}'; else echo '{"ok":false,"error":"not_authed"}'; fi ;;
  *) echo "stub curl: unexpected $url" >&2; exit 99 ;;
esac
EOF
cat > "$SANDBOX/bin/slack" <<'EOF'
#!/bin/sh
printf 'slack %s\n' "$*" >> "$STUB_ARGV"
case $1 in
  whoami) echo "planlab: qiushi (UTEST) at Planlab · planlab.example · bot token registered" ;;
  post) cat > "$STUB_SLACK_POSTED" ;;
  *) echo "stub slack: unexpected: $*" >&2; exit 99 ;;
esac
EOF
cat > "$SANDBOX/bin/pbpaste" <<'EOF'
#!/bin/sh
cat "$STUB_CLIPBOARD"
EOF
# Stub aws: the secret lives in $STUB_SECRET; a put replaces it with stdin.
cat > "$SANDBOX/bin/aws" <<'EOF'
#!/bin/sh
printf 'aws %s profile=%s\n' "$*" "${AWS_PROFILE:-}" >> "$STUB_ARGV"
case "$1 $2" in
  "sts get-caller-identity") echo '{}' ;;
  "secretsmanager get-secret-value") cat "$STUB_SECRET" ;;
  "secretsmanager put-secret-value") cat > "$STUB_SECRET"; echo v-new ;;
  *) echo "stub aws: unexpected: $*" >&2; exit 99 ;;
esac
EOF
chmod +x "$SANDBOX/bin/"*
export PATH="$SANDBOX/bin:$PATH"

# fresh: a new HOME with the env file and Slack tokens, empty logs, and the
# list answer built from "label:createdOffset:expiresOffset[:audience]"
# arguments.
fresh() {
    rm -rf "$SANDBOX/home" "$SANDBOX"/*.log "$SANDBOX"/posted*; mkdir -p "$SANDBOX/home/.planlab" "$SANDBOX/home/.config/slack"
    export HOME="$SANDBOX/home"
    export STUB_ARGV="$SANDBOX/argv.log" STUB_STDIN="$SANDBOX/stdin.log" STUB_POSTED="$SANDBOX/posted.json"
    export STUB_SLACK_POSTED="$SANDBOX/posted-slack.txt" STUB_LIST="$SANDBOX/list.json"
    export STUB_CLIPBOARD="$SANDBOX/clipboard" STUB_SECRET="$SANDBOX/secret"
    export STUB_ACCEPT="$LOCAL_SECRET $EVAL_SECRET $WALL_SECRET"
    : > "$STUB_ARGV"; : > "$STUB_STDIN"
    unset XDG_STATE_HOME SLACK_CONFIG_DIR AWS_PROFILE
    echo "PLANLAB_BACKSTAGE_TOKEN=www.planlab.example:$LOCAL_SECRET" > "$HOME/.planlab/.env"
    printf 'planlab=xoxp-test\nplanlab-bot=xoxb-test\n' > "$HOME/.config/slack/tokens.env"
    local spec label c e a rows=""
    for spec in "$@"; do
        IFS=: read -r label c e a <<<"$spec"
        rows+="${rows:+,}{\"label\":\"$label\",\"createdAt\":\"$(iso "$c")\",\"expiresAt\":\"$(iso "$e")\"${a:+,\"audience\":\"$a\"}}"
    done
    echo "{\"tokens\":[$rows]}" > "$STUB_LIST"
}
posted_text() { jq -r .text "$STUB_POSTED" 2>/dev/null; }
calls() { grep -c "$1" "$STUB_ARGV"; }

CASE=P2; if want; then
    # dev's older token has lapsed but a newer one replaced it; the eval's is due.
    fresh "dev:$((-40*DAY)):$((-10*DAY))" "dev:-$DAY:$((29*DAY))" "EVAL_SUBMIT_TOKEN:$((-27*DAY)):$((3*DAY - DAY/2))"
    out=$("$TOOL" check --notify 2>&1); rc=$?
    text=$(posted_text)
    ok "P2 exit 0" 0 "$rc"
    ok "P2 one DM" 1 "$(calls 'chat.postMessage')"
    ok "P2 DM goes to the user auth.test named" UTEST "$(jq -r .channel "$STUB_POSTED")"
    ok "P2 auth.test with the user token" yes "$(has 'Authorization: Bearer xoxp-test' "$(cat "$STUB_STDIN")")"
    ok "P2 posts with the bot token" yes "$(has 'Authorization: Bearer xoxb-test' "$(cat "$STUB_STDIN")")"
    ok "P2 names the due token" yes "$(has '*EVAL_SUBMIT_TOKEN*' "$text")"
    ok "P2 a replaced token is not due" no "$(has '*dev*' "$text")"
fi

SECRET_BODY=$'DATABASE_URL=postgres://x\nEVAL_SUBMIT_TOKEN=www.planlab.example:oldSecret\nOPENROUTER_API_KEY=sk-or\nPEM<<EOF\nline\nEOF'

CASE=R1; if want; then
    fresh "EVAL_SUBMIT_TOKEN:-60:$((30*DAY))"
    printf '%s' "$SECRET_BODY" > "$STUB_SECRET"
    printf '  www.planlab.example:%s\n' "$EVAL_SECRET" > "$STUB_CLIPBOARD"
    "$TOOL" rotate-eval >/dev/null 2>&1; rc=$?
    ok "R1 exit 0" 0 "$rc"
    ok "R1 the line holds the new token" "EVAL_SUBMIT_TOKEN=www.planlab.example:$EVAL_SECRET" "$(grep '^EVAL_SUBMIT_TOKEN=' "$STUB_SECRET")"
    ok "R1 every other line is byte for byte" "$(printf '%s' "$SECRET_BODY" | grep -v '^EVAL_SUBMIT_TOKEN=')" "$(grep -v '^EVAL_SUBMIT_TOKEN=' "$STUB_SECRET")"
fi

# A clipboard token the list rejects never reaches AWS, for either secret.
CASE=R2; if want; then
    for verb in rotate-eval rotate-dashboard; do
        fresh
        printf 'before' > "$STUB_SECRET"
        echo "www.planlab.example:notAToken" > "$STUB_CLIPBOARD"
        "$TOOL" "$verb" >/dev/null 2>&1; rc=$?
        ok "R2 $verb: a rejected clipboard token exits 1" 1 "$rc"
        ok "R2 $verb: never reaches AWS" 0 "$(calls '^aws')"
        ok "R2 $verb: the secret is as it was" before "$(cat "$STUB_SECRET")"
    done
fi

CASE=R4; if want; then
    fresh
    printf 'DATABASE_URL=postgres://x\n' > "$STUB_SECRET"
    echo "www.planlab.example:$EVAL_SECRET" > "$STUB_CLIPBOARD"
    "$TOOL" rotate-eval >/dev/null 2>&1; rc=$?
    ok "R4 a secret without the line exits 1" 1 "$rc"
    ok "R4 writes nothing" 0 "$(calls 'put-secret-value')"
    : > "$STUB_SECRET"
    "$TOOL" rotate-eval >/dev/null 2>&1; ok "R4 an empty read exits 1" 1 $?
    ok "R4 still writes nothing" 0 "$(calls 'put-secret-value')"
fi

CASE=D1; if want; then
    fresh
    printf 'oldWallSecret' > "$STUB_SECRET"
    printf '  www.planlab.example:%s\n' "$WALL_SECRET" > "$STUB_CLIPBOARD"
    "$TOOL" rotate-dashboard >/dev/null 2>&1; rc=$?
    ok "D1 exit 0" 0 "$rc"
    ok "D1 the secret holds the secret half alone" "$WALL_SECRET" "$(cat "$STUB_SECRET")"
fi

CASE=P8; if want; then
    # Every case above logged its argv here; run one more of each kind.
    fresh "dev:-$DAY:$((2*DAY))"
    "$TOOL" check --notify >/dev/null 2>&1
    printf '%s' "$SECRET_BODY" > "$STUB_SECRET"
    echo "www.planlab.example:$EVAL_SECRET" > "$STUB_CLIPBOARD"
    "$TOOL" rotate-eval >/dev/null 2>&1
    printf 'oldWallSecret' > "$STUB_SECRET"
    echo "www.planlab.example:$WALL_SECRET" > "$STUB_CLIPBOARD"
    "$TOOL" rotate-dashboard >/dev/null 2>&1
    leaked=$(grep -cE "$LOCAL_SECRET|$EVAL_SECRET|$WALL_SECRET|xoxp-test|xoxb-test|oldSecret|oldWallSecret" "$STUB_ARGV")
    ok "P8 no secret on any command line" 0 "$leaked"
fi

CASE=Z1; if want; then
    HOME_SAVED=$HOME; export HOME=$REAL_HOME
    ok "Z1 real state directory untouched" "$REAL_BEFORE" "$(real_before)"
    export HOME=$HOME_SAVED
fi

echo "planlab-tokens: $PASS passed, $FAIL failed${FAILED:+ —$FAILED}"
[ "$FAIL" -eq 0 ]
