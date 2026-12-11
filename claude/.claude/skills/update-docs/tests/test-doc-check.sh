#!/bin/bash
# doc-check's failing checks: nothing staged, history (words, refs, dates, exemptions), code-name, --ledger, --since, broken § and sub-address leads, dead name and path, inbound, --stale.
# covers: claude/.claude/skills/update-docs/scripts/doc-check
# Never touches the caller's repository: everything runs inside its own mktemp
# directory.
set -u
SCRIPT="$(cd "$(dirname "$0")/.." && pwd)/scripts/doc-check"
T=$(mktemp -d "${TMPDIR:-/tmp}/doc-check-test.XXXXXX")
case "$T" in */doc-check-test.*) ;; *) echo "refusing: bad temp dir '$T'"; exit 1 ;; esac
trap 'rm -rf "$T"' EXIT
pass=0 fail=0
check() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL $1"; echo "$out" | sed 's/^/    /'; fi; }

cd "$T" && git init -q . && git config user.email t@t && git config user.name t
mkdir -p docs
printf '# Design\n\n## The hot path\n\nOne line.\n' > docs/design.md
git add -A && git commit -qm base

out=$("$SCRIPT" 2>&1); code=$?
check "nothing staged is refused" '[[ $code -eq 2 ]]'

printf 'See `docs/design.md` § The hot path and `docs/design.md` § Missing heading.\n\nThe path was previously slow (#4321).\n' >> docs/design.md
printf '# Notes\n\nIt is now fast (#4321).\n' > notes.md
git add -A
out=$("$SCRIPT" 2>&1); code=$?
check "growth is printed, never failed" '[[ $out == *"docs/design.md: "*"->"* && $out != *"growth: docs/design.md"* ]]'
check "history fails in a live doc, not in a non-live one" '[[ $code -eq 1 && $out == *"history: docs/design.md"*"previously"* && $out != *"history: notes.md"* ]]'
check "broken § fails, only for the missing heading" '[[ $(grep -c "broken-§" <<<"$out") -eq 1 && $out == *"broken-§"*"Missing heading"* ]]'

git reset -q && git checkout -q -- docs/design.md && rm -f notes.md
mkdir -p src .agents/skills/x && printf 'export const liveName = 1;\nexport function oldHelper() {}\n' > src/a.ts
printf '# Notes\n\n## Kept\n\n## Doomed\n' > docs/notes.md
printf '// see docs/notes.md § Doomed\n' > src/b.ts
printf '# Skill\n\nSee `docs/notes.md` § Doomed.\n' > .agents/skills/x/SKILL.md
git add -A && git commit -qm code
printf 'Uses `liveName`, `goneName` and `src/a.ts`, `src/missing.ts`.\n' >> docs/design.md
git add -A
out=$("$SCRIPT" 2>&1); code=$?
check "code-name fails for a code name new to the doc" '[[ $code -eq 1 && $out == *"code-name: docs/design.md"*"liveName"* ]]'
check "dead-name fails for an identifier nowhere in code" '[[ $code -eq 1 && $out == *"dead-name"*"goneName"* && $out != *"dead-name"*"liveName"* ]]'
check "dead-path fails for a missing file" '[[ $out == *"dead-path"*"src/missing.ts"* && $out != *"dead-path"*"src/a.ts"* ]]'
git reset -q && git checkout -q -- docs/design.md
printf 'Holds `liveName` steady.\n' >> docs/design.md && git commit -qam named
sed -i.bak 's/Holds `liveName` steady\./Keeps `liveName` steady./' docs/design.md && rm docs/design.md.bak && git add -A
out=$("$SCRIPT" 2>&1); code=$?
check "a name the replaced line already held is not code-name" '[[ $out != *"code-name"* ]]'
git reset -q && git checkout -q -- docs/design.md
printf '# Ledger\n\n- A guard bought by #4321.\n' > docs/ledger.md && git add -A
out=$("$SCRIPT" --ledger docs/ledger.md 2>&1); code=$?
check "--ledger exempts a ledger's record citations from history" '[[ $out != *"history: docs/ledger.md"* && $out == *"pr-or-date: docs/ledger.md"* ]]'
out=$("$SCRIPT" 2>&1); code=$?
check "without --ledger the same citation fails" '[[ $code -eq 1 && $out == *"history: docs/ledger.md"* ]]'
git reset -q && rm -f docs/ledger.md
printf '\nA row no longer matches once edited; the fused top ten is used to rank.\n\n- Merged, #4321.\n' >> docs/design.md && git add -A
out=$("$SCRIPT" 2>&1); code=$?
check "runtime wording and a capitalised sequence line are not history" '[[ $out != *"history: docs/design.md"* ]]'
git reset -q && git checkout -q -- docs/design.md
printf '# Notes\n\n## Kept\n' > docs/notes.md && git add -A
out=$("$SCRIPT" 2>&1); code=$?
check "inbound fails when code or a skill cites a removed heading" '[[ $code -eq 1 && $out == *"inbound"*"Doomed"*"src/b.ts"* && $out == *"inbound"*".agents/skills/x/SKILL.md"* ]]'
git reset -q && git checkout -q -- docs/notes.md

