---
name: upgrade-skills
description: Bring upstream skills, our adapted copies and the programs they run up to date on every machine. Use when the user asks to upgrade or update skills, Obelisk or agent-browser.
---

# Upgrade skills and the programs they run

Three things fall behind upstream: the skills installed from other
repositories, our adapted copies of some of them, and the programs both run.
Bring all three up to date on every machine, and keep what each adapted copy
exists for.

**Done:** every change the check lists was read, then applied or put on hold
with the condition that lifts it. Each upgraded program passed its probe on
every machine. The work is committed, pushed and applied everywhere, and a last
check lists only what waits on the user.

**Yours to do:** upgrade, commit on `main`, push, and install on the other
machines. A skill upstream renamed counts as an upgrade. **Ask first** before you
add or drop a skill, move to a prerelease, change what an adapted copy is for,
or post to someone else's repository.

## 1. See what changed

```bash
.claude/skills/upgrade-skills/scripts/check.py
```

It compares every installed skill, adapted copy and program with upstream, on
all machines, and changes nothing. `changed`, `gone`, `behind` and `cleared` are
the work. `held` was read already and waits. `unreadable` is unknown, not current.
With nothing to upgrade, say so and stop.

Asked for one skill or program, do that one and report what else the check
shows.

## 2. Installed skills

```bash
git status --short claude/          # edits already here would mix with the update
pnpm dlx skills@latest update -g -y
git add -N claude/.claude/skills    # so the diff shows new files too
git diff claude/.claude/skills claude/.agents
skill-sync && skill-sync --check
```

- **Read the whole diff** as instructions agents here will follow: a command
  our hooks refuse, a rule that contradicts ours, another skill it now needs. When
  the installer prints a security flag, read its finding at that link plus
  `/security/snyk`.
- **`gone` means renamed or retired,** and the updater skips it without a word.
  The upstream repository's log for that path says which. Install a renamed
  skill under its new name (`docs/agent-skills.md` § Installing) and fix the
  references to the old one. For a retired one, ask whether to drop it or keep
  it as ours. To keep it, delete only its lockfile entry, since `skills remove`
  deletes the files too.
- **Ask whether ours should follow.** `git grep -l <name>` finds what builds on
  a changed skill: carry over what matters there. `writing-for-agents` has its
  own entry in `docs/skill-customizations.md`.

## 3. Adapted copies

When the copy's own program is behind too, as Obelisk's can be, do section 4 for
it first: the new skill describes the new program.

Read the copy's entry in `docs/skill-customizations.md` (its purpose and what
must survive), its `.upstream/PINNED.txt`, and its `LESSONS.md` where it has one.
Then see what upstream changed:

```bash
.claude/skills/upgrade-skills/scripts/check.py diff <name>
```

This is upstream since the commit we last read, without our deliberate
differences. When a hold lifts, add the pinned commit to the command to see
everything the copy has skipped.

Judge each change against the entry's purpose:

- **Adopt** a correction or capability that serves it. Rewrite it into our
  structure, and check a claim about a program against the version we run.
- **Hold** what needs a release or evidence that does not exist yet.
- **Leave** what serves another workflow, or what we already say.
- **Retire our workaround** when the problem behind it is shown to be fixed.

Record the verdicts, and what you could not check, in `PINNED.txt` or the copy's
`LESSONS.md`. Replace the mirrored files with the new ones and set `Upstream:` to
the new commit; `diff` prints both. Move the pin even when you took nothing.

Two things keep the pin back: a hold, and upstream files that describe a release
we do not run yet. Mirror the last commit that fits our version, and end the
`Upstream:` line with `reviewed <newest commit>`.

## 4. Programs

Read the release notes from our version to the newest stable one for what our
skills use. Obelisk's `PINNED.txt` says where to read them and what never to run.
Upgrade this machine and probe it before the others.

| Program | Upgrade | Probe |
|---|---|---|
| obelisk | rehearse as below, set `version` under `[tools.obelisk]` in `twin/.config/twin/twin.toml`, then `twin tools install obelisk` | the examples in the obelisk skill, on the live index; `bash` its `tests/test-obq.sh` from a scratch directory for our wrapper |
| agent-browser | `pnpm add -g agent-browser@<version> && agent-browser install` | `.claude/skills/upgrade-skills/scripts/probe-browser.sh` |
| gh | `brew upgrade gh` | `gh auth status && gh event subscription list` (an empty list is fine) |

`type -a <program>` should show one copy. Remove an npm duplicate: it shadows the
upgrade.

**Rehearse Obelisk on a copy first.** Its index holds sessions whose transcripts
are gone, so a bad migration loses them for good.

```bash
T=<your scratch directory>/obelisk; mkdir -p "$T"/{old,new,cli}
for d in old new; do cp -c ~/.obelisk/obelisk.sqlite* "$T/$d/"; done
(cd "$T/cli" && echo '{"private":true}' > package.json && pnpm add @obelisk-apps/cli@<version>)
echo 'return sql("SELECT COUNT(*) n FROM messages")' > "$T/q.mjs"
OBELISK_HOME="$T/old" obelisk --query "$T/q.mjs"
OBELISK_HOME="$T/new" "$T/cli/node_modules/.bin/obelisk" --query "$T/q.mjs"     # migrates: minutes
.claude/skills/upgrade-skills/scripts/compare-index.py "$T"/{old,new}/obelisk.sqlite
```

Nothing may be lost, and `new` must print no new warning. Then check what the
Obelisk entry in `docs/skill-customizations.md` lists. Delete the copies when
you finish.

**When a release breaks something we use,** stay on the old one. For an adapted
copy, add `Hold: <owner>/<repo>#<number> <what stays where>` to its
`PINNED.txt`, naming the issue or pull request whose closing lifts it. Below it,
say why and name each release you ruled out: the check reports any other as new.
If nobody has reported it, reproduce it with made-up data and offer to report it.

**`cleared` means the issue closed, not that a release has the fix.** Test the
newest stable one, with the report's own script where it has one. If it passes,
upgrade and delete the `Hold:` line.

## 5. Every machine

Commit the installed skills and each adapted copy separately, and update any
doc a change made wrong. Then:

```bash
make test && git push && twin sync dotfiles tools    # `tools` installs the pinned obelisk
ssh <machine> 'zsh -lc "<upgrade command>"'     # agent-browser and gh, on each other machine
ssh <machine> 'zsh -ls' < .claude/skills/upgrade-skills/scripts/probe-browser.sh
.claude/skills/upgrade-skills/scripts/check.py
```

A machine's first query after an Obelisk upgrade can outlast `obq`'s limit and
read as not reached: run it again. When a machine stays out of reach, finish the
others and report the job as incomplete, with the commands left to run there.

## 6. Report

Open with what needs the user, or that nothing does. Then what changed that they
will notice, and each hold with what lifts it.
