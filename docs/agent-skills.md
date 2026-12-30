# Agent skills: shared by Claude Code and Codex

**Claude Code and Codex use the same personal skill directory.** Real skill
files live in `claude/.claude/skills/`; both agents and the Skills CLI resolve
to that directory. A Claude-only installation is therefore visible to Codex
without a second installation or a per-skill link.

```text
claude/.claude/skills/          # shared source of truth, stowed to ~/.claude/skills
claude/.agents/skills           # symlink → ../.claude/skills; stowed to ~/.agents/skills
claude/.agents/.skill-lock.json # CLI's global lock, stowed to ~/.agents/.skill-lock.json
~/.codex/skills/.system/        # Codex-owned bundled skills; runtime-owned and separate
.claude/skills/                 # repo-local skills, shared via .agents/skills → ../.claude/skills
```

`~/.claude`, `~/.codex`, and `~/.agents` remain real directories. The personal
skill tree and lockfile are linked into the repo. Claude's claude.ai skill
cache, `synced/` and the `.trash/` it moves copies into while sync is off
(`docs/bundled-skills.md`), sits in the linked tree and is ignored by Git;
other runtime state stays outside it.
`make install` / `make restow` enforce that boundary; see [Stow layout](stow-layout.md).

[Codex discovers `~/.agents/skills` and follows symlinked skill folders](https://learn.chatgpt.com/docs/build-skills#where-codex-loads-local-skills).
[Claude discovers `~/.claude/skills`](https://code.claude.com/docs/en/skills).
Keep Codex's `.system` separate: it has its own lifecycle and can contain
same-named bundled skills, such as `skill-creator`. Personal availability is
shared; invocation controls and compatibility with agent-specific tools remain
agent-specific. Plugin skills belong to their plugin managers, outside this tree.

## Installing and updating

Use the [Skills CLI](https://github.com/vercel-labs/skills) with the two intended
agents explicitly selected:

```bash
npx skills@latest add <owner/repo> --skill <name> -g -a claude-code codex -y
npx skills@latest update -g -y
```

Global scope matters: a bare noninteractive update inside a repo can select
project scope. `update` reinstalls for every detected agent and has no
agent-selection flag, so an installation limited to Claude and Codex uses the
explicit `add`. `update` checks upstream hashes and does not repair local
drift: to restore a missing managed skill, repeat its `add` with the source in
the global lockfile; `make install` restores the tracked bodies and lockfile
without a network install.

**The CLI must see one directory.** Claude's skill path and the canonical
store resolve to the same place, so the CLI keeps a real skill directory
instead of replacing it with an agent link. Keep that equality when changing
the Stow layout.

Before an update, check `git status`; afterward, review the skill and lockfile
diffs together and run the invocation sync below. A successful update summary
is insufficient: every managed skill needs a resolving upstream `skillPath`,
and a renamed or retired path is skipped. Reinstall a confirmed rename under
its current name, then reconcile references. Keep custom forks out of the
lockfile, because updates replace them; `skills remove` deletes skill files as
well as tracking, so stop managing a retained fork by removing only its
lockfile entry.

### Skills with engines

The Skills CLI replaces skill files; it does not upgrade global packages or
applications, and a matching skill hash says nothing about engine currency.
An upgrade pass therefore updates each engine too: check the active executable
with `type -a`, resolve the current release from its owner, update through its
existing package manager, and verify both the version and a small functional
probe. Report skill and engine results separately, including any deferred
engine update and why.

- **Obelisk:** a customized skill whose pnpm-owned `@obelisk-apps/cli` has
  its own release stream. Its `.upstream/PINNED.txt` owns the upgrade
  procedure; `docs/skill-customizations.md` owns what to preserve.
- **Externally linked skills** (a symlinked folder in `ls -l
  claude/.claude/skills`): the link's owner updates skill and engine together
  — the owning `~/dev` project's release or install. Preserve the link. A tracked
  link into a `~/dev` project is relative to the skills directory, so it
  resolves under either machine's home; the owning project's `make skills`
  writes it that way. terminal-browser's skill is unwanted, but its own
  `setup` and `upgrade` write the link back as an absolute path, so the path
  stays gitignored and its `off` override keeps a rewritten link hidden.
- **gh:** Homebrew owns the CLI on each machine (`brew upgrade gh`). Check
  access with `gh event subscription list`. An empty list means the account
  can list subscriptions. Verify delivery on a PR with running checks using
  the [one-shot listener](../claude/.claude/skills/gh/references/events.md).
  Read the checks once the stream attaches and after each event. A suite
  finishing can leave others pending. If access fails or the stream times
  out, read the PR directly before reporting its state.
- **Engines inside the skill:** `find-docs` runs `ctx7@latest` through the
  package manager (`pnpm dlx` here), so the skill update is the whole upgrade.
  It prefers an installed `ctx7`, which here is our wrapper
  (`scripts/.local/bin/ctx7`): it adds the API key and runs the same
  `pnpm dlx ctx7@latest`, so there is no copy to upgrade.
- **agent-browser:** one global installation, owned by pnpm. The managed
  `SKILL.md` is a discovery stub; the installed CLI serves the working guides
  (`agent-browser skills get core`), so upgrading the stub alone updates
  neither the guides nor the browser engine. Run the commands below, exercise
  open → snapshot → click in a fresh named session and close it. Remove
  any npm-global duplicate `type -a` shows from its Node prefix. The CLI is
  not in twin's manifest, so neither `twin sync` nor a pull carries it: run
  the same commands and probe on every machine (`ssh mac`, `ssh mini`,
  mini2), pinning the version the first machine installed.

```bash
agent_browser_version="$(pnpm view agent-browser version)"
pnpm add -g "agent-browser@$agent_browser_version"
agent-browser skills get core
agent-browser install
agent-browser --version
type -a agent-browser

# The observation and the final snapshot should both show "Done".
(
  set -e
  session="upgrade-$$"
  probe_browser() { agent-browser --session "$session" "$@"; }
  trap 'probe_browser close' EXIT
  probe_browser open 'data:text/html,<button onclick="this.textContent=&quot;Done&quot;">Go</button>'
  probe_browser snapshot -i
  probe_browser click @e1 --observe
  probe_browser snapshot -i
)
```

On Chrome, `--observe` reports what changed after the action. A deferred
render can land later. If the expected result is missing, wait for its
text before taking another snapshot.

## Shared procedures, global rules, and composed skills

`find-docs` is the upstream source of truth for documentation lookup;
`agents/.agents/rules/context7.md` holds only a pointer to it, by file path.
The rule alone routes library questions to the skill, so a global
`user-invocable-only` override keeps its 131-word description out of every
request: in a December 2026 spike, sessions with the skill hidden read it
through the rule on every library question, as sessions with it listed did.

Global rules live in `agents/.agents/rules/`. `skill-sync` projects them
according to `scripts/.local/share/dotfiles/rules.yaml`:

- **Claude Code** reads relative symlinks in `claude/.claude/rules/`.
  `claude/.claude/CLAUDE.md` stays empty.
- **Pi** gets the same rules via `pi/.config/pi/global-rules.md` and
  `pi-setup` (`docs/pi.md`).
- **Antigravity CLI** gets the interactive rules plus a pointer to the
  Planlab overlay in `agy/.gemini/config/AGENTS.md`.
- **Codex** gets that pointer and the shared documentation and scoping
  rules in `codex/.codex/AGENTS.md`. Headless envoy voices do not need
  the interactive rules.

Planlab-only rules live in `scripts/.local/share/dotfiles/planlab-rules/`.
The [overlay](planlab-overlay.md) reads them at launch in the order
listed in the adjacent `planlab-overlay.toml`. Editing that text needs
no `skill-sync`.

`grill-with-docs` composes `grilling` with `domain-modeling`; the upstream
`grill-me` alias adds nothing beyond `grilling`, so it is not installed. When
updating a composed skill, check its named skill dependencies as well as its
file hashes.

## Controlling invocation

### Claude controls

Which control to use depends on **who owns the file**:

- **Skills owned here:** frontmatter. `disable-model-invocation: true` makes a
  skill user-invoked only and removes its description from Claude's model
  context; `user-invocable: false` is the inverse (Claude-only). The
  description takes the shape of how the skill is reached, a menu label for a
  typed one:
  `claude/.claude/skills/prompt-engineering/AGENT-DOCS.md` § Skill descriptions.
- **Skills you don't own:** `skillOverrides` in `settings.json`. Editing the
  frontmatter of a **CLI-managed** skill (anything in the lockfile) is a fork
  that `skills update` silently reverts; an override sits outside the file.

```jsonc
// claude/.claude/settings.json
"skillOverrides": { "dataviz": "user-invocable-only" }
```

The override states and what each hides are in
[Claude's docs](https://code.claude.com/docs/en/skills#override-skill-visibility-from-settings).
Global overrides go in `claude/.claude/settings.json`; a project-local entry
in `.claude/settings.local.json` binds only inside that repo. Plugin skills use
plugin controls. Bundled-skill policy and upgrade checks: `docs/bundled-skills.md`.

**Never put a skill in `permissions.deny`.** Deny gates _execution_, not
visibility: the description still costs context, the model still tries and
gets blocked, and you lose your own `/skill` invocation too. Deny is for tools
(e.g. `NotebookEdit`), not skills.

### Synchronizing Codex invocation

Edit personal skill sources through `claude/.claude/skills/` and repo-local
sources through `.claude/skills/`. Their `.agents/skills` aliases expose the
same files to Codex. An external folder symlink points to its owning project's
source; review and commit changes there.

After changing skills, global invocation overrides, or the Codex policy—and
after skill or Codex runtime updates (either can overwrite metadata), or
restoring dotfiles on another machine (generated paths reflect the local
cache)—reconcile the derived files and commit them with the policy:

```bash
skill-sync
skill-sync --check
```

`scripts/.local/share/dotfiles/skill-policy.yaml` owns Codex-only policy and
names the Claude settings to read. What Codex ends up with:

- **Manual-only:** a skill with `disable-model-invocation: true`, a global
  `user-invocable-only` override, or a `manual` entry in the manifest stays
  invocable but leaves Codex's default catalog, through
  `policy.allow_implicit_invocation: false` in its `agents/openai.yaml`; an
  `on` override does not lift it. Removing a path from `manual` stops
  managing it, so restore or remove its generated field when retiring that
  override.
- **Disabled:** a global `off` override, a `disabled` entry, or a skill under
  `exclude_roots` (the Claude cloud cache) becomes an exact-path entry in the
  marked final block of `twin/.config/twin/codex/shared.toml`, the source each
  machine's `~/.codex/config.toml` is rendered from; the block reaches Codex
  at the next `twin dotfiles apply` (`docs/twin.md` § Codex config).
  Hand-edited settings go before that block, which must remain last.
- **Project-local settings stay local**, and `name-only` has no Codex
  equivalent.

The same command audits shared broadcast documents:
`scripts/.local/share/dotfiles/documents.yaml` lists each source and the
checkouts that carry a verbatim copy. Default `skill-sync` and `skill-sync --check`
check those destinations read-only, reporting drift without mutating external
checkouts or failing dotfiles checks; run `skill-sync --documents` to copy them.
A checkout behind its tracked upstream (`@{u}`) is skipped when upstream already
holds the exact bytes, so stale main checkouts are not dirtied after a doc lands
from a worktree or another machine. A scope flag runs only the job it names
(`skill-sync --help`). The trap: `--skills-dir` alone on the shared tree
translates frontmatter without the policy manifest, so it can restore an
automatic default despite a global manual-only override; use the default run
for personal-skill maintenance. Runtime metadata stays outside Git; external
destinations are reported for review and commit in their owning repositories.
`docs/bundled-skills.md` owns the visibility checks and measurement method.

## The size budget

`skill-sync` also holds every skill owned here (neither in the lockfile nor a
folder linked from another project), and every lesson file, to its size,
recorded in
`scripts/.local/share/dotfiles/skill-budget.yaml`. Skills grow one review
finding at a time, each addition looking cheap where it lands, so the
records only move down: `skill-sync` lowers one as its skill shrinks, and
`--check` fails growth. An addition replaces something, or its record is
raised by hand with a comment saying why, where review sees it.

- **Two sizes per skill, one per lesson:** the `SKILL.md` body, and a total
  that adds the Markdown files beside it, its `EVIDENCE.md` and `LESSONS.md`
  excepted. A
  brief template another model is sent counts like the body, and text moved
  into a companion is not a cut.
- **A new skill** is recorded on its first sync once its body fits
  `body_words`.
- **Descriptions** fit their invocation: a model-invoked one sits in context
  every turn, a manual one is a menu label
  (`claude/.claude/skills/prompt-engineering/AGENT-DOCS.md` § Skill
  descriptions).
- **Skills owned elsewhere** are audited, not failed: `skill-sync` prints a
  linked or managed skill whose visible description passes the limit, and
  the words of every description the model sees each turn. A linked skill
  is shortened in its owning project; a managed one through
  `skillOverrides`.

## Ownership tiers — who may edit a skill, and where a lesson goes

Each directory under `claude/.claude/skills/` has an ownership tier that
decides where an improvement is allowed to land. The lockfile
(`claude/.agents/.skill-lock.json`) identifies managed skills; `.upstream/`
or an entry in `docs/skill-customizations.md` identifies a customization.

| tier | tell | edit policy | where our own lessons about it go |
|---|---|---|---|
| **Managed** — installed from upstream and kept current (`writing-for-agents`, `find-docs`, …) | in the lockfile, no `.upstream/` | never edit the body; `skills update` reverts it silently. Behaviour changes go through `skillOverrides` (above) | a lesson under `lessons/` that the consuming skill points at (`agent-tooling/usage-lessons.md` is the rulebook's companion) |
| **Customized** — upstream-derived with local changes (`obelisk`, `tailwind-best-practices`) | a pin or documented provenance and local changes; absent from the lock | edit freely; upgrade by hand, using `PINNED.txt` and `LESSONS.md` where present | in the skill's own lessons and body |
| **Original** — ours (`review`, `consult`, `improve-tool`, `handoff`, …) | authored here, no managed upstream | edit freely | in the body, or in a lesson when several skills share the rule |

**`rex` belongs to Rex.** `rex skill setup`, or the app's `Install Rex for
Agents`, writes a stub whose guide comes from the installed CLI, and adds a
`SessionStart` hook through `~/.claude/settings.json`, which is the tracked file:
a later Rex can change both, so review and commit that diff as for a managed
skill, and never edit the stub. `~/.codex/hooks.json` is gitignored, so Codex's
hook needs `rex skill setup` on each machine.

### Where a writing guideline lives

Guidance for writing agent-facing text is layered, and the layer decides the
file:

```
claude/.claude/skills/prompt-engineering/   original — the house rules every model-facing
                                            text is held to, and the pass a review runs
                                            (user-invoked only); AGENT-DOCS.md for
                                            skills, TOOLS.md for tools
claude/.claude/skills/write-prompt/         original — the procedure for new text
claude/.claude/skills/revise-prompt/        original — the procedure for changing text: the
                                            polish, a failure's repair, a finding's fold
claude/.claude/skills/writing-for-agents/   managed — reached only for SKILL-MECHANICS.md
                                            (frontmatter, invocation, routers); its
                                            general rules are folded into the rulebook
lessons/.config/lessons/agent-tooling/      ours — what measured sessions added on top:
                                            examples over prose, answer in the engine,
                                            cold readers, the doctrine gap
claude/.claude/skills/<skill>/SKILL.md      the skill-specific gist + pointers up the stack
```

A reader that judges and does not edit (a reviewer, a consult voice, a cold
reader) is sent to `prompt-engineering/SKILL.md` by path, never to
`revise-prompt`: it needs the bar, not a procedure that edits, and Claude
reviewers sent to `revise-prompt` reached the rules behind it 1 time in 24.
The rulebook is user-invoked only, so a pointer names its path; the Skill
tool refuses it. Its evidence log's open comparisons say what would reverse
this.

A general rule about *how to write any agent-facing document* goes in the
rulebook (original, editable) — including one a project's house guide
discovers, which keeps only the instance; one that only measured sessions
could supply goes in the lesson; never into `writing-for-agents` (managed). A
rule about *one skill's* domain goes in that skill. Lessons are not skills — no
frontmatter, not invokable, reached only by a pointer — and
`lessons/.config/lessons/CLAUDE.md` carries the conversion rules between the
two forms.

### The rulebook and its upstream sibling — how they stay in sync

`prompt-engineering/SKILL.md` is ours and the **one home** for general writing
rules; `writing-for-agents/` (from `mattpocock/skills`) is reached only for
`SKILL-MECHANICS.md`. Rules flow one way: the sibling's body is never edited,
so an update can only carry rules the rulebook has not judged yet. Each sync
records the upstream folder hash and its verdicts as the newest entry in
`prompt-engineering/EVIDENCE.md`; whatever upstream adds after that entry is
unreviewed.

**The sync, monthly or when a pass on the rulebook runs:**

```bash
S=claude/.claude/skills/writing-for-agents
BEFORE=$(git log -1 --format=%h -- $S)              # last synced state
npx skills@latest update writing-for-agents -g -y
git diff $BEFORE -- $S                               # the upstream delta, read whole
```

Triage every hunk into one bin and write the verdicts into
`prompt-engineering/EVIDENCE.md` with the new folder hash from
`~/.agents/.skill-lock.json` (an empty delta is recorded too):

1. **Graduate** — a general writing rule new or sharper than the rulebook's.
   Rewrite it into the section it belongs to (a house rule, a companion file,
   or a step of `write-prompt` or `revise-prompt`), never pasted, then run
   the rulebook's pass on what changed: an upstream addition is a reason
   to be better, not longer.
2. **Mechanics** — frontmatter, invocation, or routers. Nothing to do;
   `SKILL-MECHANICS.md` is read directly.
3. **Covered or rejected** — already carried, or contradicting a measured
   lesson or an owner decision. One line saying which, so the next sync does
   not re-judge it.

Commit the sibling's update and the rulebook's change separately, so the
upstream delta stays readable in history. Close with the pointer check: every
hit should name `SKILL-MECHANICS.md` or the ownership rules above, and one that
sends a reader to the sibling's body for a general rule is a pointer the fold
missed.

```bash
grep -rn "writing-for-agents" --exclude-dir=.git . | grep -v "skills/writing-for-agents/"
```

**Another author's writing guide** (a gist, someone's fork of the sibling)
goes through the same three bins, once, instead of being installed beside
the rulebook. Test a candidate whose value is a claim about what agents do
before it graduates, and record the verdicts as one entry in
`prompt-engineering/EVIDENCE.md`; the agent-prose entry (2026-11-05) is the
worked example.

## Reflecting on recent work

Use [`/reflect`](../claude/.claude/skills/reflect/SKILL.md) in Claude or
`$reflect` in Codex to discover what deserves attention across manual and
driven sessions. It defaults to the past month. For example, try
`/reflect last six weeks, especially how I learn`. Each pass samples
sessions before searching by topic so earlier recommendations don't
steer discovery. For driven work, it reads the batch log beside the
driver's transcript. It reads earlier dated **Workflow reflection**
reports and your replies before asking about ambiguities that would
change its advice. It stops at recommendations.

When you already have a symptom, a habit, a tool or an outside idea in mind,
use [`/improve-tool`](../claude/.claude/skills/improve-tool/SKILL.md).
Both skills share the same evidence guides and run on request.

## Agent experiments

Use `~/dev/agent-experiments` to test how a change affects an agent's work,
including what a fresh implementer does with advice or an unfamiliar API.
Start with `~/dev/agent-experiments/docs/experiments.md` for saved work,
study design and model choice. Its README covers fixtures and isolation.
For a runtime regression, follow `improve-tool/EVALS.md` to replay the
original request. Include a follow-up when the next change matters.
Use real sessions for a driver that runs overnight (`drive-session/DOGFOOD.md`),
and a fork of one to test a single decision late in it or after a compaction
(`~/dev/agent-experiments/docs/turn-replay.md` § 5).

Use saved evidence or a pilot to test uncertain measures. Propose what would
justify the change. Agree on scope, workers and judges before spending.
Name the providers receiving private content from
the fixture, answers and any nested calls. Keep the frozen inputs on mini2.
Live stack replays use the owner's home and need separate preflight checks.
The installed CLI is shared across arms. Comparing skill texts cannot prove
a change to the binary.

Two readings decide what a result means. A case the revision before a fix
also passes shows only that the harness did not reproduce the mistake at
that run count. A rare failure needs more runs before it reads as a rule
the current model no longer needs. A case that checks only how the agent
worked passes runs that got the answer wrong, so every case names its
outcome. The first replay, over obelisk's own lessons, is in its
`LESSONS.md`.

## Bundled skills

Claude owns bundled skill bodies and supporting files. Keep them upstream;
a personal copy with the same name shadows the bundled version and prevents
updates from taking effect. Selective enablement, manual invocation, and
upgrade checks: `docs/bundled-skills.md`.
