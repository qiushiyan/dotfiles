---
name: audit-claude-config
description: Audit the global Claude Code configuration after upgrades.
disable-model-invocation: true
---

# Audit the global Claude Code configuration

Claude Code ships often, and each release can rename a setting, change how
one is read, or add a tool, skill, plugin or MCP server that rides on every
request. This audit finds what changed since the last one and what in the
configuration no longer earns its place, then applies what the user approves.

The configuration is `claude/.claude/settings.json` (keys, `env`,
`permissions.deny`, `skillOverrides`, hooks, plugins), the personal skills in
`claude/.claude/skills/`, the mods named in `CLAUDE_CODE_PLUGIN_DIRS`, and the
global rules in `agents/.agents/rules/`, which every session loads. The intent
behind it — keep each request lean, cut what goes unused — is in
`docs/bundled-skills.md`; read it before judging anything. Other keys are
explained where their feature is documented: `grep -rn <key> docs/` finds the
reason a value was chosen.

**Done:** every claim in the report carries its evidence (a changelog version,
a doc URL, a usage count or a measured size); the user has decided each
proposal; the approved changes are committed, the inventory re-measured, and
`LEDGER.md` updated. Until the user decides, change nothing in the
configuration, the docs or this skill.

## 1. Baseline

Read `LEDGER.md` for the last audited version and the items kept on purpose.
`claude --version` gives the installed one. The changelog is
`$CLAUDE_CONFIG_DIR/cache/changelog.md`, newest first; read every line between
the installed version's heading and the last audited one's, skipping fixes
(many carry a prefix such as `[VSCode]` or `Windows:`):

```bash
awk '/^## <installed>/{on=1} /^## <last-audited>/{exit} on && !/^- (\[[^]]*\] |[A-Za-z ]+: )?Fixed/' "$CLAUDE_CONFIG_DIR/cache/changelog.md"
```

Then grep the entries older than the last audit for each top-level key, `env`
name and `permissions.deny` entry the settings set, together with
`renamed|deprecated|removed|no longer|how .* is read`. A key missing from the
docs can still be read: `grep -c -a <key> "$(readlink -f "$(which claude)")"`
counts it in the binary.

## 2. Measure

```bash
S=<this session's scratchpad>/audit; mkdir -p "$S"
python3 -I .claude/skills/audit-claude-config/scripts/inventory.py "$S" <session-id> > "$S/inventory.txt"
.claude/skills/audit-claude-config/scripts/usage.sh <session-id> > "$S/usage.json"
diff .claude/skills/audit-claude-config/inventory.txt "$S/inventory.txt"
```

`<session-id>` is `$CLAUDE_CODE_SESSION_ID`: this interactive session's
transcript holds what a real session sends, including interactive-only tools
and plugins the headless probes never load. The `diff` against the inventory
saved at the last audit shows what arrived since; with no saved inventory,
everything in it is new. `usage.json` counts tool calls, agent types and
sessions per skill over 90 days on every machine; a machine whose `machines`
entry is not `ok` is missing from the counts — name it in the report.

## 3. Check against the docs

Hand one `claude-code-guide` subagent the keys, env vars and names to confirm:
every one the changelog range touches, every new item in the inventory diff,
and every key no file under `docs/` explains. Ask, per item,
whether it is documented, what it does, whether the value set is the default,
and which setting turns a new item off — with the doc URL and quoted line,
and "not documented" rather than a guess. The pages are under
`https://code.claude.com/docs/en/` (`settings`, `env-vars`, `skills`,
`plugins`, `mcp`, `hooks`).

## 4. Judge

Report what is true now, not what the last audit already settled:

- **Stale keys:** renamed, removed, read differently, or set to the default.
  A default-valued key is dead weight unless a doc keeps it on purpose (say,
  `disableBundledSkills: false`). `skillOverrides` for names an upgrade
  stopped shipping stay, as `docs/bundled-skills.md` says.
- **New context:** each item new since the last inventory, with its size, its
  use, and the switch that removes it.
- **Unused context:** model-visible skills, eager tool definitions, MCP
  instructions and agent types with little or no use in 90 days. A skill with
  `disable-model-invocation: true` or a `user-invocable-only` override costs
  no context; mention one only as menu clutter. Leave out what `LEDGER.md`
  keeps, unless the inventory diff shows its cost grew; then ask again, with
  the new size.
- **Behaviour changes that reach this setup:** a changelog line can break
  something the configuration or its tools rely on — the account launchers
  and shared session store (`docs/claude-accounts.md`), headless drivers
  (`claude -p`), hooks, Remote Control. Name the line and what it touches.

A tool's usage counts include sessions where it existed under an older name;
say so when a tool was renamed or replaced in the window.

## 5. Report

Open with the verdict in a sentence, then one section per kind of finding,
each claim with its evidence. Close with the decisions, each with options,
what each costs or saves, and your recommendation. Offer a removal of
something used in the window only with its usage stated beside it.

## 6. Apply what was approved

- Edit the configuration; for a skill or `skillOverrides` change, run
  `skill-sync`, then `skill-sync --check`, and commit what they generate.
- Confirm each removal in a session started after the change: this one keeps
  what it began with. Re-run `inventory.py` with a fresh probe directory; its
  probe diff shows tools, skills and plugins, and an interactive-only item
  needs a new interactive session's id. Save that output as
  `.claude/skills/audit-claude-config/inventory.txt`, the next audit's baseline.
- In `LEDGER.md`, set the last audit to the installed version, today, and
  `<machine>` plus this session's id prefix; add each proposal the user
  declined to the kept table with their reason. A new row grows this skill
  past its record in `scripts/.local/share/dotfiles/skill-budget.yaml`; raise
  the record there by hand, with a comment naming the row.
- Run the docs pass (`~/.agents/skills/update-docs/SKILL.md`):
  `docs/bundled-skills.md` owns the policy the changes touch.
- Commit on `main` and push. Tell the user that the other machines take the
  change at their next `twin sync`, which they run.