git branch -q base && printf 'Calls `oldHelper` here.\n' >> docs/design.md && git commit -qam doc
printf 'export const liveName = 1;\n' > src/a.ts && git commit -qam drop
out=$("$SCRIPT" --stale --base base 2>&1)
check "--stale lists a doc line naming a removed identifier" '[[ $out == *"docs/design.md:"*"oldHelper"* ]]'
# Staged now: a plain edit, so only the line committed on the branch above can fail.
sed -i.bak 's/One line\./One row./' docs/design.md && rm docs/design.md.bak && git add -A
out=$("$SCRIPT" --since base 2>&1); code=$?
check "--since checks lines committed earlier on the branch" '[[ $code -eq 1 && $out == *"code-name: docs/design.md"*"oldHelper"* ]]'
out=$("$SCRIPT" 2>&1); code=$?
check "without --since only the staged edit is checked" '[[ $code -eq 0 ]]'

# A second repository for the rules that need a clean history.
cd "$T" && mkdir r2 && cd r2 && git init -q . && git config user.email t@t && git config user.name t
mkdir -p docs src && printf '# Guide\n\n## Callers\n\n**Loopy on the service.** It asks.\n' > docs/guide.md
printf 'export const keptName = 1;\n' > src/k.ts && git add -A && git commit -qm base && git branch -q base
printf '\nShipped since 2026-01-04 (2026-01-05).\n' >> docs/guide.md && git add -A
out=$("$SCRIPT" 2>&1); code=$?
check "a dated event fails as history" '[[ $code -eq 1 && $out == *"history: docs/guide.md"*"since 2026-"* ]]'
git reset -q && git checkout -q -- docs/guide.md
printf '\n**Closing read owed** (#77) — ready when: it serves. Read: one run.\n' >> docs/guide.md && git add -A
out=$("$SCRIPT" 2>&1); code=$?
check "an owed-read marker is not history" '[[ $out != *"history: docs/guide.md"* ]]'
git reset -q && git checkout -q -- docs/guide.md
printf '\nHolds `keptName`.\n' >> docs/guide.md && git add -A
out=$("$SCRIPT" --allow keptName 2>&1); code=$?
check "--allow does not quiet code-name" '[[ $code -eq 1 && $out == *"code-name: docs/guide.md"*"keptName"* ]]'
git reset -q && git checkout -q -- docs/guide.md
printf '\nSee `docs/guide.md` § Callers, *Loopy on the service*, and `docs/guide.md` § Callers, *Gone lead*.\n' >> docs/guide.md && git add -A
out=$("$SCRIPT" 2>&1); code=$?
check "a sub-address resolves only while its bold lead stands" '[[ $code -eq 1 && $(grep -c "broken-§" <<<"$out") -eq 1 && $out == *"broken-§"*"Gone lead"* ]]'
git reset -q && git checkout -q -- docs/guide.md
printf '\nIt was previously slow.\n' >> docs/guide.md && git commit -qam "doc on the branch"
printf 'export const other = 2;\n' > src/o.ts && git add -A
out=$("$SCRIPT" --since base 2>&1); code=$?
check "--since checks a doc committed on the branch and not staged again" '[[ $code -eq 1 && $out == *"history: docs/guide.md"*"previously"* ]]'

echo "PASS $pass  FAIL $fail"
[[ $fail -eq 0 ]]
