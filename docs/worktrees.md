# Worktrees

The dotfiles side of `gwt`. Read this when changing how a shell, a session or
a skill here creates, finds or removes a worktree. `gwt` on PATH (source:
`~/dev/gwt`) owns the worktrees themselves, and its `README.md` owns their
design: placement and slot safety, ignored-file seeding, listing and merge
verdicts, removal and its recovery refs.

## gwt owns placement; callers add only their interface

Worktrees land at `~/dev/.worktrees/<repo>/<branch>`, `<repo>` being the main
checkout's basename. The binary never changes the caller's directory; its
`--help` owns its contract.

```text
resolution, creation, seeding        → gwt binary
listing, trunk, merged verdicts      → gwt list / merged / trunk
removal, snapshots, recovery, trash  → gwt remove
refs/wt-trash/…-discarded            → Claude's git() (docs/zsh.md); gwt expires them
parent-shell cd (gwt --cd, gwtcd)    → zsh gwt function (git.zsh)
a session following its worktree     → worktree mod (docs/claude-mods.md)
main checkout keeps its branch       → git/.config/git/hooks/reference-transaction
brief lifecycle diagnosis/resume     → brief CLI
auditing and clearing old worktrees  → clean-worktrees skill
```

Every remover here goes through `gwt remove`: `brief closeout` and the
clean-worktrees skill add only their own prompts.

Removing a worktree another session still runs in leaves an empty directory at
its path. Codex starts every hook there, and with the directory missing each one
fails with `Hook failed: No such file or directory (os error 2)`. gwt's README
(§ Held paths) owns when it is left and cleared.

The zsh `gwt` function adds the parent-shell cd behind `--cd` and forwards
everything else. It and its completion share one subcommand list,
`_gwt_commands` in `git.zsh`; a binary subcommand missing from it turns
`gwt --cd <subcommand>` into a branch of that name, so
`zsh/.config/zsh/tests/gwt.test.zsh` checks it against `gwt --help`.

The main checkout keeps its branch: in a repository twin carries, a checkout
or switch there that creates a branch is refused and pointed at gwt, because
sessions share that checkout and a switch moves every one of them. The
`reference-transaction` hook's header owns the rule and its escape.

## Configuration

Every caller reads the same config: global `~/.config/gwt/config.toml`
(`gwt/.config/gwt/config.toml`), then `gwt.toml` in the shared Git directory.
`gwt config show` explains the effective values. Merge verdicts measure
against gwt's trunk (the remote default branch), never the creation base.

## Claude Code's own worktrees

Claude Code makes its own worktrees under `<repo>/.claude/worktrees`, outside
gwt's root, and keeps a subagent's once the agent commits, on a branch no
remote has. The clean-worktrees skill audits that directory as a root of its
own. Creating them through gwt with a `WorktreeCreate` hook lost to that:
Claude Code never runs `WorktreeRemove` for a subagent and keeps every
hook-made worktree, so the pile-up would only move. It reopens once gwt's
copy-on-write checkouts make a gwt-made worktree cheaper than Claude Code's.

## Verification

`make -C ~/dev/gwt check` tests placement, verdicts and removal;
`make -C ~/dev/gwt install` rebuilds the binary.
