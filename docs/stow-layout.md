# Stow layout — what gets symlinked, and what must not

How this repo maps onto `$HOME`, and the two places where getting it wrong
publishes live runtime state into a public repo without raising an error.

## The model

Each top-level directory is a Stow package whose internal tree mirrors a path
under `$HOME`. Stow symlinks **per item**, not per package: given
`claude/.claude/settings.json`, it creates `~/.claude/` as a real directory and
links only `settings.json` into it. That per-item behavior — Stow calls it
folding — is the whole safety property, and it holds only while the target
directory already exists.

`PACKAGES` in the Makefile is `*/` minus `docs/`, `references/`,
`node_modules/`, `vpn-private/` and the other machines' launchd packages.
Repo-only documentation and reading are never stowed, nor is the root
`package.json`'s gitignored install, nor a credentials folder restored into
the checkout from the password manager (`docs/recovery.md`). launchd agents
live in one package per machine, `launchd-<machine>/`, because a plist
carries its machine's home path and an agent stowed on the wrong machine is
loaded there at login; the Makefile keeps only the one `~/.config/machine`
names, and none without a marker. The mini stows a named subset of the rest,
listed in `twin`'s manifest (`docs/twin.md`), and `scripts/bootstrap.sh`
stows that same list on a fresh machine. The rule is a deny list over what is on disk, so a new
top-level dir, tracked or not, becomes a package (the gitignored `ssh/` is one
on purpose). Inside a package, `.stow-local-ignore` keeps repo-only files
unlinked: `scripts/` lists `bootstrap.sh` and `list-secrets.sh`, which run as
`./scripts/<name>` (`docs/MIGRATION.md`); TabType's entry is below.

## Directories that must stay real

`~/.claude`, `~/.codex`, `~/.agents`, `~/.gemini`, `~/.gemini/config`,
`~/.config/lazygit` and `~/.config/rex` are listed in `REAL_DIRS` in the
Makefile. `make install` / `make restow` `mkdir -p` them *before* running
`stow`. That ordering is the enforcement: Stow folds a package into an existing
directory, but links the whole directory when it is absent. `~/.local/bin`,
`~/.local/share` and `~/Library/LaunchAgents` are listed too: every lived-in
Mac has them, so only a fresh home exposed them, where uv's Pythons, Claude
Code's versions and a `brew services` plist landed in the clone.

If one of them became a single symlink to its package, everything the app writes
at runtime would start landing inside this repo:

```
~/.claude/       history.jsonl, sessions/, projects/, telemetry/, plugins/, caches
~/.codex/        sqlite DBs, sessions/, caches — and auth.json, a live credential
~/.config/rex/   what Rex writes beside init.lua (`rex terminfo setup`: ssh_config, terminfo-hosts)
```

The repo is public, so `~/.codex/auth.json` alone makes this a credential leak.
Nothing errors at the time; the files simply appear as untracked additions.

Two config files are rendered, not linked, because their tools write into
them as they run: `~/.codex/config.toml` (`docs/twin.md` § Codex config) and
the Antigravity CLI's `~/.gemini/antigravity-cli/settings.json`, which `agy`
replaces whenever it starts (`docs/antigravity-cli.md`).

**Defense in depth:** each of these packages' `.gitignore` block ignores the
app's directory wholesale and then allow-lists only the config that belongs in
git. A folded directory would still be wrong, but its runtime state would not be
committable by accident.

The Claude package also stows `~/.agents/skills` as a link to the shared
personal skills and `~/.agents/.skill-lock.json` as the tracked upstream lock.
Other `.agents` state stays in the real home directory. Claude cloud downloads
are an exception within the linked skill tree: `claude/.claude/skills/synced/`
and the `.trash/` beside it, where Claude Code moves them while claude.ai sync
is off, are both ignored by Git. Ignoring a cache does not hide it from Codex:
Codex skips the hidden `.trash/`, and `skill-sync` generates exclusions for
`synced/`. [Agent skills](agent-skills.md) owns installation and synchronization.

## `<pkg>/CLAUDE.md` stows to `~/CLAUDE.md`

A `CLAUDE.md` at a package root goes to `~/CLAUDE.md`, the global user memory
prepended to every request in every project on this machine — so package-local
guidance written there becomes permanent context for unrelated work everywhere.

Two rules follow:

- **`claude/.claude/CLAUDE.md` stays empty.** It stows to `~/.claude/CLAUDE.md`,
  which is that same global memory. Document Claude configuration in an ordinary
  `docs/` file instead, named by the words its subject is searched by
  (`docs/doc-loop.md` § The doc shape that keeps onboarding cheap).
- **Package-local guidance needs a `.stow-local-ignore` entry.** TabType's
  lists every Markdown file at its package root, so its repo-local docs stay
  out of `$HOME`. Any package adding a root-level instruction or satellite must
  add the corresponding ignore before restowing.

## Adding a file

Use the `dotadd` zsh function rather than moving files by hand — it places the
file in the right package and stows it in one step.
