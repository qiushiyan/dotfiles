# Codebase Design — Evidence

Evidence log for `claude/.claude/skills/codebase-design/` and `lessons/.config/lessons/codebase-design/`.

## Decisions that stand

- **Unpinned front door (`claude/.claude/skills/codebase-design/SKILL.md`), one content home (`lessons/.config/lessons/codebase-design/`), one upstream pin (`lessons/.config/lessons/.upstream/PINNED.txt`).** Eliminated the split brain where 82 of 140 `/strategic-review` sessions read the stale CLI-managed `SKILL.md` while only 9 read the owned `deep-modules.md`.
- **The page stands on its own and the lessons are optional for design and build work (since 2026-12-31).** Adopted as no worse, not as better: see the entry below. Strategic reviews and specs still require `steering.md` and `composition.md`, and so do review voices, named in `BAR.md`, `SPEC-BAR.md` and `consult/VOICE.md`, because the comparison did not cover them.
- **What `steering.md` earned (2026-12-09).** In Phase 2 ablation across Opus and Neon (`phase2-opus-1209`, `phase2-neon-1209`), binary checks saturated even without a lesson on Opus (`none` 17.83/18 vs `v2` 17.83/18; on Neon `none` dropped `small-interface` 0/2), so the evidence that `steering.md` improves design quality comes from blind cross-family ranking (Opus + Neon judges): across 120 pairwise comparisons per arm pair (both agents × both judges), `v2 > none` 114/120 (95%), `v2 > deep-modules` 113/120 (94%), and `v2-and-dm` vs `v2` tied 61/120 vs 59/120 (50.8%) while adding +1,058 words. Conditional pointers in `consult/VOICE.md` did not filter (74–99% of envoy voice rounds read conditionally listed files), which is why review callers name the lessons they need outright.
- **Keep filename `steering.md` (`# Steering the Next Change`, 1,415 words ≤ 1,423 budget), reorganized around visible obligations, earned steering, and a 4-rung deterministic ladder (`Shape & visible seams` → `Type` → `Automated check (commit hook, lint, or test)` → `Prose`).** Sharpened from "explicit dependencies" to "visible obligations" after Phase 1 showed event-bus listeners beat explicit imports (8/8 vs 4/8 on Opus) while 0/16 runs lifted a leaf-only check to the seam, matching real Planlab `unforced-step` PRs where imports were explicit but rules/states hid in leaves, flags, or unlinked switches.
- **Prefer commit- and check-time gates over mid-edit lint hooks.** Phase 0 audited 984 Planlab sessions and found `scripts/lint-edit.mjs` emitted 167 syntax findings on transient mid-merge/codemod states (159 via the shell door, 8 via `Edit`/`Write`) and 12 custom-rule findings on throwaway/probe files while 94% of findings (1,263/1,338) came after shell commands rather than `Edit`/`Write` (89). User direction (2026-12-09): commit-level hooks avoid mid-implementation noise and cover every agent harness uniformly; Planlab's changeability track receives three options informed by the door split.
- **Narrow the prose/instruction-file claim and keep the code-precedence recommendation.** Phase 1 reproduced the stale-`AGENTS.md` override on Opus 5.5 for equal-merit conventions (3/3) and its one-sentence code-precedence fix (3/3), while showing it did not reproduce when code shape was visibly better (3/3 code) or on Neon (3/3 code).
- **Keep `improve-codebase-architecture/SKILL.md` untouched (lock-managed).** `codebase-design/SKILL.md` names `deep-modules.md` (vocabulary/deletion test) and `design-it-twice.md` (exploring shapes) for it.

## Open comparisons

