# Bundled skill visibility

Claude maintains the bundled artifact skills and their supporting files.
`claude/.claude/settings.json` owns the selection: artifact design and
diagramming are model-invocable; dataviz and deep-research are
user-invocable only. The other bundled skills have explicit `off` overrides.
`/ship` and `/steward` are off through `CLAUDE_CODE_DISABLE_SHIP=1` in the
settings' `env`, which turns off both: planlab's `pl-pr` and `pl-land` do
that work. Built-in prompt commands and doctor remain manual-only, matching their
availability under the global kill switch.

`slides`, `whiteboard` and `design` stay off although the Artifact types they
accompany are in use: each type (Slides, Whiteboard, Design, Data, …) ships its
own instructions, which arrive when Claude starts an artifact from it, so a
deck, board, UI mockup or dashboard needs no bundled skill. No setting turns
one type off, and an unused type costs nothing: the list of types arrives only
when Claude starts an artifact. One switch here has a side effect: Docs and Sheets are filled through the
claude.ai Claude Docs connector, and the settings keep every claude.ai
connector out.

`eval-builder` is off with `code-review`, the skill it tests.
`computer-use`, which works native Mac apps by screenshot and click, is
manual-only.

## Settings boundary

`disableBundledSkills` stays false. The global switch removes bundled skills
before `skillOverrides` can enable them; it has no per-skill exemption.
`CLAUDE_CODE_DISABLE_BUNDLED_SKILLS=1` has the same effect.

Overrides use exact skill names, including for personal skills; they are not
scoped to the bundled source. Use the canonical `code-review` name to hide
that bundled skill; `review` belongs to our personal skill. Plugin skills
are controlled through plugins and can be invoked by their qualified name.

`dataviz` stays out of the model's skill listing until invoked with
`/dataviz`. The upstream artifact instructions can still mention it —
artifact-design can direct Claude to dataviz when a feature flag is enabled —
but that reference does not bypass the manual-only override. Feature-gated
skills remain subject to their upstream availability gates even when an
override permits invocation.

`/deep-research` (fan-out search, three-vote claim checks, a cited report)
runs only through the Workflow tool, so it exists only in a session launched
with workflows on:

```bash
claude --settings '{"disableWorkflows":false}'   # then /deep-research <question>
```

Its override is `user-invocable-only` rather than `off`, since `off` would
hide it from that launch too. Denying `Workflow` by name in such a launch
keeps the command but not the pipeline: the model runs a few plain searches
inline instead.

## Tools and claude.ai skills

Every tool definition and every listed skill rides on each request, so the
global settings also cut what this setup never uses:

- **Tools:** a bare name in `permissions.deny` removes the tool's definition;
  a scoped rule such as `Skill(name)` only blocks calls and saves nothing.
  `disableWorkflows` removes `Workflow` (about 23K characters) with every
  workflow command.
  `ListAgents` is denied beside `SendMessage`, since it only finds sessions
  to message, and `SendToProject` with `SendToProjectContext`, since no
  work here goes to a claude.ai project. `Agent(<type>)` in the deny list
  drops that agent type from the listing (`Agent(Plan)`, with plan mode's
  tools denied too, and the catch-all `Agent(claude)`).
- **The `REPL` form:** some auto-mode sessions carry two tools, `REPL` and
  `Poll`, and call Bash, Read and the rest from inside a script (first seen
  2026-12-26 on 2.1.358, on one account of two tried). Hooks that check a Bash
  command before it runs still fire there. Compare inventories of the same form.
- **Built-in plugins:** `enabledPlugins` turns one off by its `@builtin` id.
  `claude-platform@builtin` is off: it adds a Claude API docs server whose
  instructions send Claude to it whenever Claude or Anthropic comes up.
- **Kept on purpose:** `ScheduleWakeup` is the fallback heartbeat while
  background agents run; denying it left sessions inventing their own waits
  (`lessons/.config/lessons/agent-tooling/usage-lessons.md`). Artifacts and
  Remote Control stay on. Artifacts are the largest per-request item, in
  one of two forms that Claude Code picks and no setting does: the
  `claude-artifacts` MCP server (seven tools on every request, about 19K
  characters, plus about 3K of server instructions; the rest are deferred
  names), or one `Artifact` tool (about 39K characters). Sessions of every
  kind now get the server. The server's `guide` tool
  carries the design and diagram guidance, so the two artifact skills are
  listed only beside the `Artifact` tool.
  `enableArtifact: false` removes the tool; whether it removes the server is
  undocumented and untested. The `statusline-setup` agent stays
  because `/statusline` works by starting it: an agent type has no
  user-only mode, and denying it breaks the command. The built-in easel
  mod's chart tool stays too; `/config` turns automatic charts off.
- **claude.ai skills:** `syncClaudeAiSkills: false` keeps the account's
  claude.ai skills (office formats, desktop browser and computer use,
  `skill-creator`) out of every session, and `syncClaudeAiPlugins: false` does
  the same for plugins. At launch Claude Code moves copies already synced into
  `claude/.claude/skills/.trash/`, which Git ignores and Codex skips as a
  hidden folder; re-enabling sync downloads fresh copies instead of restoring
  them.

