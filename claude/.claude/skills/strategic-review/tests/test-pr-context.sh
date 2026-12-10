#!/usr/bin/env bash
# pr-context.sh's digest and context file carry every review thread across pages, PR comments and capped failing-CI tails, and say when a source is unreadable.
# covers: claude/.claude/skills/strategic-review/scripts/pr-context.sh
#
# Usage: bash test-pr-context.sh [P1 P3 ...]   (run it from a scratch directory)
#
# ISOLATION. `gh` is a stub on a PATH that leaves out every directory holding
# the real gh CLI, and HOME is a temporary directory. Local git cases operate
# only on throwaway repositories created inside the sandbox.

set -uo pipefail

HERE=$(cd "$(dirname "$0")" && pwd -P)
SCRIPT=$HERE/../scripts/pr-context.sh
PASS=0; FAIL=0; FAILED=""

SANDBOX=$(mktemp -d "${TMPDIR:-/tmp}/pr-context-test.XXXXXX")
SANDBOX=$(cd "$SANDBOX" && pwd -P)
cleanup() {
    [ -n "${KEEP:-}" ] && { echo "kept $SANDBOX"; return; }
    case "$SANDBOX" in */pr-context-test.*) rm -rf "$SANDBOX" ;; esac
}
trap cleanup EXIT

ok() {  # ok <name> <expected> <actual>
    if [ "$2" = "$3" ]; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$1" "$2" "$3"; fi
}
has() {  # has <name> <needle> <file>
    if grep -Fq -- "$2" "$3"; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    missing: %s\n    in:      %s\n' "$1" "$2" "$3"; fi
}
on_one_line() {  # on_one_line <name> <needle> <needle2> <file>: some line holds both
    if grep -F -- "$2" "$4" | grep -F -- "$3" >/dev/null; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    no line with: %s and %s\n    in:           %s\n' "$1" "$2" "$3" "$4"; fi
}
lacks() {  # lacks <name> <needle> <file>
    if ! grep -Fq -- "$2" "$3"; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    unexpected: %s\n    in:         %s\n' "$1" "$2" "$3"; fi
}
want() { [ ${#ONLY[@]} -eq 0 ] && return 0; case " ${ONLY[*]} " in *" $CASE "*) return 0;; esac; return 1; }
ONLY=("$@")

# Build a clean PATH holding stub gh plus system tools + jq/git/perl, never real gh.
JQ_BIN=$(command -v jq)
GIT_BIN=$(command -v git)
PERL_BIN=$(command -v perl)   # pr-context.sh itself needs perl
mkdir -p "$SANDBOX/bin" "$SANDBOX/tools" "$SANDBOX/home" "$SANDBOX/fixtures"
ln -sf "$JQ_BIN" "$SANDBOX/tools/jq"
ln -sf "$GIT_BIN" "$SANDBOX/tools/git"
ln -sf "$PERL_BIN" "$SANDBOX/tools/perl"

cat > "$SANDBOX/bin/gh" <<'EOF'
#!/usr/bin/env bash
set -uo pipefail
printf '%s\n' "$*" >> "$GH_LOG"

case "${1:-}" in
  pr)
    case "${2:-}" in
      view)
        cat "$FIX_DIR/pr-view.json"
        exit 0
        ;;
      checks)
        if [ -f "$FIX_DIR/checks.json" ]; then
          cat "$FIX_DIR/checks.json"
        fi
        exit "${FIX_CHECKS_RC:-0}"
        ;;
    esac
    ;;
  api)
    if [ "${2:-}" = "graphql" ]; then
      if [ "${FIX_GRAPHQL_FAIL:-0}" = "1" ]; then
        echo "gh: GraphQL error" >&2
        exit 1
      fi
      cat "$FIX_DIR/threads.json"
      exit 0
    fi
    if [[ "${2:-}" == */files ]]; then
      # Match --jq output shape: additions\tdeletions\tfilename
      jq -r '.[] | "\(.additions)\t\(.deletions)\t\(.filename)"' "$FIX_DIR/files.json"
      exit 0
    fi
    ;;
  run)
    if [ "${2:-}" = "view" ]; then
      shift 2
      target=""
      if [ "${1:-}" = "--job" ]; then
        target="job-${2}"
      else
        target="run-${1}"
      fi
      if [ -f "$FIX_DIR/${target}.err" ]; then
        cat "$FIX_DIR/${target}.err" >&2
        exit 1
      fi
      if [ -f "$FIX_DIR/${target}.log" ]; then
        cat "$FIX_DIR/${target}.log"
        exit 0
      fi
      exit 0
    fi
    ;;
esac

echo "stub gh: unexpected invocation: $*" >&2
exit 99
EOF
chmod +x "$SANDBOX/bin/gh"