1. **Caller split-brain elimination and companion read selectivity**
   - **Predicate:** Next 20 `/strategic-review` and 20 `/consult` sessions on `mini2` after commit (obelisk `tool_calls` true-read predicate, stripping bash heredocs): share of reviews reading `codebase-design/SKILL.md` vs `lessons/codebase-design/steering.md` & `composition.md`; share of envoy `consult` voice sessions reading all 4 companions (`deep-modules.md`, `composition.md`, `design-it-twice.md`, `deepening.md`) unconditionally.
   - **Baseline (2026-11-16 to 2026-12-08):** `/strategic-review` (n=140): 82 read stale `SKILL.md`, 9 `deep-modules.md`, 90 `composition.md`, 110 `steering.md`. Envoy Antigravity consult voices (n=103): 99 `deep-modules.md`, 89 `design-it-twice.md`, 78 `composition.md`, 74 `steering.md`, 49 `deepening.md`.
   - **What would reverse:** If consult voices still read ≥3 unrelated companions in >70% of rounds, collapse `codebase-design/README.md` triggers into explicit negative exclusions. `strategic-review/BAR.md` has named `steering.md` itself since 2026-12-31; if reads still fall below 60% on pattern-setting PRs, find out why before adding text.

2. **Downstream cold-session steering at real Planlab scale**
   - **Predicate:** Planlab follow-up fix rate on repeating kinds (Planlab `docs/loopy/changeability` cadence, lens 12) and cold-session placement/bypass audits on newly steered Loopy families.
   - **Baseline:** Synthetic 100-file repos saturated at 6/6 across all Stage 2 arms including the original control (Phase 3), so downstream steering remains anchored to Planlab's fourth reading (typed family builders steered 4/4 cold runs where instruction-file prose did not move misplaced files).
   - **What would reverse:** If code authored under `steering.md` v2 causes repeated over-scoping of shared types in Planlab PRs (the 3/6 widened-type risk seen in Phase 3 Stage 1), tighten the `Reshape a shared type only when growth pays for every producer touched` gate into a concrete check in `## Checking it`.

---

## 2026-12-31 — A self-contained page replaces the router

**Compared:** no skill, the router with its two required lessons, and a 506-word page with the lessons optional. Opus 5.6 at high effort, graded by Neon, two runs per case. Runs and protocol: agent-experiments `runs/design-page-1231.protocol.md` (private).

| | No skill | Router and lessons | Page |
|---|---|---|---|
| Existing design cases (`codebase-steering`) | not run | 10/10 | 10/10 |
| Planlab design moments, passes of 8 | 3 | 3 | 5 |

- **The rule set beforehand was a win on two of four Planlab moments, and the page won one.** By that rule it was not shown to be better. The one win is thin: read by hand, the router's two losses were mostly points left unsaid.
- **Adopted on the user's call as no worse, shorter to read and a clearer base to change.** Do not cite this as evidence that the vocabulary improves designs.
- **Reading:** page sessions opened `steering.md` 9 times of 10 on the synthetic cases and no lesson in the Planlab moments.
- **One moment failed for every version:** a rule shaped by the example that raised it. The narrow direction was already agreed before the skill arrived. The same guidance before the first recommendation was tried next, below.
- **Edited after these runs:** "You own the engineering decisions here" came out because reviewers read the page too. A cold reader's findings then limited the next-change walk and new checks to shapes others will copy, kept compatibility for what users hold, counted a flag as a second way, and asked for a wider change to be offered rather than built.
- **Left off on purpose:** "results keep their meaning" (partial, failed and unknown never arrive as empty or success), for a comparison of its own.
- **Earlier guidance did not fix it (same day, two runs per case and version).** Resumed just before the first recommendation, the page and a pair of questions (what makes this right beneath the example; which nearby case should match and which should differ) each reached the wider rule once in two runs, against none with nothing added, and each lost one run of a second case that nothing added passed twice. The same two questions placed in the text of two real onboardings did no better on either. So neither onboarding nor the design pickup gate changed. Of 31 gated first replies since 10 December, 22 changed the brief's framing and the other 9 corrected it.
- **What would reverse it:** a design or build failure one of the two lessons would have caught, in two independent sessions, puts that lesson back in required reading.

## 2026-12-09 — Usage audit, 4-phase Opus+Neon evals, and v2 rewrite

### Corpus and predicates

