#!/usr/bin/env bash
# test-pr-context.sh: scripts/pr-context.sh's contract. Compact digest on
# stdout; full description, commits, files, inline review threads (with file,
# line, author, resolved state), top-level PR comments, and capped failing CI
# log tails in <out-dir>/pr-<N>.md; unchanged CLI contract.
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
lacks() {  # lacks <name> <needle> <file>
    if ! grep -Fq -- "$2" "$3"; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    unexpected: %s\n    in:         %s\n' "$1" "$2" "$3"; fi
}
want() { [ ${#ONLY[@]} -eq 0 ] && return 0; case " ${ONLY[*]} " in *" $CASE "*) return 0;; esac; return 1; }
ONLY=("$@")

# Build a clean PATH holding stub gh plus system tools + jq/git/perl, never real gh.
JQ_BIN=$(command -v jq)
GIT_BIN=$(command -v git)
PERL_BIN=$(command -v perl)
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
        if [ -f "$FIX_DIR/checks.err" ]; then
          cat "$FIX_DIR/checks.err" >&2
        fi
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
    unset PR_CONTEXT_MAX_CI_LOGS PR_CONTEXT_CI_LOG_LINES PR_CONTEXT_CI_LOG_BYTES
    unset PR_CONTEXT_MAX_THREAD_COMMENT_CHARS PR_CONTEXT_MAX_COMMENT_CHARS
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
  "body": "<!-- hidden template note -->\nShortizes dispatch.",
  "commits": [
    { "oid": "1111111111111111111111111111111111111111", "messageHeadline": "feat: tidy route dispatch", "messageBody": "Body line." }
  ],
  "comments": [
    {
      "author": { "login": "bob" },
      "createdAt": "2026-12-01T10:00:00Z",
      "body": "<!-- bot-meta -->Top-level note about rollout.",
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
                  { "author": { "login": "coderabbitai" }, "createdAt": "2026-12-01T11:00:00Z", "body": "<!-- cr:meta -->Guard misses empty token." },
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
    has "P1 stdout has PR summary" "PR #42  feat: tidy route dispatch" "$CASE_DIR/stdout.txt"
    has "P1 stdout has author counts and unresolved count" "Comments: inline by coderabbitai 2, alice 1 (1 unresolved of 2 threads); 2 on the PR" "$CASE_DIR/stdout.txt"
    has "P1 stdout names threads and comments in context file" "Context file (description, commits, files, review threads, PR comments): $ctx" "$CASE_DIR/stdout.txt"
    lacks "P1 stdout stays compact (no thread body)" "Guard misses empty token." "$CASE_DIR/stdout.txt"
    lacks "P1 stdout stays compact (no PR comment body)" "Top-level note about rollout." "$CASE_DIR/stdout.txt"
    lacks "P1 stdout has no failing CI line when green" "Failing CI log tails" "$CASE_DIR/stdout.txt"
    has "P1 ctx has thread counts header" "## Review threads (2 total, 1 unresolved)" "$ctx"
    has "P1 ctx has unresolved thread location" '### Thread 1 · `src/a.ts:15` · unresolved' "$ctx"
    has "P1 ctx has resolved outdated originalLine" '### Thread 2 · `src/b.ts:88` · resolved, outdated' "$ctx"
    has "P1 ctx has reviewer body without html comments" "Guard misses empty token." "$ctx"
    lacks "P1 ctx strips html comments in threads" "<!-- cr:meta -->" "$ctx"
    has "P1 ctx has reply author and body" "**@alice** (2026-12-01T11:05:00Z):" "$ctx"
    has "P1 ctx has top-level PR comment header" "### Comment 1 · **@bob** (2026-12-01T10:00:00Z)" "$ctx"
    has "P1 ctx has top-level PR comment" "Top-level note about rollout." "$ctx"
    has "P1 ctx summarizes minimized comment" "_(minimized: OUTDATED)_" "$ctx"
    lacks "P1 ctx omits minimized comment body" "SECRET_MINIMIZED_NOISE_DO_NOT_DUMP" "$ctx"
    lacks "P1 ctx has no failing CI section when green" "## Failing CI logs" "$ctx"
    lacks "P1 green CI makes no gh run view call" "run view" "$GH_LOG"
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

# ── P3: Red CI logs (job, dup job, run-only, external, ANSI strip, line cap) ──
CASE=P3
if want; then
    fresh_case
    write_base_pr
    export FIX_CHECKS_RC=1
    cat > "$FIX_DIR/checks.json" <<'JSON'
[
  { "name": "unit_tests", "bucket": "fail", "link": "https://github.com/org/repo/actions/runs/500/job/555" },
  { "name": "unit_tests (dup)", "bucket": "fail", "link": "https://github.com/org/repo/actions/runs/500/job/555" },
  { "name": "run_only_check", "bucket": "fail", "link": "https://github.com/org/repo/actions/runs/777" },
  { "name": "AWS CodeBuild", "bucket": "fail", "link": "https://eu-central-1.console.aws.amazon.com/codebuild/builds/abc" },
  { "name": "lint", "bucket": "pending", "link": "https://github.com/org/repo/actions/runs/500/job/556" },
  { "name": "types", "bucket": "pass", "link": "https://github.com/org/repo/actions/runs/500/job/557" }
]
JSON
    printf '{"data":{"repository":{"pullRequest":{"reviewThreads":{"pageInfo":{"hasNextPage":false,"endCursor":null},"nodes":[]}}}}}\n' > "$FIX_DIR/threads.json"
    # 120-line log with both raw ANSI escapes and gh's literal "^[[" escapes + BOM.
    perl -e 'for my $i (1..120) { my $p = $i == 1 ? "\xef\xbb\xbf" : ""; my $e = ($i % 2) ? "\x1b[31;1m" : "^[[36;1m"; my $r = ($i % 2) ? "\x1b[0m" : "^[[0m"; printf "job\tstep\t%s%sline-%03d%s\r\n", $p, $e, $i, $r }' > "$FIX_DIR/job-555.log"
    printf 'run-777-failed-assertion: expected 1 got 2\n' > "$FIX_DIR/run-777.log"

    (cd "$CASE_DIR/cwd" && bash "$SCRIPT" "https://github.com/org/repo/pull/42" "$OUT_DIR" >"$CASE_DIR/stdout.txt" 2>"$CASE_DIR/stderr.txt")
    rc=$?
    ctx="$OUT_DIR/pr-42.md"
    ok "P3 exits 0 on red CI" "0" "$rc"
    has "P3 stdout names failing CI log tails in ctx" "Failing CI log tails: in the context file" "$CASE_DIR/stdout.txt"
    has "P3 stdout context note mentions failing CI logs" "failing CI logs): $ctx" "$CASE_DIR/stdout.txt"
    lacks "P3 stdout stays compact (no CI log lines)" "line-120" "$CASE_DIR/stdout.txt"
    has "P3 ctx has failing CI section" "## Failing CI logs (4 failing checks)" "$ctx"
    has "P3 ctx notes default 80-of-120 cap" "_(showing last 80 of 120 lines; cap: 80 lines / 8192 bytes)_" "$ctx"
    lacks "P3 ctx trims early lines" "line-001" "$ctx"
    lacks "P3 ctx trims line-040" "line-040" "$ctx"
    has "P3 ctx keeps line-041" "line-041" "$ctx"
    has "P3 ctx keeps tail line-120" "line-120" "$ctx"
    lacks "P3 ctx strips raw ANSI escapes" $'\x1b[' "$ctx"
    lacks "P3 ctx strips gh caret ANSI escapes" '^[[' "$ctx"
    has "P3 ctx deduplicates same job log" "_(same Actions log already included above)_" "$ctx"
    ok "P3 fetches job 555 exactly once" "1" "$(grep -c 'run view --job 555' "$GH_LOG")"
    has "P3 fetches run-only check log" "run-777-failed-assertion: expected 1 got 2" "$ctx"
    has "P3 marks external non-Actions check" "_(not a GitHub Actions job; see link above)_" "$ctx"
fi

# ── P4: CI byte cap, max-checks cap, and gh run view error/empty handling ─────
CASE=P4
if want; then
    fresh_case
    write_base_pr
    export FIX_CHECKS_RC=1
    export PR_CONTEXT_CI_LOG_BYTES=90
    export PR_CONTEXT_MAX_CI_LOGS=3
    cat > "$FIX_DIR/checks.json" <<'JSON'
[
  { "name": "huge_log", "bucket": "fail", "link": "https://github.com/org/repo/actions/runs/900/job/901" },
  { "name": "expired_log", "bucket": "fail", "link": "https://github.com/org/repo/actions/runs/900/job/902" },
  { "name": "empty_log", "bucket": "fail", "link": "https://github.com/org/repo/actions/runs/900/job/903" },
  { "name": "fourth_over_cap", "bucket": "fail", "link": "https://github.com/org/repo/actions/runs/900/job/904" }
]
JSON
    printf '{"data":{"repository":{"pullRequest":{"reviewThreads":{"pageInfo":{"hasNextPage":false,"endCursor":null},"nodes":[]}}}}}\n' > "$FIX_DIR/threads.json"
    printf 'HEAD_TOO_BIG_12345678901234567890123456789012345678901234567890\nMIDDLE_DROP_1234567890123456789012345678901234567890\nTAIL_KEPT_LINE\n' > "$FIX_DIR/job-901.log"
    printf 'HTTP 410: log expired\n' > "$FIX_DIR/job-902.err"
    : > "$FIX_DIR/job-903.log"
    printf 'SHOULD_NOT_BE_FETCHED\n' > "$FIX_DIR/job-904.log"

    (cd "$CASE_DIR/cwd" && bash "$SCRIPT" "https://github.com/org/repo/pull/42" "$OUT_DIR" >"$CASE_DIR/stdout.txt" 2>"$CASE_DIR/stderr.txt")
    rc=$?
    ctx="$OUT_DIR/pr-42.md"
    ok "P4 exits 0 despite failed log fetch" "0" "$rc"
    has "P4 keeps tail under byte cap" "TAIL_KEPT_LINE" "$ctx"
    lacks "P4 drops head over byte cap" "HEAD_TOO_BIG" "$ctx"
    has "P4 records failed log error" "_(failed to read log: HTTP 410: log expired)_" "$ctx"
    has "P4 records empty log honestly" "_(no failed-step log returned)_" "$ctx"
    has "P4 enforces max failing checks cap" "_... 1 more failing checks not fetched (cap: 3)._" "$ctx"
    lacks "P4 never fetches check past cap" "run view --job 904" "$GH_LOG"
fi

# ── P5: Comment char cap, GraphQL failure fallback, and empty comments ────────
CASE=P5
if want; then
    fresh_case
    write_base_pr
    export PR_CONTEXT_MAX_COMMENT_CHARS=20
    export FIX_GRAPHQL_FAIL=1
    printf '[{"name":"ci","bucket":"pass","link":"https://github.com/org/repo/actions/runs/1/job/2"}]\n' > "$FIX_DIR/checks.json"

    (cd "$CASE_DIR/cwd" && bash "$SCRIPT" "https://github.com/org/repo/pull/42" "$OUT_DIR" >"$CASE_DIR/stdout.txt" 2>"$CASE_DIR/stderr.txt")
    rc=$?
    ctx="$OUT_DIR/pr-42.md"
    ok "P5 exits 0 when GraphQL fails" "0" "$rc"
    has "P5 stdout reports unreadable inline comments" "Comments: inline comments could not be read; 2 on the PR" "$CASE_DIR/stdout.txt"
    has "P5 ctx notes unreadable review threads" "_(review threads could not be read)_" "$ctx"
    has "P5 ctx truncates oversize PR comment" "... (truncated; 29 chars total)" "$ctx"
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
    has "P6 stdout uses local git merge-base" "diff: git diff " "$CASE_DIR/stdout.txt"
    has "P6 stdout detects worktree on branch" "worktree on feat/tidy-dispatch:" "$CASE_DIR/stdout.txt"
    has "P6 stdout reports no inline and 0 PR comments" "Comments: none inline; 0 on the PR" "$CASE_DIR/stdout.txt"
    ok "P6 created default context file" "1" "$( [ -f "$ctx" ] && echo 1 || echo 0 )"
    if [ -f "$ctx" ]; then
        has "P6 ctx holds full git commit body" "Detailed commit body from git." "$ctx"
        has "P6 ctx marks empty review threads" "## Review threads (0 total, 0 unresolved)" "$ctx"
        has "P6 ctx marks empty PR comments" "## PR comments (0)" "$ctx"
        rm -rf "$(dirname "$ctx")"
    fi
fi

# ── Summary ───────────────────────────────────────────────────────────────────
printf '%d passed, %d failed\n' "$PASS" "$FAIL"
if [ "$FAIL" -ne 0 ]; then
    printf 'failed:%s\n' "$FAILED"
    exit 1
fi