export HOME="$SANDBOX/home"
export PATH="$SANDBOX/bin:$SANDBOX/tools:/usr/bin:/bin"

fresh_case() {
    CASE_DIR="$SANDBOX/$CASE"
    export FIX_DIR="$CASE_DIR/fix"
    export GH_LOG="$CASE_DIR/gh.log"
    OUT_DIR="$CASE_DIR/out"
    mkdir -p "$FIX_DIR" "$OUT_DIR" "$CASE_DIR/cwd"
    : > "$GH_LOG"
    unset FIX_CHECKS_RC FIX_GRAPHQL_FAIL
    unset PR_CONTEXT_MAX_CI_LOGS
}

write_base_pr() {
    cat > "$FIX_DIR/pr-view.json" <<'JSON'
{
  "number": 42,
  "title": "feat: tidy route dispatch",
  "url": "https://github.com/org/repo/pull/42",
  "state": "OPEN",
  "isDraft": false,
  "mergeable": "MERGEABLE",
  "author": { "login": "alice" },
  "labels": [{ "name": "ci" }],
  "headRefName": "feat/tidy-dispatch",
  "headRefOid": "1111111111111111111111111111111111111111",
  "baseRefName": "main",
  "additions": 35,
  "deletions": 12,
  "body": "Shortizes dispatch.",
  "commits": [
    { "oid": "1111111111111111111111111111111111111111", "messageHeadline": "feat: tidy route dispatch", "messageBody": "Body line." }
  ],
  "comments": [
    {
      "author": { "login": "bob" },
      "createdAt": "2026-12-01T10:00:00Z",
      "body": "Top-level note about rollout.",
      "isMinimized": false,
      "minimizedReason": ""
    },
    {
      "author": { "login": "oldbot" },
      "createdAt": "2026-12-01T09:00:00Z",
      "body": "SECRET_MINIMIZED_NOISE_DO_NOT_DUMP",
      "isMinimized": true,
      "minimizedReason": "OUTDATED"
    }
  ]
}
JSON
    cat > "$FIX_DIR/files.json" <<'JSON'
[
  { "additions": 30, "deletions": 10, "filename": "src/a.ts" },
  { "additions": 5, "deletions": 2, "filename": "src/b.ts" }
]
JSON
}

# ── P1: Green PR with inline review threads + top-level comments ──────────────
CASE=P1
if want; then
    fresh_case
    write_base_pr
    cat > "$FIX_DIR/checks.json" <<'JSON'
[
  { "name": "unit_tests", "bucket": "pass", "link": "https://github.com/org/repo/actions/runs/100/job/200" }
]
JSON
    cat > "$FIX_DIR/threads.json" <<'JSON'
{
  "data": {
    "repository": {
      "pullRequest": {
        "reviewThreads": {
          "pageInfo": { "hasNextPage": false, "endCursor": null },
          "nodes": [
            {
              "isResolved": false,
              "isOutdated": false,
              "path": "src/a.ts",
              "line": 15,
              "originalLine": 15,
              "comments": {
                "totalCount": 2,
                "nodes": [
                  { "author": { "login": "coderabbitai" }, "createdAt": "2026-12-01T11:00:00Z", "body": "Guard misses empty token." },
                  { "author": { "login": "alice" }, "createdAt": "2026-12-01T11:05:00Z", "body": "Will tighten before merge." }
                ]
              }
            },
            {
              "isResolved": true,
              "isOutdated": true,
              "path": "src/b.ts",
              "line": null,
              "originalLine": 88,
              "comments": {
                "totalCount": 1,
                "nodes": [
                  { "author": { "login": "coderabbitai" }, "createdAt": "2026-12-01T10:30:00Z", "body": "Earlier line was shadowed." }
                ]
              }
            }
          ]
        }
      }
    }
  }
}
JSON
    (cd "$CASE_DIR/cwd" && bash "$SCRIPT" "https://github.com/org/repo/pull/42" "$OUT_DIR" >"$CASE_DIR/stdout.txt" 2>"$CASE_DIR/stderr.txt")
    rc=$?
    ctx="$OUT_DIR/pr-42.md"
    ok "P1 exits 0" "0" "$rc"
    has "P1 stdout counts unresolved threads" "1 unresolved of 2 threads" "$CASE_DIR/stdout.txt"
    has "P1 stdout counts PR comments" "2 on the PR" "$CASE_DIR/stdout.txt"
    lacks "P1 stdout stays compact (no thread body)" "Guard misses empty token." "$CASE_DIR/stdout.txt"
    lacks "P1 stdout stays compact (no PR comment body)" "Top-level note about rollout." "$CASE_DIR/stdout.txt"
    on_one_line "P1 ctx places the unresolved thread" "src/a.ts:15" "unresolved" "$ctx"
    on_one_line "P1 ctx places the resolved thread by originalLine" "src/b.ts:88" "resolved" "$ctx"
    ok "P1 ctx does not mark the resolved thread unresolved" 0 "$(grep -F 'src/b.ts:88' "$ctx" | grep -c unresolved)"
    has "P1 ctx has the reviewer's body" "Guard misses empty token." "$ctx"
    has "P1 ctx has the reply's author" "@alice" "$ctx"
    has "P1 ctx has the PR comment's body" "Top-level note about rollout." "$ctx"
    lacks "P1 ctx omits a minimized comment's body" "SECRET_MINIMIZED_NOISE_DO_NOT_DUMP" "$ctx"