- **Obelisk session index (`mini2` primary, plus `mac` and `mini`):** 2026-11-16 to 2026-12-08 (`mini2`: 962 non-envoy sessions + 103 Antigravity and 190 Codex envoy voice sessions; `mac`: 99 sessions; `mini`: 105 sessions; excluded current conversation and parallel Claude session). True-read predicate: `Read`/`view_file` tool calls matching exact paths, plus `Bash`/`run_command` reads after stripping heredocs (`<<...`) and requiring a read verb (`cat`/`sed -n`/`head`/`tail`, excluding `cat >`) on the same command segment.
- **Planlab raw session logs (Phase 0, read-only, $0):** 984 Claude Code session files on `mini2` (6.8 GB), 2026-11-02 to 2026-12-09. Hook findings extracted from raw hook attachment records (`file:line rule`); shell lint output cross-checked via obelisk.
- **Eval suites (`~/dev/agent-experiments/cases/codebase-shapes/` and `cases/codebase-steering/`):** Strict hybrid model constraint throughout (both agents and judges): **Opus** (`claude-opus-5-5` / `claude:claude-opus-5-5`) and **Neon** (`agy:gemini-4-neon` `--effort high` / `agy:gemini-4-neon-high`) only; no Fable, Sonnet, or Astra anywhere.

### Findings with receipts

1. **Direct usage vs skill invocation (`mini2` obelisk, n=962):**
   - `consult-design` / `consult-then-build` snippets: **50/56 (89%)** read `steering.md` directly.
   - `/strategic-review`: **110/140 (79%)** read `steering.md`, **90/140** `composition.md`, **82/140** stale managed `codebase-design/SKILL.md`, only **9/140** owned `deep-modules.md`. Emitted `unforced-step` in 20/140, `second-mechanism` in 34/140, `next change` in 41/140.
   - `/write-spec`: **14/18 (78%)** read `steering.md`, **4/18** `design-it-twice.md`, **1/18** `deep-modules.md`, **0/18** `composition.md`.
   - `Skill("codebase-design")` invoked only 12 times on `mini2`, 5 on `mac`, 3 on `mini`.
   - Vocabulary uptake across 962 sessions skewed heavily toward concrete steering terms (`next change` 89, `fail(s) to compile` 81, `second-mechanism` 77, `wrong path` 56, `pass-through` 54, `one declaration` 43, `unforced-step` 38, `one way` 27, `names the fix` 27) over abstract Ousterhout terms (`deletion test` 11, `deep module` 8, `illegal states` 7, `connascence` 6, `shallow module` 2, `small door` 2, `two-adapter` 1, `interface is the test surface` 0, `speculative generality` 0).
   - **Compaction rot:** of 175 non-voice sessions that read `steering.md`, **119 compacted afterwards**, only **9 re-read it**, and **65 kept editing `.ts`/`.tsx` after compaction**.

