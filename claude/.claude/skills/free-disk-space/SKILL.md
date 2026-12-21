---
name: free-disk-space
description: Audit and reclaim disk space on macOS.
---

# Free Disk Space (macOS)

Measure available space before and after cleanup. For an audit alone, report candidates and stop.

## Ground rules

- Use `trash` (if the CLI is available) instead of `rm -rf`. Leave emptying Trash to the user.
- Prefer a tool's own cleanup command over deleting its directories (`go clean -cache`, `brew cleanup --prune=all`, `pnpm store prune`, `npm cache clean --force`, `cargo clean`).
- **Do not clear GUI app data.** `~/Library/Caches/<App>` and `~/Library/Application Support/<App>` often hold logins, cookies, and history. Leave them alone unless the user names a specific app and accepts the risk.

## Workflow

### 1. Assess

`df -h /System/Volumes/Data; ls /Volumes`. Note free space and whether an external drive is mounted.

### 2. Survey

Targeted `du -sh ... | sort -hr` — not a full scan of `~`. Usual big ones:

- **Build artifacts**: `target/` (every worktree too), `node_modules/`, Xcode DerivedData
- **Package-manager caches**: go-build, Homebrew, pnpm/npm/pip stores — clean via CLI
- **Large media**: CapCut, Screen Studio, Movies, Downloads
- Report app caches / Application Support sizes only; don't auto-delete them

### 3. Clear safe tier without asking

Clear only regenerable build artifacts and package caches. Ask before removing toolchains, models or media. Review worktrees separately.

### 4. Audit git worktrees

Follow [clean-worktrees](../clean-worktrees/SKILL.md) with a narrower selection. Pass its runner only clean candidates whose audited HEAD has landed. Keep and report dirty, ahead or uncertain checkouts. The draft plan can include inactive, unmerged checkouts. The runner uses `--keep-branch`, so it skips the merge check.

Rank build output (`node_modules`, `.next`, `target/`) separately. `du` counts shared APFS clone blocks that removing one checkout may leave allocated.

### 5. Offload keepers

Confirm the folders and mounted destination with the user. Explain that the app will need the drive mounted. Copy individual folders with `rsync -a`. Verify content before trashing originals and symlinking their paths. Leave special directories like `~/Movies` in place.

### 6. Wrap up

Report the change in `df -h /System/Volumes/Data`, what remains in Trash and what you kept. Time Machine's local snapshots (`tmutil listlocalsnapshots /`) keep deleted files' blocks until they expire, so `df` can rise hours later rather than at once.