fi

# ── P2: Multi-page GraphQL pagination merges all reviewThreads ────────────────
CASE=P2
if want; then
    fresh_case
    write_base_pr
    printf '[{"name":"ci","bucket":"pass","link":"https://github.com/org/repo/actions/runs/1/job/2"}]\n' > "$FIX_DIR/checks.json"
    cat > "$FIX_DIR/threads.json" <<'JSON'
{"data":{"repository":{"pullRequest":{"reviewThreads":{"pageInfo":{"hasNextPage":true,"endCursor":"c1"},"nodes":[{"isResolved":false,"isOutdated":false,"path":"src/p1.ts","line":10,"originalLine":10,"comments":{"totalCount":1,"nodes":[{"author":{"login":"bot1"},"createdAt":"2026-12-01T01:00:00Z","body":"Page one issue."}]}}]}}}}}
{"data":{"repository":{"pullRequest":{"reviewThreads":{"pageInfo":{"hasNextPage":false,"endCursor":null},"nodes":[{"isResolved":true,"isOutdated":false,"path":"src/p2.ts","line":20,"originalLine":20,"comments":{"totalCount":1,"nodes":[{"author":null,"createdAt":"2026-12-01T02:00:00Z","body":"Page two from deleted user."}]}}]}}}}}
JSON
    (cd "$CASE_DIR/cwd" && bash "$SCRIPT" "https://github.com/org/repo/pull/42" "$OUT_DIR" >"$CASE_DIR/stdout.txt" 2>"$CASE_DIR/stderr.txt")
    rc=$?
    ctx="$OUT_DIR/pr-42.md"
    ok "P2 exits 0" "0" "$rc"
    has "P2 merges both GraphQL pages" "## Review threads (2 total, 1 unresolved)" "$ctx"
    has "P2 includes page 1 thread" "Page one issue." "$ctx"
    has "P2 includes page 2 thread" "Page two from deleted user." "$ctx"
    has "P2 handles null author as ghost" "**@ghost** (2026-12-01T02:00:00Z):" "$ctx"
fi

# ── P3: failing CI logs: capped tail, run-only check, failed fetch, check cap ─
CASE=P3
if want; then
    fresh_case
    write_base_pr
    export FIX_CHECKS_RC=1
    export PR_CONTEXT_MAX_CI_LOGS=3
    cat > "$FIX_DIR/checks.json" <<'JSON'
[
  { "name": "unit_tests", "bucket": "fail", "link": "https://github.com/org/repo/actions/runs/500/job/555" },
  { "name": "run_only_check", "bucket": "fail", "link": "https://github.com/org/repo/actions/runs/777" },
  { "name": "expired_log", "bucket": "fail", "link": "https://github.com/org/repo/actions/runs/500/job/902" },
  { "name": "over_cap", "bucket": "fail", "link": "https://github.com/org/repo/actions/runs/500/job/904" },
  { "name": "types", "bucket": "pass", "link": "https://github.com/org/repo/actions/runs/500/job/557" }
]
JSON
    printf '{"data":{"repository":{"pullRequest":{"reviewThreads":{"pageInfo":{"hasNextPage":false,"endCursor":null},"nodes":[]}}}}}\n' > "$FIX_DIR/threads.json"
    for i in $(seq 1 120); do printf 'job\tstep\tline-%03d\n' "$i"; done > "$FIX_DIR/job-555.log"
    printf 'run-777-failed-assertion: expected 1 got 2\n' > "$FIX_DIR/run-777.log"
    printf 'HTTP 410: log expired\n' > "$FIX_DIR/job-902.err"
    printf 'SHOULD_NOT_BE_FETCHED\n' > "$FIX_DIR/job-904.log"

    (cd "$CASE_DIR/cwd" && bash "$SCRIPT" "https://github.com/org/repo/pull/42" "$OUT_DIR" >"$CASE_DIR/stdout.txt" 2>"$CASE_DIR/stderr.txt")
    rc=$?
    ctx="$OUT_DIR/pr-42.md"
    ok "P3 exits 0 on red CI and a failed log fetch" "0" "$rc"
    lacks "P3 stdout stays compact (no CI log lines)" "line-120" "$CASE_DIR/stdout.txt"
    has "P3 ctx keeps the log's tail" "line-120" "$ctx"
    lacks "P3 ctx caps the log" "line-001" "$ctx"
    has "P3 ctx fetches a run-only check's log" "run-777-failed-assertion: expected 1 got 2" "$ctx"
    has "P3 ctx names a failed log fetch" "HTTP 410: log expired" "$ctx"
    lacks "P3 a check past the cap is not fetched" "run view --job 904" "$GH_LOG"