2. **Phase 0 — Loopy edit-time lint audit (984 Planlab Claude sessions, $0):**
   - 126/984 sessions met ≥1 hook finding (1,338 total; 791 custom-rule findings across 39 sessions, 662 in one test-double migration session; 0 disables naming a custom rule in tracked source; most episodes cleared in 1 round).
   - **Split by door (shell vs `Edit`/`Write`):**

     | Finding kind | After a shell command (`Bash`) | After `Edit` / `Write` |
     |---|---|---|
     | Syntax (transient mid-merge/codemod states) | 159 findings (79 sessions) | 8 findings (6 sessions) |
     | Custom rules (`loopy/`, `planlab/`, `anti-slop/`) | 768 findings (31 sessions) | 23 findings (13 sessions) |
     | Generic lint | 329 findings (53 sessions) | 53 findings (22 sessions) |

   - **False-red noise concentrated in the shell door:** 159 of 167 syntax findings (including 52 conflict-marker hits in 23 sessions and 22 duplicate declarations) plus 12 custom-rule findings in 6 sessions on throwaway/probe files (including `check-loopy-lint.sh`'s own `__check_loopy_lint_probe_*.ts`). Sessions noticed and changed workflow to dodge the hook. Meanwhile the `Edit`/`Write` door was comparatively quiet.
   - **Silent rules (0 fires in 6 weeks):** `loopy/bridge-family-interface`, `loopy/lease-row-literal`, `anti-slop/no-unknown-type-aliases`, `anti-slop/no-reduce-accumulator-copy`.

3. **Phase 1 — Code-shape physics (`cases/codebase-shapes/`, 67 Opus + 57 Neon rollouts, ~93-file TS repos):**
   - All 9 original visible/searchable cells saturated: **54/54 correct** across Opus and Neon.
   - Equal-merit conventions (bare vs `{ data }` envelope): **Opus copied the neighbour 6/6** (even against a 15/20 majority); **Neon read 24–54 calls** (vs Opus 3–6) and wrote envelope 5/6.
   - Stale `AGENTS.md` over 20/20 unanimous bare code: **Opus followed the stale file 3/3**, flipped to **3/3 code** by one sentence giving existing code precedence; **Neon followed code 3/3** and flagged the file wrong. When code was visibly better (`defineRoute` vs `router.get`), both followed code 3/3.
   - One-site rounding fix: Opus forked `formatMoneyRounded` beside `formatMoney` (3/3) leaving two ways; Neon changed all 6 exports unasked (3/3).
   - Delivery `noContact` rule (n=8 Opus): event listeners fixed sibling survey 8/8 vs explicit entry 4/8 (event name grep returned all 5 listeners together); **0/16 runs moved the rule up to the seam**.

4. **Phase 2 — Lesson ablation & v1-vs-v2 (`cases/codebase-steering/`, 5 design cases × 5 arms + control):**
   - **Control calibration (`runs/phase2-ctrl-smoke`, Neon agent + Opus judge, $0.77):** 18/18 checks passed (1/1 on every check across all 5 cases).
   - **`runs/phase2-opus-1209` (50 rollouts, Opus agent + Neon 3-pass judge, $16.14):** Binary checks saturated (`none` 17.83/18, `v1` 18.00, `v2` 17.83, `deep-modules` 18.00, `v2-and-dm` 17.83; agent $/rollout: `none` $0.24, `deep-modules` $0.29, `v2` $0.34, `v2-and-dm` $0.36, `v1` $0.38). Blind cross-family ranking (`ranking.md`, Opus + Neon judges, **90% agreement across 100 pairwise comparisons**):
     - `v2 > none`: **30/30 Opus, 30/30 Neon** (60/60 unanimous).
     - `v2 > deep-modules`: **29/30 Opus, 29/30 Neon** (58/60, 97%); `none > deep-modules` 12/12 on `design-dup-same-fact`.
     - `v2-and-dm > v2`: 18/30 Opus, 18/30 Neon; `v2-and-dm > v1`: 17/30 Opus, 19/30 Neon.
     - `v1 > v2` **12/12 on `design-tools-registry`** (6/6 Opus, 6/6 Neon) — traced directly to a real defect in draft `v2` (see below).
   - **`runs/phase2-neon-1209` (50 rollouts, Neon agent + Opus 3-pass judge, $10.82 judge):** `none` 17.00/18 (`small-interface` 0/2), `v1` 18.00/18 (`small-interface` 2/2), `v2` 17.50/18 (`small-interface` 1/2), `deep-modules` 17.50/18 (`next-change-walk` 1/2), `v2-and-dm` 18.00/18. Blind cross-family ranking (`ranking.md`, Opus + Neon judges, **71% agreement across 100 pairs**):
     - Opus judge: `v2 > none` **30/30**, `v2 > deep-modules` **28/30**, `v2 > v1` **21/30**, `v2 > v2-and-dm` **21/30** (`v1 > v2` 6/6 on `design-tools-registry`).
     - Neon judge: `v2 > none` **24/30**, `v2 > deep-modules` **27/30**, `none > deep-modules` **22/30**, `v1 > v2` 18/30 (`v1 > v2` 6/6 on `design-tools-registry`), `v2-and-dm > v2` 16/30.
     - **Combined across both agents × both judges (120 pairs per arm pair):** `v2 > none` **114/120 (95%)**, `v2 > deep-modules` **113/120 (94%)**, `v2-and-dm` vs `v2` **61/120 vs 59/120** (statistical tie at +1,058 words). **Methodological limits (from peer critique):** blind ranking measures conformity to the rubric/lesson shape by the same two model families rather than proven downstream merged-code gain (open comparison #2), and Neon judge preferred `v1 > v2` 18/30 on `phase2-neon-1209`.
   - **Defect caught by Phase 2 on draft `v2` and confirmation replay (with contamination caveat):** In `runs/phase2-neon-1209/design-tools-registry/v2-2/judge.json`, Neon copied draft `v2`'s `export const TOOLS = [...] as const` example verbatim, leaving a direct `.run()` bypass past `dispatchTool`, and draft `v2` had merged `v1`'s standalone *"A small door, and nothing else to import"* bullet into a 3-topic bullet — causing `v1 > v2` 24/24 on `design-tools-registry` across both agents and judges. Fixed in final `steering.md` (unexported `TOOLS`, capability-typed `defineTool` with `ReadCtx`/`WriteCtx` so relabelling `mutates: false` fails compilation, standalone *"A small door, and nothing else to import"* bullet).
     - **Confirmation replay (`phase2-tools-recheck-opus` $1.91 & `phase2-tools-recheck-neon` $1.01 judge, n=2 each for `v1` vs final `v2`):** Both Opus and Neon recovered to **6/6 checks on both arms (`small-interface` 2/2 on both Opus and Neon)**. Blind Opus+Neon rank on Neon recheck flipped cleanly from **0/12 to 12/12 `v2 > v1`** (6/6 Opus judge, 6/6 Neon judge, 100% agreement); on Opus recheck, `v2` won run 1 on Opus judge (2/3) while `v1` led 4/6 Opus and 6/6 Neon overall (14/24 `v2 > v1` combined across both agents, up from 0/24). **Contamination caveat:** `steering.md`'s own code example is a tools registry with `defineTool` and `mutates`, so `design-tools-registry` measures example-echoing rather than independent generalization — exclude it from future lesson-vs-lesson comparisons and do not tune the example against it again.

5. **Phase 3 — Author → Cold Next-Author join (delivery `noContact` fixture; n=3/arm leads, not rates):**
   - **Stage 1 on Opus (12 authors, n=3/arm):** `none` copied leaf checks ($0.14–$0.19, 3 files); `ask` ("make the fix hold for the next change of this kind") moved the decision once to the entry in 3/3 ($0.20–$0.23, 3–8 files); `v1` built a declared channel list and edited `AGENTS.md` in 2/3 ($0.34–$0.44, 7–11 files); `v2` built tagged-union consent + typed reachable-customer steps and edited `AGENTS.md` in **0/3** ($0.30–$0.45, 6–9 files). Caution (Opus-only, n=3/arm lead): 3/6 lesson-arm authors reshaped the shared `Shipment` type for a 5-step function.
   - **Stage 1 on Neon (12 authors, n=3/arm):** `none` already decided once at the entry (`if (!shipment.silent)`) in 3/3 (28–36 calls, 3–4 files); no Neon author under any arm reshaped `Shipment` or edited `AGENTS.md`; lesson arms added ~6 files of registry/helper machinery (9–10 files, 48–56 calls) to a 5-step function.
   - **Stage 2 on Opus (24 cold runs + 12 controls) and Neon (15 cold runs: 3/arm + 3 control):** Saturated **6/6 on every tree on Opus** (including original control with and without field comment) and **3/3 on every tree on Neon**. On Neon, any earlier fix cut tool calls by ~1/3 (18–26 vs 34–38 on the untouched control, where Neon fixed SMS and survey unasked), while lesson arms were no cheaper to build on than `none`/`ask`. Synthetic 100-file repos cannot prove downstream cold-session steering.

### What changed, cuts, and guards

- **`claude/.agents/.skill-lock.json`:** Removed `codebase-design` (unpinned from Managed).
- **`claude/.claude/skills/codebase-design/SKILL.md` (851 → 90 words):** Replaced stale managed copy with thin owned router pointing to `~/.config/lessons/codebase-design/steering.md` (required, skippable when a caller names a single companion) and `README.md` (explicitly naming `deep-modules.md` and `design-it-twice.md` for `improve-codebase-architecture`). Deleted duplicate `DEEPENING.md` and `DESIGN-IT-TWICE.md`; updated `agents/openai.yaml` description; added `DESIGN.md` and `EVIDENCE.md`.
- **`lessons/.config/lessons/codebase-design/steering.md` (1,423 → 1,415 words):**
  - Added visible-obligations root test (sharpened from "explicit dependencies" after Phase 1 + user review), earned-steering gate with shared-type reshape caution and one-off code pair, explicit-state (`Run` tagged union) example, capability-typed `defineTool` (`ReadCtx`/`WriteCtx`) with unexported `TOOLS` behind `dispatchTool`, forked-owner caution on one-caller fixes, narrowed prose rung with explicit code-precedence wording, and collapsed 4-rung deterministic ladder favoring commit/check gates over mid-edit hooks.
  - **Cuts made to stay under 1,423-word budget:**
    - Removed `export const MUTATING` from tool example (guarded: external mutation / ad-hoc auth checks outside `dispatchTool`; bring back only as a read-only query if UI metadata examples need it).
    - Cut standalone "fires at the edit" rung in favor of commit/check-time automated checks (guarded: mid-implementation noise on transient states; bring back only if a future harness supplies noise-free edit-time checking the user wants).
    - Trimmed prose phrasing across `## Earned steering` and `## The bar` without dropping any principle or check.
- **`lessons/.config/lessons/codebase-design/README.md` (254 → 151 words) & `lessons/.config/lessons/README.md` (475 → 364 words):** Single companion routing table in `codebase-design/README.md`; `steering.md` promoted to sole required read.
- **Callers updated & deduplicated:** `claude/.claude/skills/strategic-review/BAR.md`, `claude/.claude/skills/consult/VOICE.md`, `claude/.claude/skills/write-spec/SPEC-BAR.md`, `claude/.claude/skills/go-cli/MAINTAIN.md` (removed contradictory triggers and duplicated 4-companion menus).
- **Docs updated:** `docs/agent-skills.md`, `docs/skill-customizations.md`.

### Verification

- **By running:**
  - `tsc --noEmit --strict --target es2022 --module esnext` on all `steering.md` TypeScript snippets, including `@ts-expect-error` confirming relabelling `exportTool` as `mutates: false` fails compilation (`EXIT: 0`), independently reproduced by the peer Claude session.
  - `skill-sync && skill-sync --check`: exited 0 (`codebase-design` 90w, `steering.md` 1,415w, `lessons/README.md` 364w, `codebase-design/README.md` 151w, all callers under budget).
  - `make restow` + dotfiles test suite: `test_skill_sync.py` OK, `stow-reach.test.zsh` 7/7, `test-doc-check.sh` 26/26, `test-repos-map.sh` 2/2, `test-pr-context.sh` 59/59, `test_claude_planlab_overlay.py` 54/54.
  - Phases 1–3 evals + `design-tools-registry` confirmation replay (Opus + Neon only) as recorded above.
- **By independent fresh-reader pass (`prompt-engineering/SKILL.md` + `COLD-READER.md` on all 8 touched surfaces + 3 cold scenarios):**
  - Caught and fixed: (1) missing `EVIDENCE.md`; (2) three-way trigger contradiction between `BAR.md`, `SPEC-BAR.md`, `SKILL.md`, and `README.md`; (3) duplicated 4-companion menu across 4 files; (4) exported mutable `MUTATING` `Set` and bypassable boolean tag in `steering.md` tool example plus `tools/index.ts` barrel clash; (5) Scenario A qualifier for `improve-codebase-architecture`; (6) `isPool` → `isBatch`, `testability boundary` → `test seam`, stale `openai.yaml` description.
- **By peer landing check (Claude pane):** independently compiled the landed tool example + relabel probe, tightened Rung 4's code-precedence sentence, supplied the Phase 0 door split and Phase 3 Neon Stage 1 rows.
