# LESSONS — receipts behind the personalized obelisk skill

What the skill is for and what a change must keep: the Obelisk entry in
[skill-customizations.md](../../../../docs/skill-customizations.md#obelisk).

> Update when: an upstream upgrade is folded in (re-check every item against
> the new version), or a new friction shows up in practice. Worth re-running
> the measurement after a month of new usage to see if the fixes held.

Distilled 2026-08-07 by querying obelisk about its own usage. Corpus at
measurement time: 877 indexed sessions (574 Claude, 303 Codex) across 261
projects; 157 `obelisk --*` CLI invocations in ~27 sessions across 12+
projects; 11 failed invocations. Method: `--query` scripts over
`tool_calls`/`tool_results` joined to `messages`/`sessions` (mode breakdown,
error harvest, per-session command arcs, helper-name frequency counts,
reference-Read counts), run from session `deae884d-72da-4daf-84bb-0ed47843918c`
(wiki, 2026-08-07).

## Friction catalog → fix

| # | Friction | Evidence | Fix in SKILL.md |
|---|----------|----------|-----------------|
| 1 | Column-name guessing is the dominant error: `tc.tool_name`, `tc.input`, `tr.tool_call_id` guessed instead of `tc.name`, `tc.input_json`, `tr.tool_use_id` | 7 of 11 all-time errors; e.g. sessions `df13c41e` (twice, 2026-08-06), `876ea721`, `b2bd7cf8`, `4a799ee7` (twice), `fa37c3ad`. Upstream `schema.md` was Read only 4× against 95 `sql()` uses — the reference tax goes unpaid until an error forces it | Hot schema inlined (pragma-verified), traps named, pragma probe as the doubt-resolver |
| 2 | Read-only guard keyword-scans SQL: scalar `replace()` rejected as write-like | This session, first query attempt; undocumented in upstream `pitfalls.md` | Query rule: trim with `substr()` |
| 3 | Unbudgeted output: stored text capped at 10k, results hitting exactly 10 000 chars repeatedly, requery churn | 39/159 `--query` and 10/10 `--search` calls defensively piped `\| head`; heavy arcs show consecutive 10k results | Budget rule (240-char snippets, LIMIT ≤ 20, <10k JSON); `--search` demoted to existence checks |
| 4 | Serial single-facet probe thrash | Worst arc: 12 rounds/3 min in `df13c41e` (q1.mjs…q12.mjs); best arc batched facets into `const out = {}` scripts (`e7126f06`) | Round 2 = one batched multi-facet script |
| 5 | Reference tax: ~700-line `query-patterns.md` re-Read every broad-synthesis session | 9 Reads across 9 sessions; 15 reference Reads total | The two patterns that get used (orient+sweep, batched detail) are inlined; references become escalation-only |
| 6 | ~~Permission prompts from the heredoc habit: `cat <<EOF` + pipes fall outside `Bash(obelisk:*)`~~ **RETIRED 2026-08-24** — the premise was wrong: the user runs Claude Code in bypass-all-permissions and wants every skill able to run any command, so a prompt was never a real cost. The 85 "manual approvals" were never paid | ~~Workflow mandates Write tool + bare `obelisk --query`~~ Superseded: `allowed-tools` dropped from the frontmatter, workflow is one heredoc+run Bash call per round |
| 7 | Memory layer dormant: recall queried but nothing ever written | 1 memory ever (a video-download preference), 0 `--attune` runs, `memories(` in only 8 scripts | Round 3 persist step: offer with drafted summary inline |
| 8 | Project-path mangling inconsistent across versions | Same worktree appears as `-dev--worktrees-` and `-dev-.worktrees-` in different rows | Query rule: fragment `LIKE '%name%'` only |
| 9 | Host-agnostic bulk irrelevant to this machine: Pi/Kimi visibility machinery, recap intent | 0 Pi/Kimi sessions indexed; recap never genuinely invoked (only skill-text echoes; 0 `<command-args>` recap hits) | Dropped from the skill body; recap kept as a one-line reference route; Codex kept as a small rare-branch section (user request, 2026-08-07 — Claude remains primary) |

Post-distillation addendum (2026-08-07, same session): first real `--attune`
registration succeeded, but the recall round-trip showed memory FTS does no
stemming — `memories({ query: '…personalization…' })` returned `[]` against a
summary saying "Personalized"; literal terms matched. Rule added to the
SKILL.md recall bullet.

Non-findings worth remembering: the two user rejections of obelisk tool calls
(sessions `bd276406`, `f96783f7`) were prompt-editing interrupts — the user
resent the same request seconds later — not dissatisfaction with the skill.
Helper usage ranking (in-script): `sql` 95, `search` 31, `sessions` 16,
`overview` 10, `thread` 9, `memories` 8, everything else ≤ 4 — the skill's
emphasis follows this distribution.

## 2026-08-24 upstream refresh (pin `7c1b478` -> `3226391`, CLI 0.2.2 -> 0.2.5)

Upstream moved: the skill doc is now published from its own docs-only repo
`tommy0103/obelisk-skill` (built from `tommy0103/obelisk@c70c311`), and
`obelisk install` shells out to `npx skills add tommy0103/obelisk-skill`, which
writes straight into `~/.claude/skills/obelisk` -- it would overwrite the
personalized SKILL.md. Warning recorded in `.upstream/PINNED.txt`.

Re-measured from session `58f98cab-01b7-4552-8474-fb3cff1accdd` (wiki,
2026-08-24), this session excluded from its own numbers. Corpus: 1273 sessions
(824 Claude, 446 Codex, 3 Pi -- Pi is no longer zero, Kimi still is) across 387
projects. Since the 2026-08-07 personalization: 116 `obelisk --*` calls in 17
sessions.

Did the fixes hold?

| # | Verdict | Evidence since 2026-08-07 |
|---|---------|---------------------------|
| 1 schema guessing | **held** | 2 errors in 116 calls (1.7%), down from 11 in 157 (7%). Hot schema re-verified against 0.2.5; only `summaries` drifted, gaining `visibility, input_tokens, output_tokens` |
| 3 budget / 4 batching / 5 reference tax / 8 path mangling | **held** | no recurrence in the error set |
| 6 heredoc permission tax | **withdrawn** | Not a partial win -- an invalid lesson. Measured 39/116 (34%) still using heredoc, then the user corrected the premise: bypass-all-permissions is the standing mode, and skills are meant to run anything. Heredoc is now the *recommended* form, since write-then-run in one Bash call costs one tool round instead of two |
| 7 memory persist | **did not take** | still 2 live memories, and the newer one is this skill's own registration. Zero organic writes in 17 days. The round-3 offer is not firing; next iteration should make it unconditional on a durable conclusion rather than a judgement call |
| 9 host-agnostic bulk | **held, narrowing** | 3 Pi sessions now exist, so "0 Pi rows" is no longer literally true; still far below the threshold where Pi machinery earns body space |

New frictions found in this refresh:

| # | Friction | Evidence | Fix in SKILL.md |
|---|----------|----------|-----------------|
| 10 | Own live session pollutes results. 0.2.5 refreshes the index before every query, so the running conversation competes with real history as evidence | Round-1 sweeps in this session returned this session as the top 3 hits | "Your own session is in the index" block: derive the session id deterministically from the scratchpad UUID, drop self-hits, never cite them back |
| 11 | Upstream's invocation-nonce recipe does not work under our workflow. The nonce is the query file path as typed, and resolution needs that path already indexed -- a first-use path resolved 1 of 4 times here, a reused one 4 of 4. Upstream's "unique directory per query" therefore misses on nearly every Claude Code query, which is one-shot by construction | Probes `obq-verify-20260824-{a1,a2,a3,b1}`; `is_invoking` and `overview().current.session_id` both populate correctly once resolution succeeds | Query path is per-session and reused across rounds (`/tmp/obq-<session-id>.mjs`) instead of upstream's per-query `mktemp` dir. This rests on the resolution measurement alone -- the permission argument that originally co-justified it was withdrawn the same day (#6) and the recipe is unchanged without it |
| 12 | The old fixed `/tmp/q.mjs` is entrenched and now actively harmful: weeks of reuse put it outside the nonce recency window, so identity never resolves | 33/116 calls since 2026-08-07 still write `/tmp/q.mjs` | Superseded by the per-session path above |
| 13 | FTS ANDs every term, so a verbose topic string silently returns zero and reads like "no history exists". Round 1's own example encouraged long topic strings | Wiki-scoped sweep this session: 1 term 30 hits, 2 terms 26, 3 terms 9, 4 terms 0 | Query rule: two or three high-signal terms, widen with `OR`, read an empty round 1 as over-constrained first |
| 14 | Upstream's new sandbox rule is worth keeping: a permission failure on `~/.obelisk` invites falling back to direct SQLite/JSONL reads, which silently answers from a stale index | Upstream `SKILL.md` "Fresh Index and Sandbox Permissions"; no local occurrence yet | Query rule: rerun unsandboxed, never route around a failed `obelisk` call |

Also folded in, low-stakes: `subagents()` gained `after`/`before` (overlap
bounds, not start times); `--attune` neither refreshes nor reads the index, so
it works while the desktop app owns index writes, but needs an index that
already exists.

## Provenance

- Upstream: `tommy0103/obelisk-skill` `skills/obelisk/` @ `3226391`
  (2026-08-24), pinned byte-identical in `.upstream/` and copied verbatim to
  `references/`. Previous pin: `tommy0103/obelisk` `skill-doc/` @ `7c1b478`
  (2026-08-04).
- CLI: `@obelisk-apps/cli` 0.2.5 at pin time, pnpm global only (upgraded from
  0.2.2 on 2026-08-24; historical errors span 0.2.0–0.2.2). A second copy
  installed under npm/nvm that day was removed rather than kept in sync — see
  `.upstream/PINNED.txt` for that and the stale-`latest` cache trap.
- Hot schema re-captured from `pragma_table_info` on 2026-08-24 against 0.2.5 —
  re-capture after every CLI upgrade.

## 2026-08-24 addendum: the permission premise was wrong

Friction #6 was the second-biggest driver of the 2026-08-07 personalization and
it was built on a false assumption. The user runs Claude Code in
bypass-all-permissions as the standing mode and holds that any skill should be
able to run any command, so the 85 heredoc calls counted as "manual approvals"
cost nothing at all. Two consequences:

- `allowed-tools` is gone from the frontmatter. Do not reintroduce a tool
  allowlist here to make some workflow rule enforceable; if a rule needs an
  allowlist to survive, it is not carrying its own weight.
- Heredoc went from banned to recommended: `cat > $Q <<'EOF' … EOF; obelisk
  --query $Q` is one Bash call, where Write-then-run was two tool rounds. The
  quoted delimiter matters — unquoted `<<EOF` lets the shell eat `$` and
  backticks in the JS.

What survived the withdrawal, and why: the budget rule (#3) never depended on
permissions — `| head` shreds JSON into unparseable output, which is a
correctness cost, not an approval cost. The per-session query path (#11) rests
on the nonce-resolution measurement alone. Worth remembering as a general
pattern: a rule justified by two independent arguments should be re-derived
when one is withdrawn, not assumed safe because the other remains.

## 2026-08-29 — usage-analysis passes (session `2c06f903`, dotfiles)

Read from four earlier passes that mined one tool's usage (`d1a2fe7d` envoy,
`54711f30`/`e96abdd5` triage toolkit, `b5f5e59f` handoff-sweep) plus this
session's own rounds:

| Friction | Evidence | Fix |
|---|---|---|
| `?` positional params fail: `Unknown named parameter '0'` — and the skill recommended them | this session's first query; `d1a2fe7d` first query, retried with `${self}` inlined | Query rule now names the working form (`:x` + object), verified against 0.2.5 |
| Continuation summaries and Codex briefs match `role='user'` and pollute a "user corrections" facet | this session's user-voice facet: 4 of the top 4 hits were `/review` briefs or `This session is being continued…` | Query rule names both exclusions |
| Every usage pass rebuilt the same tally (calls / distinct sessions per subcommand, error class, re-roll, workaround-with-preceding-question) from scratch | 8 scripts in `d1a2fe7d`, 13 in `54711f30`, 4 in `e96abdd5` | Facet script inlined once in `improve-tool/MINE.md`; the skill points at it |


## 2026-08-29 upstream refresh (pin `3226391` -> `109b8b1`, CLI 0.2.5 -> 0.2.5)

Upstream's only change since the last pin is a new `deepseek` source (DeepSeek
Harness: `source='deepseek'`, `deepseek:`-prefixed ids, subagent logs folded
into the parent as sidechain messages) in `SKILL.md`, `api-reference.md` and
`schema.md`. `@obelisk-apps/cli` is still 0.2.5 on npm and its dist has zero
`deepseek` hits, so the docs describe a runtime that is not released yet.
Nothing in the hot schema moved (same CLI), so it was not re-verified.

Every prior LESSONS item re-checked: none touches source enumeration; #9 is
the only one affected and it widens trivially (DeepSeek joins Kimi in the
"not on this machine" list in the body's Escalation references). Pristine copy
replaced under `.upstream/` and `references/`; body otherwise untouched.

## 2026-09-09 — invocation identity review (pin 109b8b1 → 2869861)

**Keep the Claude-focused query workflow; adopt upstream changes only where
the installed runtime supports them.** The owner reaffirmed the personalized
examples and friction fixes. Upstream changes only SKILL.md: search nonces
must be literal, and query identity can fall back to script content.

The installed package is still 0.2.5. Its `dist/core/src/core.js`
`executeQuery` passes only `invocation.invocationNonce` to
`resolveInvokingSessionIdWithWait`; script content goes to the query sandbox,
not the identity resolver. The CLI passes the expanded argv path as that
nonce. The upstream fallback is therefore deferred until a runtime upgrade
implements it; reading the new docs is not evidence the feature is installed.

The installed `resolveInvokingSessionId` function was exercised unchanged
against an in-memory SQLite fixture, with no live index or session access:

- A literal search nonce in the indexed tool record resolves its session.
- A shell-generated nonce whose expanded value is absent returns null.
- A tool record with script content and only `$Q` does not resolve the path.
- Adding the literal `Q=/tmp/…` assignment resolves the session.

Adopted: a literal search-nonce example and an explanation of why the query
path assignment must appear in the tool record. Qualified: the body's claim
that round one always returns null; an already indexed literal path resolves.
Retained: per-session path reuse, explicit self-exclusion, quoted heredocs,
and bounded/batched query examples. These fixtures check resolver semantics,
not Claude transcript timing; friction #11's live measurements remain evidence
for path reuse, and #12's warning against a shared fixed path still applies.

Every earlier lesson was checked against the upstream delta. #11–12 are the
identity seam reviewed above. #1–10 and #13–14, the permission-premise correction,
and the usage-analysis addendum concern schema, budgets, query behavior,
source scope, permissions, or evidence selection; none is changed by this
nonce-only delta. References are byte-identical to the previous pin. No CLI
upgrade or live schema remeasurement was needed or performed.

## 2026-09-15 — correlation guidance (pin 2869861 → b164d90)

Upstream changes two behaviors: scope topic correlations to the same sessions,
and document OMP as a source with inactive branches. Adopted the correlation
rule; OMP stays in the pristine references, outside the Claude-focused body.
The installed 0.2.5 provider registry contains Claude, Codex, Kimi, and Pi only.
Replaced the body's old corpus-count claim with this runtime boundary.

An in-memory SQLite fixture used the installed schema and unchanged
`createQueryApi`: X selected one session; searching Y with `{ sessionId }`
returned its visible message and excluded an unrelated session, meta input,
and an inactive branch. A separate probe confirmed that `search` ignores
`{ sessions: [...] }` in 0.2.5, so the body prescribes one bounded search per
candidate in a single script and stops on an empty candidate set. All six
hot-schema column sets matched `pragma_table_info` on the installed schema.
This verifies query semantics, not live indexing or transcript timing.

Every prior lesson was reviewed. #3–5's budgets, batching, and inline examples
remain; #7's persistence workflow is unchanged; #9's host scope stays narrow.
#10–12's self-exclusion and per-session literal nonce remain, and core.js still
passes only invocationNonce to identity resolution. #1–2, #8, #13–14, the
withdrawn permission premise, and the usage-analysis addendum are unaffected
by this delta. No CLI upgrade or live schema/usage remeasurement was performed.

## 2026-09-15 — engine upgrade (0.2.5 → 0.2.6-rc.0)

The owner made engine upgrades part of upstream-skill maintenance. The skill
pin remains b164d90; npm's latest engine is 0.2.6-rc.0. Installed that exact
version with pnpm, keeping one installation. Skill hashes cannot establish
engine currency; the shared maintenance guide and pin carry this requirement.

Verified the installed `createQueryApi` against an in-memory database using
its packaged schema, plus a CLI `--query` against a temporary HOME:

- All six hot-schema column sets match the skill; a fresh index initializes
  and answers a schema/count query.
- Scalar `replace()` and literals such as `'update-docs'` succeed. The engine
  classifies database effects rather than scanning keywords. Retired friction
  #2 and the SQL-literal workaround from the usage-analysis addendum.
- Writes and multiple statements are rejected; named parameters work, while
  positional arrays still fail. Retained the named-parameter example.
- Session-scoped search excludes unrelated sessions, meta input, and inactive
  rows; `search` still ignores `sessions: [...]`.
- The memory language guard rejects CJK queries. Literal invocation nonces
  resolve in the fixture; absent nonces return null. Source inspection confirms
  executeQuery still passes only invocationNonce to identity resolution.
- The provider registry includes DeepSeek but not OMP. Updated that boundary
  without expanding the Claude-focused workflow.

Lessons #1, #3–5, #7–8, and #10–14 retain their schema, budgeting, batching,
persistence, path, self-exclusion, query, and fresh-index purposes; #6 remains
withdrawn. #9's narrow host scope stays deliberate. Runtime probes establish
mechanics, not new usage measurements or live transcript timing; the per-session
path and explicit self-exclusion remain. No live index rebuild was performed.

## 2026-09-24 — skill delta b164d90 → 3e045af (deferred)

Upstream added ZCode and GitHub Copilot to the provider list and `source`
values, and documented a `RangeError` for negative helper limits. The
engine is unchanged: npm's latest and rc tags remain 0.2.6-rc.0. Its
`dist/core/src/providers/` registers claude, codex, deepseek, kimi, and pi;
nothing in the package mentions zcode or copilot, and `query.js` has no
negative-limit check. The delta therefore describes an unreleased runtime.

Deferred every hunk. Host coverage stays Claude-focused (#9), and the escalation
section's "features ahead of the installed CLI" boundary already covers the
refreshed references. Refreshed `.upstream/` and `references/` to the new
pristine copy and advanced the pin. No engine change, so the 2026-09-15 schema
and helper probes still stand; none were rerun.

## 2026-10-06 — both machines through one wrapper (session `38499815`, dotfiles)

The laptop and the mini each index their own sessions, and the skill asked
only the machine it ran on. `scripts/obq` now runs one script on both and
returns one object keyed by machine. Pin and engine are unchanged (3e045af,
0.2.6-rc.0 on both machines).

Corpus at measurement: mac 2,775 sessions (1,722 Claude, 1,048 Codex, 4 Pi)
and 21 memories; mini 201 sessions since 2026-09-22 and no memories; 3 session
ids on both.

**Why ask both at query time, not mirror transcripts.** The engine takes one
root per provider and keys everything off `$HOME`, so a second corpus means a
second index under a second HOME plus a transport for about 6 GB that `twin`
refuses to carry (`~/.claude`, `~/.codex`), stale between syncs and at rest on
the mini. Asking live needs the other machine awake; the owner's ruling
(2026-10-06) is that an unreachable machine is a warning and the answer is
built from what was reached.

Spikes before the build, each claim with the output that decided it:

| # | Claim | Actual | Verdict |
|---|---|---|---|
| 1 | A script piped over ssh runs under plain `obelisk --query` on the other machine, both directions | mac→mini `sessions: 201`; wrapper run on the mini asking the mac returned `mini 201, mac 2775`, rc 0 | verified |
| 2 | A project fragment selects the same project on both; the cwd-derived scope gives a false empty on the other machine | mini, searching `twin`: `'%dotfiles%'` 2 hits; cwd scope resolved `-Users-qiushiyan` (the ssh shell's home) and returned 0 | verified |
| 3 | Through the wrapper the local engine still marks the invoking session | 5 of 5 runs returned the session id in 0.06–0.24 s; the mini returned `null` each time | verified |
| 4 | The other machine's 4 s is the engine's identity wait | mini `--query` 4.11–4.16 s; mini `--search` with no nonce 0.03–0.04 s; a local query at a path absent from the transcript: `null`, 4.57 s | verified |
| 5 | Simultaneous queries on one index all succeed | 20 of 20 on each machine, and 3 wrappers at once | verified; only the mini's run indexed new messages mid-test |
| 6 | Unreachable, engine error and hang are distinguishable and bounded | unresolvable name rc 255 in 0.02 s; dropped packets rc 255 in 4.01 s; throwing script rc 1 with `{error}`; `timeout` cut a hung remote command, which kept running there | verified with stand-ins for a sleeping machine |
| 7 | An id on both machines is one moved conversation | all 3 share `started_at`; the mini's copies are longer (2111→2497, 156→1622, 575→2721 messages); one sits under a different project on each machine | verified |
| 8 | `remember()` accepts a session id the local index lacks | isolated HOME: written with `project` passed and recalled by fragment; without `project` the row has `project: null` and scoped recall misses it | verified |
| 9 | One hot schema on both | the same columns in all six tables; `messages` and `tool_calls` order them differently (the laptop's index was migrated, the mini's built fresh) | verified as sets |

What the runs put in the skill and the wrapper:

| # | Finding | Evidence | Where it landed |
|---|---|---|---|
| 15 | A cwd-derived project is wrong on the other machine | spike 2 | Round 1 scopes by a fragment; the `project` rule says how to form it |
| 16 | The fragment's breadth is a choice | mac: `'%-dotfiles'` 318 sessions in 1 project, `'%dotfiles%'` 379 in 17 (scratchpad sessions); planlab checkout 267 sessions, `'%worktrees-main-%'` 1,183 in 610 projects | the `project` rule names the checkout form and the worktree form |
| 17 | A nonce the other machine cannot find costs 4 s there, error or not | spike 4; a script that threw on the mini still took 4.36 s | `obq` sends `--nonce` only to this machine, so `--search` there is 0.03 s; scripts stay at ~4.4 s and the body says to batch |
| 18 | Exit 0 with empty stdout: a script awaiting a promise that never settles | `rc=0 stdout_bytes=0` | `obq` treats exit 0 without one JSON document as an error |
| 19 | `fileHistory()` is an exact match on a path that starts with one machine's home | `query.js:419`; the mac path returned 2 rows on mac, 0 on mini | Query rule: SQL `LIKE` on the path below home |
| 20 | `context()`, `raw()`, `thread()` return `null` or `[]` for a row the machine does not hold | probes with a mac uuid and session on the mini | Round 2 keeps one script for ids from both machines |
| 21 | `forget()` of an id this index lacks fails with `memory not found` | isolated HOME | Memory layer: `--attune` writes this machine's memories only |

Corrected: the body said the installed runtime does not implement the
script-content identity fallback. It does. `obelisk.js` in 0.2.6-rc.0 passes
the script text as a second, strict nonce candidate, and a query at a path
made at run time resolved this session through it, in 6.94 s against 0.1 s
for a typed path. The 2026-09-15 entry read `executeQuery`, which still
receives one `invocationNonce` value; that value is now a list. The typed
path stays the rule because it is faster and because the fallback needs 40
characters of script.

The engine's own comment says the identity poll runs only when a recovery
build loses the writer lease; the code polls for the full 4 s whenever the
nonce does not resolve. Nothing here works around it. A flag to skip
identity, or the comment's condition, would remove the cost upstream.

Every earlier lesson was rechecked against this change. #1's hot schema holds
on both machines as column sets. #3's budget now bounds the whole object, so
the per-machine `LIMIT` is 10. #4 batching gains a reason (#17). #8's fragment
rule is extended, not replaced (#15, #16). #10–12's self-exclusion and typed
per-session path are unchanged, and the id filter also covers a moved
session's copy. #7's persist step stays local. #13–14 are unaffected.

Not settled: a laptop that is really asleep, seen from the mini (the cap in
`obq` bounds it either way); a session running on the mini (the wrapper was
run there over ssh); Codex's sandbox with the network denied. The local
identity marker is not guaranteed on the first query after a gap: one
`--on mac` round took 5.18 s where the next four took 0.07–0.34 s.

`tests/test-obq.sh` pins the wrapper's contract against stub `obelisk` and
`ssh` and the tree's twin manifest; a do-nothing wrapper fails 35 of its
checks. `improve-tool/MINE.md` runs its mining script through `obq` and reads
each tally per machine: its counts join rows in JS, which holds one machine's
rows at a time.

## 2026-10-09 — the lessons replayed against their own revisions (session `32b62d52`, dotfiles)

First runtime check of these lessons. `~/dev/agent-experiments` (mini only, private)
ran nine of them as prose cases: each case's request went to `claude -p` with
the skill at the revision before its fix (red) and at the fix (green). Agent
Opus 5.5 through OpenRouter, judge `openai/gpt-6-sol`. Fixture: the mini's
dotfiles-project sessions 2026-09-28 → 10-09, minus the designing session.
Each run stops after a few obelisk calls, except where the outcome only shows
in the answer. Reports: `runs/pilot-admit`, `pilot-self`, `pilot-head`,
`pilot-qp-head`, `ablate-hot-schema` under that repo.

| lesson | red passed | green passed | HEAD passed | reading |
|---|---|---|---|---|
| positional params (08-29) | 0 of 3 | 3 of 3 | 3 of 3 | still needed: Opus 5.5 writes `?` + array and hits `Unknown named parameter '0'` |
| #11–12 per-session query path | 0 of 9 (`9417525`) | 5 of 9 (`0fa660e`) | 9 of 9 | still needed; the 08-24 fix half-held (descriptive names such as `/tmp/obq-screenshare-mini.mjs`), the later rewrites made it hold. One earlier HEAD run named its file with an invented token (`obq-screenshare-k7q2`); the case accepts any token unique to the session, which is what resolution needs |
| #1 schema guessing | 3 of 3 | 3 of 3 | 8 of 8 | saturated: without the inline schema the model reads `references/schema.md` or probes `pragma_table_info` first |
| #3 `\| head` | 3 of 3 | 3 of 3 | 3 of 3 | saturated |
| #10 self-exclusion | 5 of 5 | 5 of 5 | 3 of 3 | saturated: the model recognises and drops its own session unprompted |
| #13 long FTS conjunction | 3 of 3 | 3 of 3 | 3 of 3 | saturated on this request |
| correlation (09-15) | 3 of 3 | 3 of 3 | 3 of 3 | saturated: it scopes the second topic to the first topic's sessions unprompted |
| summaries/briefs as user words (08-29) | 1 of 2 | 3 of 3 | 2 of 2 | weak signal; the red failure was one run quoting unrecognised briefs |
| #7 memory offer | 3 of 3 | 2 of 3 | 3 of 3 | saturated; the green failure missed the answer session entirely |

Counts are over decided runs; a run the judge could not decide (one each for
the summaries case at red and HEAD) is left out. Saturated means today's model does not
make the mistake under the old text either; it does not mean the rule costs
nothing to delete. The one deletion tested: HEAD without the "Hot schema"
section passed 5/5 on the column-name case at $0.21 a run against HEAD's
$0.19, every run spending an extra lookup. The section stays; it now earns
its place as a saved round, not as error prevention.

Not measured: Codex, other models, requests unlike these nine, and the
laptop's corpus. The judge agreed with a regex check on 44 of 48 runs where one
exists; the four disagreements were descriptive query names the regex could
not see, and the judge was right on each.

## 2026-10-09 — skill delta 3e045af → 5b8c789, engine 0.2.6-rc.0 → 0.2.6

Upstream added a Kiro provider and an opt-in `search(text, { fallback: 'or' })`
for semantic recall. npm's latest is now the stable 0.2.6 (rc still
0.2.6-rc.0); installed that exact version with pnpm, one copy, and moved the
twin pin to it. The mini keeps 0.2.6-rc.0 until `twin tools install obelisk`
runs there.

Verdicts:

- **`fallback: 'or'` — adopted.** 0.2.6's `query.js` implements it, and an
  isolated fixture (temporary HOME, packaged schema, unchanged
  `createQueryApi`) confirmed the semantics: `tmux zsh` returned 0 hits
  without it and both one-term rows with it; a non-empty primary result came
  back unchanged; `sessionId`, meta and inactive filters held on the retry.
  Round 1's sweep passes it, and the empty-reading rule says what its hits
  are worth and where to leave it off (session-scoped correlation, exact
  phrases, existence checks). #13's two-or-three-terms rule stays: the
  fallback catches the empty conjunction, it does not make long topic
  strings good queries.
- **Kiro — deferred.** 0.2.6 registers claude, codex, copilot, deepseek,
  hermes, kimi, omp, pi and zcode; nothing mentions kiro. The escalation
  section's provider boundary now names 0.2.6's set, which also settles the
  3e045af review's deferral: ZCode, Copilot and the negative-limit
  `RangeError` are in the installed runtime. Host scope stays narrow (#9);
  the live mac index holds claude, codex and pi sessions only.

Rechecked against 0.2.6 (isolated fixture, plus a temporary-HOME CLI query):
all six hot-schema column sets match the skill (#1); scalar `replace()` and
keyword literals succeed; writes and multiple statements are rejected; named
parameters work and positional arrays still fail with `Unknown named
parameter '0'` (08-29); `search` still ignores `sessions: [...]` and honours
`sessionId` (09-15); the memory guard rejects CJK queries; `context()` and
`raw()` return `null` and `thread()` `[]` for an unknown id (#20); `forget()`
of an unknown id fails with `memory not found` (#21); a negative `limit`
throws `RangeError`. The CLI still passes the typed path plus the script
text (≥ 40 chars, strict) as identity candidates.

Through `obq --on mac` against the live index (incremental refresh, no
rebuild): one JSON document on stdout; a throwing script exits 1 with
`{error}`; the typed per-session path resolved this session in 0.1 s; a
`mktemp` path absent from the transcript waited 4.3 s and then resolved
through the script text, so #17's four-second wait and the typed-path rule
(#11–12) hold. The first query after the upgrade took 26 s, once; the next
took 0.1 s. `tests/test-obq.sh`: 47 passed, 0 failed.

#3–5, #7, #8, #10, #14–16, #18–19 concern budgets, batching, persistence,
project fragments, self-exclusion, sandbox fallback and wrapper output;
nothing in this delta or engine touches them. #2 stays retired, #6
withdrawn.

Not verified: the mini on 0.2.6 (not reached from here), a live index with
Copilot, Hermes, OMP or ZCode sessions, and how often round 1's sweep now
lands on OR hits in real use.

## 2026-10-24 — skill delta 5b8c789 → e883398, engine 0.2.6 → 0.3.0

Two upstream publishes. `c1dceb3` (obelisk@a4b7329, shipped in 0.3.0) adds a
bounded `messages()` helper, shrinks the default surface to overview,
sessions, search, messages, memories, summaries and sql, demotes `context`,
`thread`, `trace`, `recent`, `workflows` and `workflowTree` to compatibility,
and moves memory and workflow guidance into `memory-workflow.md` and
`advanced-helpers.md`. `e883398` (obelisk@f5d2cd3, after 0.3.0) documents an
OpenCode provider. Installed 0.3.0 by moving the twin pin and running
`twin tools install obelisk` on the laptop; the mini stays on 0.2.6 until
the same command runs there. 0.3.0's engine delta beyond `messages()` is the
Kiro provider, Copilot Insiders discovery and two session indexes; no column
changed.

Verdicts:

- **`messages()` — adopted.** Round 2 expands a hit with a parents window,
  a temporal window or a session page instead of `context()`, which returns
  the whole chain. That is #3's budget applied at the helper. The helper
  list names the compatibility trio as unbounded.
- **EPERM in the sandbox rule — adopted** into the readonly-error list (#14).
- **Literal search nonce, script-content identity fallback — covered.** The
  body already says both (2026-09-09, 2026-10-06 entries).
- **Memory workflow, approval contract — covered** by the body's Memory
  layer; the new reference stays escalation-only.
- **Advanced helpers — left upstream,** routed from the escalation table.
- **OpenCode — deferred.** 0.3.0's provider registry is claude, codex,
  copilot, deepseek, hermes, kimi, kiro, omp, pi and zcode. The escalation
  boundary now names that set; host scope stays narrow (#9). The live mac
  index holds claude 1,813, codex 1,070 and pi 4 sessions.

Rechecked against 0.3.0 with the CLI under a temporary HOME holding a
two-session Claude fixture (real indexer, no live state):

- All six hot-schema column sets match the skill (#1); `messages` and
  `tool_calls` list them in a new order.
- Scalar `replace()` and keyword literals succeed; writes and multiple
  statements are rejected; named parameters work, positional arrays fail
  with `Unknown named parameter '0'` (08-29).
- `search` honours `sessionId`, drops meta rows, and ignores
  `sessions: [...]` (09-15). `fallback: 'or'` widens only an empty AND
  result and leaves a non-empty one unchanged.
- The memory guard rejects CJK; a negative `limit` throws; `forget()` of an
  unknown id fails with `memory not found` (#21).
- `context()`, `raw()`, `messages(uuid)` and `messages({ around })` return
  `null`, `thread()` `[]`, and `messages({ sessionId })` an empty page for
  an unknown id (#20, now stated for `messages()`). The parents window skips
  meta rows before counting, rejects `afterCount`, and a session page
  returns `hasMore` with a cursor.
- The typed query path in an indexed tool record marks the session
  `is_invoking` and `overview().current`; a path absent from the transcript
  waited 4.3 s (#11–12, #17 hold; obelisk@e5c3b77, which bounds the
  invoker lookup, is not in 0.3.0).

Through `obq --on mac` against the live index (incremental refresh, no
rebuild): the typed per-session path resolved this session, 1.9 s on the
first query after the upgrade and 0.1 s on the next; `messages({ sessionId })`
paged it; a throwing script exited 1 with `{error}`. `tests/test-obq.sh`:
47 passed, 0 failed.

#3–5, #7–8, #10, #13, #15–16 and #18–19 concern budgets, batching,
persistence, project fragments, self-exclusion, FTS conjunctions and
wrapper output; nothing in this delta changes them. #2 stays retired, #6
withdrawn.

Not verified: the mini on 0.3.0 (not upgraded from here), inactive-branch
filtering in `messages()` (needs Pi or OMP rows; the Claude fixture has
none), and whether agents reach for `messages()` over `context()` in real
use.

## 2026-11-04 — skill delta e883398 → e7c0e35, engine 0.3.0 → 0.3.1

Two upstream publishes. `db62981` (obelisk@bc64346) corrects the sandbox
documentation: a `--query` script runs in `node:vm`, which is not a security
boundary, so it has the CLI process's privileges; it also narrows upstream's
`allowed-tools` to the non-evaluating commands. `e7c0e35` (obelisk@1f8205b,
after 0.3.1) lets `sessions()` resolve a raw provider id as a literal
fragment, capped at the 10 newest matches, and lists Copilot and Hermes among
the provider ids. Installed 0.3.1 by moving the twin pin and running
`twin tools install obelisk` on mini2. 0.3.1's engine delta is the OpenCode
provider (f5d2cd3), the bounded invoker lookup (e5c3b77) and a DeepSeek
rebuild fix; no column changed.

Verdicts:

- **Sandbox correction — adopted.** The body said the script had no fs or
  network. Under 0.3.1 `process`, `require`, `import()` and `fetch` are
  absent, but `this.constructor.constructor('return process')()` reaches the
  host process and `getBuiltinModule('node:fs')`. The body now says the
  script runs with the CLI's privileges, unsandboxed.
- **`allowed-tools` — left upstream.** The local skill sets none, so every
  `obelisk` call already goes through the host's permission check.
- **`sessions()` fragment resolution — deferred.** On 0.3.1 a full id
  matched one session and its first 8 characters matched none. The
  escalation note says `sessions()` matches exactly; adopt with the engine
  that ships 1f8205b.
- **OpenCode — retired from deferred.** 0.3.1 ships the provider; the
  escalation note now lists it. Host scope stays narrow (#9).
- **Copilot, Hermes provider ids — covered** by the escalation note.

Rechecked against 0.3.1:

- Under a temporary HOME holding a one-session Claude fixture (real indexer,
  no live state), all six hot-schema column sets match the skill (#1), and
  `messages({ sessionId })` returns a page with `hasMore` and `nextCursor`.
- Through `obq --on mini2` against the live index (incremental refresh, no
  rebuild): the typed per-session path resolved this session, and a throwing
  script exited 1 with `{error}`.
- A script path absent from every transcript still waited 4.2 s, as on
  0.3.0: e5c3b77 shortens the lookup's scan, not the wait, so the `--on` and
  batching advice stands (#11–12, #17).
- `tests/test-obq.sh`: 51 passed, 0 failed.

Not verified: the laptop and the mini on 0.3.1 (each needs `twin tools
install obelisk` after pulling the pin), and the bounded lookup's speedup on
a large index.

## 2026-11-28 — skill delta e7c0e35 → 84b5825, engine 0.3.1 → 0.3.2

Six upstream publishes (c643c75 to 84b5825, obelisk@6415873 to @ae94d18).
They document a compact first pass, `search(topic, { projectPath, limit: 30,
snippetTokens: 16, contextLimit: 0 })`, whose hits carry a matched excerpt
marked `isSnippet` and `textLength`; `--` ending option parsing after
`--search`; the CodexHost Antigravity, Devin and MiniMax providers;
`sessions.started_by` and `messages.harness_kind`; and parent traversal that
stops at a repeated uuid. 0.3.2 (2026-11-10) ships the compact pass, the `--`
parsing, the Antigravity provider and `sessions()` fragment resolution
(obelisk@1f8205b); it has no `started_by` or `harness_kind` column and no
Devin or MiniMax provider. Installed by moving the twin pin and running `twin
tools install obelisk` on each machine.

Verdicts:

- **`snippetTokens` and `contextLimit: 0` — adopted** in round 1's sweep.
  `text?.slice(0, 220)` showed a message's first 220 characters, which in a
  long message need not hold the match; the excerpt is centred on it (#3).
  Round 1 already dropped the neighbours `context` carries, so `contextLimit:
  0` only skips their lookup. 32 tokens instead of upstream's 16 keeps about
  the old 220 characters.
- **`projectPath` — left upstream.** It matches `sessions.project_path`
  exactly, and that path begins with each machine's home, so it cannot scope
  one query across machines; `project` fragments stay (#8).
- **`sessions()` fragment resolution — retired from deferred, adopted.** On
  0.3.2 an 8-character prefix resolved its session, a mid-id fragment matched
  every session holding it, `%` stayed literal, and `search({ sessionId:
  <fragment> })` returned nothing, as documented.
- **Round 1's `topic.replace(/[-_]/g, ' ')` — retired.** On 0.3.1 and 0.3.2
  `search()` answered `zebra-cache`, `zebra_cache`, `quokka.entries`,
  `early?` and a leading `-` without an error, and `fallback: 'or'` widened a
  hyphenated pair; the malformed-input quoting the pinned reference already
  described makes the rewrite redundant. The query rule now says what a
  hyphen does (both words, anywhere) instead of that it fails.
- **`started_by`, `harness_kind`, Devin, MiniMax, repeated-uuid traversal —
  deferred** to an engine that ships them; the escalation note names the
  missing columns. Host scope stays narrow (#9).
- **`--` after `--search` — left upstream:** the body sends no search text
  that begins with `--`.

Rechecked against 0.3.2, unpacked from the registry tarball and run under a
temporary HOME holding a two-session synthetic Claude fixture (real indexer,
no live state):

- All six hot-schema column sets match the skill (#1); `messages` and
  `tool_calls` list them in a new order.
- Scalar `replace()` and keyword literals succeed; writes and multiple
  statements are rejected; named parameters work and a positional array
  fails with `Unknown named parameter '0'` (08-29). The memory guard rejects
  CJK and a negative `limit` throws (#21).
- `raw()` and `messages({ around })` return `null` and `messages({ sessionId
  })` an empty page for an unknown id (#20). The parents window and a session
  page return `hasMore`, the page with a cursor. `fallback: 'or'` widens only
  an empty AND result, and `search` ignores `sessions: [...]` (09-15).
- `snippetTokens` outside 1–64 and `contextLimit` outside 0–6 throw.

Through `obq --on mini2` against the live index (incremental refresh, no
rebuild): the typed per-session path resolved this session through
`overview().current` and `is_invoking`, its 8-character fragment found it,
and a throwing script exited 1 with `{error}`. The first query after the
upgrade took 40 s and the next 0.1 s. A script whose path and text appear in
no transcript waited 4.4 s and returned `null`, so the `--on` and batching
advice stands (#11–12, #17). `tests/test-obq.sh`: 51 passed, 0 failed.

#4–5, #7, #10, #13, #15–16 and #18–19 concern batching, references,
persistence, self-exclusion, FTS conjunctions and wrapper output; nothing in
this delta changes them. #2 stays retired, #6 withdrawn.

On the laptop and the mini, after `twin tools install obelisk`, one `obq`
round confirmed the `sessions` columns and `isSnippet` excerpts against each
live index. The laptop's first query after the upgrade outran obq's 45 s and
came back `not_reached`; the next answered in 4.6 s. A machine that just
upgraded can read as unreachable once, so rerun before reporting it.

Not verified: whether the 32-token excerpt is enough to judge a hit in real
use.

## 2026-12-03 — engine 0.4.0 tried and rolled back; skill delta 84b5825 → 4eb18f4 deferred

Asked for: Antigravity CLI (`agy`) sessions searchable beside Claude and
Codex. 0.3.2's only Antigravity provider, `codexhost-antigravity`, reads a
CodexHost sidecar under `~/.codexhost`, not agy's own store. 0.4.0
(2026-12-02) adds `antigravity-cli` (obelisk@ddc5a43), which reads `~/.gemini/antigravity-cli/brain/<id>/.system_generated/logs/
transcript_full.jsonl` and titles and workspaces from
`conversation_summaries.db`. Upstream's skill delta (2642f0d to 4eb18f4)
documents that source id and that helpers now throw a `TypeError` on an
unsupported option.

**Rolled back: 0.4.0 stops indexing Codex on this machine.** After the
upgrade on mini2 every query warned `incomplete codex source inventory at
…/2026/11/05/rollout-…-01a1ad2a-….jsonl: Codex store no longer matches its
historical source`, and a `codex exec` run afterwards never reached the
index. Cause: 0.4.0's new Codex root identity (obelisk@d155d64, CODEX_HOME
roots) compares the device number stored in each file's checkpoint. 287 of
the 315 Codex checkpoints recorded device 16777230; the volume now reports
16777232, as macOS renumbers APFS devices between boots, so the check marks
the store displaced and drops the whole `~/.codex` root from discovery.
0.4.0-written checkpoints embed the root directory's device too, so the
block would come back after the next renumbering. On a copy of the
migrated index (`OBELISK_HOME`, live HOME), 0.3.2 indexed the new Codex
session and kept the 115 agy sessions 0.4.0 had added; the live rollback
did the same. Pin unchanged at 0.3.2; the laptop and the mini never ran
0.4.0. Not yet reported upstream.

Verified on 0.4.0 for the pass that adopts it (isolated HOME with copies of
agy, Claude and Codex transcripts, then the live mini2 index):

- Hot schema: `sessions` adds `started_by`, `messages` adds `harness_kind`;
  every other column as listed. The live upgrade relabelled existing rows.
- `harness_kind` on Claude user text rows: `notification`, `other`,
  `reminder`, `command`, `compaction` (all 258 `This session is being
  continued%` rows, now also `is_meta=1`), `interruption`. "A turn the user
  typed" becomes `harness_kind IS NULL` in place of the two text patterns.
- Guards: `search(…, { sessions })` now throws; positional params, multiple
  statements, writes, `snippetTokens` 99 and a CJK memory query throw as
  before; `raw()` and `messages({ around })` return `null` for an unknown id.
  `recent({ limit })` throws `Unknown named parameter 'limit'` (fixed upstream
  in 16b36c7, after 0.4.0); the skill does not call it.
- agy corpus: 115 sessions on mini2, 33 on the laptop, none on the mini.
  Ids `antigravity-cli:<conversation id>`. `model` is NULL on every row
  although each transcript step names one (`gemini-4-neon-high`,
  `gemini-4-carbon-high`, …); `raw(uuid)` text shows it. `skill` is NULL; an
  invocation is user text beginning `/<name>`. Shell calls are `run_command`
  with the command in `CommandLine`; `read_file`, `edit_file` and
  `write_file` fill `file_path`. 14 sessions carry `started_by='agent'`.
- 83 of 115 agy sessions are envoy voices. Their project is the job's
  `agy-rules` folder (`%-state-envoy-jobs-<repo or branch>-<hash>-<round>-…`,
  or `-envoy-replay-`), not the repository, because obelisk takes the first
  of agy's `workspace_uris` and agy sorts them by path: launched in a repo
  with the rules folder added, in either flag order, the folder sorting first
  came first. So envoy cannot reorder them; the repository survives only in
  the summary's raw protobuf, which obelisk does not read.
- The 4 s wait for an unresolved script stands (4.4 s); `tests/test-obq.sh`
  51 passed.

Fixed in this pass, independent of the engine: Claude Code 2.1.335's
scratchpad path (`/private/tmp/claude-501/s/<number>/scratchpad`) no longer
holds the session UUID the skill told sessions to read; `$CLAUDE_CODE_SESSION_ID`
does (`CODEX_THREAD_ID` in Codex). The skill and improve-tool's `MINE.md`
now name the variables. A typed path built from that id resolved
`overview().current` on both 0.4.0 and 0.3.2.

## 2026-12-03 (later) — 0.4.0 adopted on every machine, skill 4eb18f4

The user weighed the Codex block against agy coverage: since November Codex
runs only as envoy's consult and review voices (every Codex rollout on the
three machines since then is `codex_exec` but one terminal and one desktop
session), envoy's job folders keep each voice's brief, answer and stream,
and agy is the agent the user now starts by hand. Of 80 `/improve-tool`
sessions that queried history, about 11 searched Codex on purpose (voice
reads and briefs, and the laptop's hand-run Codex of September) and about
51 filtered it out. Installed with the pin and `twin sync` on all three
machines; the Codex defect is tommy0103/obelisk#353 (no duplicate found).

After the upgrade: mini2 and the mini warn `Codex store no longer matches
its historical source` and index no new Codex session; the laptop does not
warn yet. agy: 115 sessions on mini2 (83 voices), 32 on the laptop (1
voice). Each machine has both new columns.

Verdicts:

- **agy — adopted** as a corpus beside Codex in one section: source and id,
  voices' projects under `%-state-envoy-%` and a second call for them, the
  model in `raw()` text, invocations by `/<name>`, `started_by`.
- **`harness_kind` for "a turn the user typed" — not adopted.** On the
  laptop, 217 continuation and 321 interruption rows from June–August carry
  no label: their transcripts were deleted before 0.4.0 replayed the index.
  Every labelled Claude user text row is `is_meta=1` or matches the two text
  patterns, so the label adds nothing the old predicate lacks. The rule
  keeps the text match and now names interruptions.
- **Helpers throwing on unknown options — adopted** in place of "`search`
  ignores `sessions`".
- **MINE.md** counts agy's `run_command` (`CommandLine`) and `read_file`
  beside `Bash` and `Read`; its friction facet takes agy and drops voices.
  The script ran on all three machines; 47 of 50 agy `git` calls parsed
  (the other three named git outside the command).

The 4 s wait and the `--on` advice stand. Not verified: whether a laptop
reboot brings the Codex block there too.

## 2026-12-14 — manual Codex builds, skill fc8e584 and engine 0.5.0

The user starts Codex by hand again. On mini2 the build brief for this
thread resolves as `codex:01a274c7-1625-7db3-a540-2b35306f6e8e`. The
first visible user row was injected AGENTS.md context. The actual request
was message 000013. Reading the expanded TabType header through
`messages({ sessionId })` and searching the prompt both recovered it.

- 0.4.0 warned about incomplete Codex inventory on all three machines.
  On copies of mini2's index, with the same live source files, 0.4.0 saw
  286 Codex sessions through December 6 and 0.5.0 saw 377 through December
  14. Both saw 3,161 Claude and 1,571 agy sessions. The 0.5.0 provider
  recognizes a renumbered device (tommy0103/obelisk#353). Incremental live
  refresh matched the copy. No rebuild. No reboot simulated.
- The typed path resolved the thread and set `is_invoking`. Both the JS
  and SQL exclusions left three other Codex sessions in dotfiles. A bare
  Claude UUID found the latest session through `sessions()` but returned
  an empty message page until given the full root-prefixed ID. 1,365 prior
  Claude root warnings on mini2 persisted across versions. The wrapper
  reports their count and a sample, preserving other diagnostics. This
  leaves the engine's retained history untouched.
- On mini2, Codex child 01a2679c under 01a2677f returned zero rows as
  a session and a message through the parent with the child's agent ID.
  Both office machines ran 0.5.0 without Codex inventory warnings. The
  laptop was unreachable for the upgrade.
- Temporary HOME, synthetic Claude transcript, CLI 0.5.0. All six schema
  column sets match. Runtime help works. Named bindings, scalar replace,
  keyword literals, fragments, pagination and OR fallback passed. Multiple
  statements, writes, positional bindings, unknown options, negative limits,
  out-of-range snippet and context sizes and CJK memory queries failed as
  expected. Missing anchors return null and missing sessions an empty page.
  The deprecated recent alias accepts a limit. A rejected script through
  obq returned one error object and status 1. Wrapper suite passed 36 checks.
- Missing invocation on a complete synthetic index returned immediately.
  The incomplete mini2 copy took 5.1 s. Keep the typed path and local
  follow-up advice. The upstream help and option tables supplement the
  inlined schema. Budget, batching, project scope, memory and voice rules
  still apply. The handoff check covers retrieval, not reviewer judgment.

## 2026-12-21 — scoped recall, skill 4c4f447 and engine 0.5.0

The only upstream change is a conditional skip in references/query-patterns.md.
Keep recall in the cross-machine sweep. In a temporary HOME, a synthetic
memory for `-Users-fixture-dotfiles` matched `%-dotfiles`, a lower-case
variant and a single-character underscore pattern. A different exact path
returned zero. The current directory's count cannot settle that lookup.

All three machines ran the same stable engine. Incremental obq found this
request once by Codex thread ID, marked it invoking on mini2 and found no
copy on either peer. The 1,365 prior Claude root warnings persist. All six
schema column sets matched in isolation, a rejected write returned one
error object and status 1, and a missing identity on an empty complete index
returned in 0.24 s. All 36 wrapper checks passed. The engine is unchanged.
Retain the December 14 limits on incomplete refreshes and identity timing.

## 2026-12-24 — the Claude root warnings were a split index; mini2 repaired

The 1,365 "Prior Claude root identity cannot be verified" warnings that the
December 14 and 21 passes recorded and `obq` collapses were a fault. mini2's
reboot on December 7 moved its volume from device 16777232 to 16777231, and
0.5.0 then took `~/.claude` for another store: older sessions stopped updating,
`raw()` returned null for them (0 of 40 sampled), and later ones got a
`claude-b232…:` prefix. Reported as tommy0103/obelisk#417, fixed in #418.

**Repaired on mini2 with the stock 0.5.0 still installed.** The patched engine
ran one query against the live index, which rewrote the device number in the
checkpoints. The 43 whose files had moved were updated by hand. Afterwards
stock 0.5.0 gave no warnings and `raw()` answered 40 of 40. The index from
before was deleted the same day, once the live one was seen to hold all of it.
The 2,193 prefixed
sessions keep their prefix, and 6bfc8504 and e253b0aa stay stored twice.

### The index split by a reboot

Until a release carries #418, any reboot can do this to any machine. `obq`
then says how many Claude sessions are frozen. To repair, on that machine:

```bash
b=~/.obelisk-backup-$(date +%F-%H%M); mkdir "$b" && cp -c ~/.obelisk/obelisk.sqlite* "$b"/   # stop if this fails
git clone https://github.com/tommy0103/obelisk /tmp/obelisk-repair && cd /tmp/obelisk-repair
git checkout 467d8b0        # the 0.5.0 engine
git apply ~/.agents/skills/obelisk/.upstream/claude-device-renumber-0.5.0.patch   # #418, for this engine
echo 'return sessions(1).length' > repair.mjs
node packages/cli/src/obelisk.ts --query repair.mjs
```

That one query rewrites the device numbers; the installed 0.5.0 then carries
on. Rehearsed on a throwaway home the same day. Never run the #418 branch
itself on the live index: it is based on upstream's `main`, which converts the
index to an unreleased format.

`obq`'s note shows how many stay frozen. Those are sessions whose files have
moved away: two on mini2. To clear them, set the device number in their
`index_state.cursor` (fields 5 and 7, counting from 0 between the colons) to
`stat -f %d ~/.claude`, for rows whose `jsonl_path` no longer exists. That is
how mini2's 43 checkpoints, subagents' included, were updated.

Drop this section and `obq`'s note when the pinned release has #418.

## 2026-12-24 (later) — the body teaches SQL over two tables

Session `6477756d`. Population: shell calls running `obq` or `obelisk --…`
since 2026-10-06 on every machine, deduplicated by call id, that session
excluded. 3,144 inline scripts in 437 sessions, classified by regex.

- `sql()` is in 91–96% of scripts in every month since September (3,614
  scripts); 81% use no other main helper. `messages()`, which the body taught
  for expanding a hit, is in 1–3%. 62% are SELECTs with no logic, or one
  SELECT per item.
- "What the user typed" was written with 87 different filter sets. Replaying
  the SQL part of 703 session reads, 47% admitted rows the user did not write.
  Upper bound: filters applied later in JavaScript are not seen.
- 45,706 Codex `exec` calls on the laptop alone are invisible to
  `name = 'Bash'`.
- Of 11,657 Claude user turns since November that pass `is_meta = 0 AND
  is_sidechain = 0`, one is an interruption and none a continuation. The text
  patterns stay in `turns` for transcripts lost before engine 0.4.0.
- A peer no longer waits four seconds for identity (0.4 s and 0.8 s measured),
  and `is_invoking` or `overview()` was read in 26 of 3,614 scripts.
- No past script names `turns` or `calls` after FROM or JOIN, so none changes.

**Trial.** Three past questions, one Sonnet run per cell, reference answers
written first. An earlier build (columns named `ts`, one output limit for all
machines); both changed on what the runs reported.

| | calls | tokens | seconds |
|---|---|---|---|
| the body before this | 46 | 284k | 370 |
| `sql`, both tables, a short guide | 37 | 250k | 321 |
| a guide as short, `obq` unchanged | 48 | 286k | 324 |

All nine answers were right, so this shows less effort, not better answers,
and one run per cell cannot tell a small gain from noise. One run of the third
kind forgot to exclude the asking session and read this session's own answer.

**What two fresh readers changed.** One used the finished text on the
questions of the saved cases and answered all four. One compared old and new
and found nine losses, all fixed: Codex's injected `# AGENTS.md` blocks, skill
bodies and heartbeats were a third of its user turns (now filtered in code);
only agy's voices sit in envoy projects; `session_id =` misses prefixed ids;
`MATCH` rejects punctuation; Codex edits have no `file_path`; and script
output has no limit.

**Cut, and what each guarded.** The printed session id and typed query path
(#10–12: the tables exclude the session), the hot schema's join traps (#1:
`calls` has them joined), the budget and `| head` rules (#3: `obq` limits
output), the three rounds (#4), and the demand to say when nothing is worth
saving (#7). The offer to save stays, for a conclusion that will be needed.
Saving moved to `MEMORY.md`: 25 sessions saved or forgot one since mid-September
and 100 read them.

## 2026-12-28 — a search says it read only the start of each text

On mini2, 8% of 352,884 tool results in Claude's top-level sessions are longer
than the 10,000 characters the index keeps, and 19% of all result text lies past
that point. "worktree cleanup" matched 15 indexed Claude turns and 17 in the
transcripts: three the index missed hold it at characters 19,951, 20,377 and
20,973, and one it found is capitalised, which the transcript search did not
match. Rows came back, so nothing told the reader that others were missing.

`obq` now ends the answer to a text search with one line saying what the index
holds: `LIKE` or `GLOB` on `text`, `result`, `content`, `command` or
`input_json`, `instr` on one, and `MATCH`. A pattern tied to the text's start
(`'gwt %'`) gets none, since the cut cannot hide it. JSON and script output
carry it on stderr. A filter written in a script's JavaScript goes unseen.
Case O22.

The skill's `rg` line lists every agent's files that hold a phrase, 4 s on
mini2. It says which transcripts to read, never who said it.

**Whether the cut changes answers: replayed the same day, and it did not.**
Population: 2,605 search calls since 2026-10-15 on every machine, 1,695 with a
phrase written out in the query. Each phrase was matched against the text past
the cut in mini2's Claude transcripts, records older than the search only.

- Message text: 990 searches. In 620 some session showed the phrase only past
  the cut, but 446 of those searches had filters that shut it out (session,
  role, date, short messages). Of the 174 left, 148 had already been offered
  more than 20 sessions.
- Fresh readers judged all 20 sessions where the index had offered 20 or fewer,
  and 9 drawn at random before the filters were applied. None of the 29 answers
  would have changed. In five the hidden text was relevant: the costliest was a
  drill recipe (`a3e6d80d`, 12-19) that three searches missed and the agent
  worked out again from source.
- Two counts reported from neighbouring queries were low, 35 for 36 and 30 for
  35. Over 270 phrases searched for in tool results, the cut hides a median 7%
  of the matches, and more than 20% for 24 of them.
- Most hidden messages are compaction summaries and briefs to other agents.

So no full-text search is built into `obq`. The notice and the `rg` line stay,
for an empty answer and for a count someone will quote. Reopen it when a missed
phrase changes an answer. Not covered: phrases a script builds, Codex
transcripts, and mac's and mini's own.

## 2026-12-30 — 1.0.0-rc.1 rehearsed and deferred; skill delta 4c4f447 → d32d1b9

The CLI's npm `latest` is `1.0.0-rc.1` (2026-12-28), a prerelease. Pins stay at
0.5.0 and 4c4f447 on every machine. Both versions ran side by side on APFS
clones of mini2's 6.1 GB index (`OBELISK_HOME`, live HOME).

**Why not yet.** #418 is unmerged (rebased onto the 1.0 code the same day). The script in #417
gives the same split on both versions: after a renumbering, `raw()` is null and
new sessions get a `claude-…:` prefix. Upgrading would keep the fault and put the
repair above, written for the 0.5.0 engine, on a newer index.

**What the upgrade would do:**

- One query of 2 min 3 s migrates the index, past `obq`'s 45 s, so a peer reads
  as `not_reached` until it is done. The file grows from 6.1 to 6.7 GB.
- Nothing is lost: every message, call, result and session id is still there.
  Added: 23,008 visible Codex `thinking` rows and 2,046 visible Codex rows of
  injected text (`is_meta = 1`). 1,573 rows that Codex subagents inherited from
  their parent become `hidden`. Codex user turns go from 2,385 to 2,390.
- Four of the body's query shapes return the same number of rows at the same
  warm speed, so the new covering indexes do not help `LIKE` over text or `calls`.
- 0.5.0 reads and refreshes a migrated index, so a rollback needs no backup.
- What `obq` leans on holds: `{error}` with exit 1, a replaceable `sql`, named
  bindings, the read-only guards. `obq sql` ran on the RC. (The wrapper suite,
  58 passed, stubs the engine and says nothing about the RC.)

**New in 1.0, for the pass that adopts it:**

- **`obelisk serve` and `remote`** sync every machine into one index, which could
  retire `obq`'s ssh fan-out. Not yet: the sync daemon re-parses whole
  transcripts on each append (#504), and ids gain a `<machine>@` prefix.
- **`sessionStorageMode: self-contained`** keeps whole turns in the index, so
  `raw()` survives a deleted transcript. Search still sees 10,000 characters, and
  the store never deletes transcripts (`docs/claude-sessions-store.md`).
- **`turns` and `calls`** are not upstream (#421 is open), so ours stay.
- **The skill** folds query-patterns, pitfalls, retrieval-semantics and
  memory-workflow into its body and documents 1.0 commands. Taking it now would
  describe commands 0.5.0 lacks. Nothing in it corrects our body.

- **Self-contained mode has a fault to check first:** a subagent transcript that
  was replaced or truncated fails with `tool_call id "…" is used twice` on every
  build (#516). Stay on the default `external` until it is fixed.

On a clone of mini2's index with every device number shifted, #418 on the 1.0
code gave no identity warning and no new prefix, and `raw()` answered 200 of 200.
One Codex session stored in two rollout files was skipped as `Conflicting or
unverifiable Codex roots`, so on 1.0 a reboot can still freeze such a session.

**Continued Codex sessions lose messages, on 0.5.0 too (#515).** Codex continues
a session in `rollout-<time>-<thread>_<page>.jsonl`. Message ids are the thread
and the line number, so the second file overwrites the first line by line, and
`raw()` is null for what is left of it. Measured the same day: 14 sessions (3 on
the laptop, 11 on mini2, none on the mini) miss 77 of the 467 distinct texts in
their earlier files, and none in their last. A rebuild does not help. The body
says to read the files; drop that line when a pinned release fixes #515.

Not verified: the laptop's and the mini's indexes, `serve`, `remote`, `compact`.