fi

# ── P5: a GraphQL failure is said, not reported as no comments ────────────────
CASE=P5
if want; then
    fresh_case
    write_base_pr
    export FIX_GRAPHQL_FAIL=1
    printf '[{"name":"ci","bucket":"pass","link":"https://github.com/org/repo/actions/runs/1/job/2"}]\n' > "$FIX_DIR/checks.json"

    (cd "$CASE_DIR/cwd" && bash "$SCRIPT" "https://github.com/org/repo/pull/42" "$OUT_DIR" >"$CASE_DIR/stdout.txt" 2>"$CASE_DIR/stderr.txt")
    rc=$?
    ok "P5 exits 0 when GraphQL fails" "0" "$rc"
    has "P5 stdout says inline comments could not be read" "could not be read" "$CASE_DIR/stdout.txt"
fi

# ── P6: Local git checkout mode + omitted out-dir CLI contract ────────────────
CASE=P6
if want; then
    fresh_case
    # Create a real throwaway bare remote whose path contains org/repo + local clone.
    remote="$CASE_DIR/org/repo.git"
    repo_dir="$CASE_DIR/repo"
    mkdir -p "$CASE_DIR/org"
    git init -q --bare "$remote"
    git init -q -b main "$repo_dir"
    git -C "$repo_dir" config user.name "Test"
    git -C "$repo_dir" config user.email "test@example.com"
    echo "base" > "$repo_dir/a.txt"
    git -C "$repo_dir" add a.txt
    git -C "$repo_dir" commit -q -m "base commit"
    git -C "$repo_dir" remote add origin "$remote"
    git -C "$repo_dir" push -q origin main
    git -C "$repo_dir" checkout -q -b feat/tidy-dispatch
    echo "change" >> "$repo_dir/a.txt"
    git -C "$repo_dir" add a.txt
    git -C "$repo_dir" commit -q -m "feat: local commit subject" -m "Detailed commit body from git."
    head_sha=$(git -C "$repo_dir" rev-parse HEAD)
    git -C "$repo_dir" push -q origin HEAD:refs/pull/42/head
    git -C "$repo_dir" fetch -q origin main

    cat > "$FIX_DIR/pr-view.json" <<JSON
{
  "number": 42,
  "title": "feat: local git test",
  "url": "https://github.com/org/repo/pull/42",
  "state": "OPEN",
  "isDraft": false,
  "mergeable": "MERGEABLE",
  "author": { "login": "alice" },
  "labels": [],
  "headRefName": "feat/tidy-dispatch",
  "headRefOid": "$head_sha",
  "baseRefName": "main",
  "additions": 1,
  "deletions": 0,
  "body": "Local git test.",
  "commits": [],
  "comments": []
}
JSON
    printf '[]\n' > "$FIX_DIR/checks.json"
    printf '{"data":{"repository":{"pullRequest":{"reviewThreads":{"pageInfo":{"hasNextPage":false,"endCursor":null},"nodes":[]}}}}}\n' > "$FIX_DIR/threads.json"

    # Omit out-dir to verify unchanged default temp-dir CLI contract.
    (cd "$repo_dir" && bash "$SCRIPT" 42 >"$CASE_DIR/stdout.txt" 2>"$CASE_DIR/stderr.txt")
    rc=$?
    ctx=$(sed -n 's/^Context file ([^)]*): //p' "$CASE_DIR/stdout.txt")
    ok "P6 exits 0 with omitted out-dir" "0" "$rc"
    has "P6 stdout uses the local merge-base" "git diff" "$CASE_DIR/stdout.txt"
    has "P6 stdout detects the worktree on the branch" "worktree on feat/tidy-dispatch" "$CASE_DIR/stdout.txt"
    ok "P6 created the default context file" "1" "$( [ -f "$ctx" ] && echo 1 || echo 0 )"
    if [ -f "$ctx" ]; then
        has "P6 ctx holds the full git commit body" "Detailed commit body from git." "$ctx"
        rm -rf "$(dirname "$ctx")"
    fi
fi

# ── Summary ───────────────────────────────────────────────────────────────────
printf '%d passed, %d failed\n' "$PASS" "$FAIL"
if [ "$FAIL" -ne 0 ]; then
    printf 'failed:%s\n' "$FAILED"
    exit 1
fi