## Upstream ownership and upgrades

Keep bundled skill names out of the personal skill directory: a personal copy
shadows the native one.

After a Claude Code upgrade, run `/audit-claude-config` in this repository
(`.claude/skills/audit-claude-config/`). It reads the changelog since the last
audit, measures what a session carries against a stock one and what sessions
on every machine used, checks keys against the docs, and proposes changes for
the user to decide; its `LEDGER.md` keeps the last audited version and what
the user chose to keep. Headless probes miss interactive-only tools, plugins
and skills such as `/ship`, so the audit also sizes an interactive session's
transcript.
Overrides for names an upgrade stopped shipping stay: they cost
nothing and hold if the name returns. Unlisted names default to `on`; there
is no supported bundled-only wildcard or allowlist. The `/skills`
menu saves overrides to project-local settings, so use the global file for
machine-wide policy.

## Verification

In a fresh session, confirm the artifact skills use the bundled source and no
personal artifact-design directory exists. Check that unwanted skills are off,
`/dataviz` remains manual-only, `/deep-research` appears only in a
workflows-on launch, and personal `/review` plus project overrides still
work. A skill-loading check should
confirm native artifact-design instructions load without publishing an artifact.
For a headless check, opt that process into artifacts with
`CLAUDE_CODE_ARTIFACT=1`; the SDK default otherwise withholds the Artifact
tool and its dependent skills. Keep that opt-in local to the check.

References: [skill overrides](https://code.claude.com/docs/en/skills#override-skill-visibility-from-settings),
[skill precedence](https://code.claude.com/docs/en/skills#where-skills-live).

## Codex controls

Codex discovers runtime-owned `~/.codex/skills/.system/`, plugin skills,
and shared personal skills. It skips hidden folders such as `.trash/`, but
loads whatever sits in the shared tree's `synced/` cache — with claude.ai sync
on, one copy per organization/account, without Claude's active-account
selection
([claude.ai skill syncing](https://code.claude.com/docs/en/skills#where-synced-skills-load)) —
so the policy keeps that cache excluded.
The Codex bundled switch covers only `.system`. The tracked policy supplies the
selection and `skill-sync` derives
[local-skill configuration](https://learn.chatgpt.com/docs/build-skills#enable-or-disable-local-codex-skills)
from it; `docs/agent-skills.md` § Synchronizing Codex invocation owns that
contract.

The exact-path design rests on Codex CLI 0.154.0 behaviour, verified against
the installed CLI and its
[configuration implementation](https://github.com/openai/codex/blob/main/codex-rs/config/src/skills_config.rs):

- Path selectors expand `~` and resolve symlinks, but folder, subtree and glob
  exclusions are unsupported — a folder override leaves the skill visible, so
  exclusion roots are enumerated into files.
- The name selector matches every same-named copy; use it only when all copies
  should be disabled.
- `[skills.bundled]` with `enabled = false` removes the `.system` skills while
  preserving the shared tree, with no per-skill exemption: `enabled = true`
  cannot restore a skill whose system root was excluded.
- Strict validation rejects a per-skill invocation policy in `config.toml`.

[Plugin enablement](https://learn.chatgpt.com/docs/config-file/config-reference)
uses `[plugins."plugin-name@marketplace-name"]` with `enabled = false`, or
the plugin browser. This controls the plugin's capabilities, including its
MCP servers; use a skill rule when the tools should remain available.
Workspace-managed enablement can override local plugin choices.

## Verifying Codex visibility

Verification has separate boundaries:

- `skill-sync --check` checks generated files against policy, without writing.
- `codex debug prompt-input` renders that CLI's default catalog without a
  model request. Manual-only and disabled skills should be absent.
- App-server `skills/list` reports availability: manual-only skills remain
  enabled; excluded copies can still appear here with `enabled: false`.
- A fresh desktop process must supply a catalog with the same exclusions;
  manual invocation needs its own check. A CLI probe does not establish either.

Use a temporary `CODEX_HOME` or process-local `-c` flags for experimental
overrides. Keep verification tied to the executable and configuration used.

The saving is each hidden skill's name, description, and path
([progressive disclosure](https://learn.chatgpt.com/docs/build-skills)); a
running conversation keeps what it already has, so measure in a fresh session.

### Catalog measurement

Capture the same prompt, model, working directory, and CLI version before and
after changing policy:

```bash
codex debug prompt-input 'Skill catalog measurement' > /tmp/skill-prompt.json
```

Count the `### Available skills` portion of the `<skills_instructions>` text,
ending before `</skills_instructions>`, as text rather than JSON escaping.
`tiktoken` with `o200k_base` gives a reproducible estimate, not the serving
model's exact usage. Catalog budgeting can change description lengths, so
compare emitted text rather than subtracting file sizes. The result is a
share of skill context, not of the model window.
