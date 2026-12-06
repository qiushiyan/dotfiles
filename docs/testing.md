# Tests

This repo is mostly configuration, so there is no build. `make test` runs
every suite in parallel, each in a scratch directory of its own;
`make test T="zsh rex"` narrows by path. It finds a suite by its file name
(`scripts/test.sh`). By hand, from a scratch directory, where the bash suites
take an optional list of case ids:

```bash
bash tmux/.config/tmux/scripts/tests/test-pane-control.sh        [T5 T14 …]
bash tmux/.config/tmux/scripts/tests/test-claude-context-chip.sh [C2 C7 …]
python3 tmux/.config/tmux/scripts/tests/test-gwt-popup.py        # requires gwt, tmux, fzf
python3 tmux/.config/tmux/scripts/tests/test-popup-overlay.py --stock <known-broken-binary> --candidate <candidate-binary>
python3 tmux/.config/tmux/scripts/tests/test-cout.py            # requires tmux, zsh, oh-my-posh, cout (or COUT_BIN)
python3 tmux/.config/tmux/scripts/tests/test-cout-rex.py        # requires rex, tmux, zsh, cout (or COUT_BIN)
python3 tmux/.config/tmux/scripts/tests/test-steps-popup.py     # requires claude-steps, tmux, fzf
zsh  zsh/.config/zsh/tests/claude-launch.test.zsh                # runs whole
zsh  zsh/.config/zsh/tests/startup-options.test.zsh              # runs whole
zsh  zsh/.config/zsh/tests/portability.test.zsh                 # requires fzf, zoxide, oh-my-posh
zsh  zsh/.config/zsh/tests/theme-sync.test.zsh                   # runs whole
zsh  zsh/.config/zsh/tests/gwt.test.zsh                         # requires gwt on PATH
zsh  zsh/.config/zsh/tests/brief-completion.test.zsh            # runs whole
zsh  zsh/.config/zsh/tests/git-wrapper.test.zsh                 # runs whole
zsh  zsh/.config/zsh/tests/main-checkout-guard.test.zsh         # runs whole
zsh  zsh/.config/zsh/tests/cwd-guard.test.zsh                    # runs whole
zsh  zsh/.config/zsh/tests/stow-reach.test.zsh                   # runs whole
zsh  zsh/.config/zsh/tests/block-dangerous-git.test.zsh          # runs whole
zsh  zsh/.config/zsh/tests/answer-rm-prompts.test.zsh           # runs whole
zsh  zsh/.config/zsh/tests/pr-stage-check.test.zsh              # runs whole
zsh  zsh/.config/zsh/tests/closeout-owed.test.zsh               # runs whole
zsh  zsh/.config/zsh/tests/rm-guard.test.zsh                     # runs whole
zsh  zsh/.config/zsh/tests/account-launchers.test.zsh            # runs whole
zsh  zsh/.config/zsh/tests/x-sessions.test.zsh                   # runs whole
zsh  zsh/.config/zsh/tests/rex-job.test.zsh                      # runs whole
python3 scripts/.local/share/dotfiles/tests/test_skill_sync.py # requires uv
python3 scripts/.local/share/dotfiles/tests/test_workspace_trust.py [W1 W4 …]  # requires Python 3.11+
python3 scripts/.local/share/dotfiles/tests/test_claude_sessions.py [C1 C4 …]
python3 scripts/.local/share/dotfiles/tests/test_claude_planlab_overlay.py [O1 O4 …]
python3 scripts/.local/share/dotfiles/tests/test_closeout_check.py [C1 C4 …]
python3 scripts/.local/share/dotfiles/tests/test_tmp_sweep.py [T1 T4 …]
bash scripts/.local/share/dotfiles/tests/test-toclip.sh         [K1 K5 …]
bash scripts/.local/share/dotfiles/tests/test-rex-agent.sh      [R1 R5 …]
bash scripts/.local/share/dotfiles/tests/test-rex-resume.sh     [R1 R5 …]   # requires Rex.app, about 2 min
bash scripts/.local/share/dotfiles/tests/test-tomini.sh       [T1 T2]
bash scripts/.local/share/dotfiles/tests/test-rex-open.sh      [O1 O4 … P1 V1]  # V1 requires rex
bash scripts/.local/share/dotfiles/tests/test-rex-edit.sh      [E1 E8 …]        # E7 requires swiftc
bash scripts/.local/share/dotfiles/tests/test-rex-lab.sh       [L1 L2 … L5]     # requires rex, jq; L5 lua or nvim
bash scripts/.local/share/dotfiles/tests/test-grokbot-transcript.sh [G1 G7 …]
bash scripts/.local/share/dotfiles/tests/test-snapshot.sh     [S1 S4 …]
bash scripts/.local/share/dotfiles/tests/test-bootstrap.sh    [B1 B4 …]
bash scripts/.local/share/dotfiles/tests/test-remote-logins.sh [R1 R4 …]
bash scripts/.local/share/dotfiles/tests/test-planlab-tokens.sh [P1 W2 R2 D1 …]
bash scripts/.local/share/dotfiles/tests/test-planlab-login-all.sh [L1 L4 …]
bash scripts/.local/share/dotfiles/tests/test-theme-set.sh   [T1 T7 … R1 …]
bash scripts/.local/share/dotfiles/tests/test-tmux-exit-watch.sh [X1 X4 …]
bash scripts/.local/share/dotfiles/tests/test-git-warm.sh     [W1 W4 …]
bash scripts/.local/share/dotfiles/tests/test-fseventsd-watchdog.sh [W1 W4 …]
bash scripts/.local/share/dotfiles/tests/test-agy-statusline.sh [A1 A3 …]
bash scripts/.local/share/dotfiles/tests/test-repos-map.sh    [M1 M2]
bash claude/.claude/skills/obelisk/tests/test-obq.sh          [O1 O6 …]
python3 claude/.claude/skills/exa/tests/test_exa.py
bash claude/.claude/skills/update-docs/tests/test-doc-check.sh  # runs whole
bash .claude/hooks/test-machine-context.sh                     # runs whole
bash nvim/.config/nvim/tests/test-claude-prompt-reference.sh    # runs whole
bash nvim/.config/nvim/tests/test-statusline-band.sh           # runs whole
bash nvim/.config/nvim/tests/test-clipboard.sh                 # runs whole
```

Each suite owns one boundary:

| Suite | Contract |
|---|---|
| pane control | float, restore (every degraded branch), sweep and save, pane-mode, and rename-popup transactions, plus the shared script library's contract (existence checks, float state, live client, palette colours), on an isolated tmux socket against the working tree |
| context chip | publication, shedding, cleanup, and quota refresh without the live cache; one agent-status vocabulary across the statusline, owner, border, and zsh; the prompt sweep in a single tmux round trip; the statusline's own line (branch, counts, display path, unknown-theme fallback); the test server's plugins reach only the sandbox `HOME` |
| gwt popup | real creation uses caller HEAD, configured root, seeding, and window delivery, and copies the new path; the bare first paint shows before a held-back `gwt list` and keeps a query and a mark across the swap; ctrl-y copies the highlighted or marked paths; both copies go through a stub `toclip`; the merged tag and ctrl-g both read gwt's `removable`, leaving unmerged, locked, and unprobed (status-error) work and prefix-named windows; ctrl-x keeps a worktree gwt cannot snapshot, keeps declined dirty work, and on acceptance kills another session's window on it before gwt runs, prints the snapshot ref, and force-deletes an unmerged branch only with its tip kept; removal itself (refusals, snapshots, recovery refs, expiry, trash sweep) is tested in `~/dev/gwt`; private tmux socket |
| popup overlay | candidate preserves the popup during redraws and answers promptly while a client narrower than its window draws pane status; stock must reproduce each defect on private sockets ([package runbook](tmux-popup-patch.md)) |
| cout | the installed `cout` binary end to end (or `$COUT_BIN`): command/output pairing across nested shells, indexed copies, recorder retention/cleanup, terminal rendering with the real transient prompt, and `prefix o` leaving no popup; private tmux sockets, a temporary home, and a fake clipboard isolate state, and every store path is checked to lie inside the sandbox before a delete. Unit tests and the pinned command-line contract (`TestContracts`) are in `~/dev/cout` |
| cout in Rex | the same binary in Rex blocks: the block recorder on Rex's data stream (exact copies through a resize mid-command, no Rex frames in a record, 40,000 lines whole), one recorder across nested and `exec`'d shells, readiness through the store's `state` file replaced whole, a recorder killed mid-command reported as stopped and reaped on reload, a recorder fault quoted with its reason, `COUT_LIMITS` reaching it, inherited `TMUX` neither choosing the pane nor reaching `toclip`, the recorder taking no size, and a closed block deleting its store; a scratch Rex server per case under a short temporary `HOME` with `REX_*` stripped, so nothing reaches the live server |
| session board | the `prefix S` popup lists every Claude pane and starts on the pane the key was pressed in; a note goes to the session on the row even after its pane moved to another session; the list reloads with the note and keeps its cursor and its place; the main panel opens on the newest steps however long the session is, the status beside it holds the labels, and Tab flips the panel to the whole history and back; the binary's colours reach the popup, the status is in the terminal's colour and the key hints muted (S12), and a long title's list row is cut by the binary to the side column (S9); a status taller than its room is cut, whole under the steps, and never takes the list's rows (S11); a popup too small for the side column stacks and opens on the session's whole status with the steps and Tab's history under it, the panel sized for the status as it is painted, of the row the cursor starts on, with five sessions in the list (S10); Enter switches a real client on a pty; the `bind-key S` line from `tmux.conf`, pressed on that client, opens the popup (S6); private tmux socket, a temporary `HOME` holding the transcripts and notes, and S5 asserts the real notes directory is untouched. Transcript reading is tested in `~/dev/claude-steps` |
| Claude launch | what `claude.zsh`'s launchers add to headroom (refusal without it, named routing, workspace effort, `--fast`) through a headroom built from `~/dev/headroom`, against a throwaway `$HOME`; topology, retention and environment policy are tested in headroom |
| startup options | non-interactive `.zshenv` state in a clean `zsh -c` |
| portability | the package starts silent on a bare `$HOME` from an empty environment, loads every module, and loads a host file only from `~/.config/machine`; interactive shells keep `git.zsh`'s `git()` and one fpath whatever they inherit; `FORCE_HYPERLINK` reaches a Rex shell and the mini's ssh shells but not a shell Claude Code runs a tool in; interactive cases run on a pty; Homebrew leads `/usr/bin` with no `~/.zprofile`; a tool's cached init follows its binary |
| theme sync | startup + precmd switching against a throwaway `$HOME`; every theme-set name applies without error |
| theme set | `theme-set` names no sync tool; a switch replaces the file by rename and brings the Ghostty include, tmux, the Rex app and Pi to it, leaving a tool that already matches alone; a failed push exits 1 and `--apply` repairs it; a name this checkout lacks is refused; applies take turns under the lock and read the file once they hold it; `--status` beside tmux, the Rex app and Pi; each machine's watcher agent, twin's carry entry and tmux's `@terminal_theme`; every theme reaches its Ghostty file, tmux arm and `prefix t` entry; `rex-theme`'s choice by id, import, closed-app write and exit 1 for each way it could not switch; `pi-theme`'s atomic `terminal.json` generation, `settings.json` sync and preservation, idempotency, drift detection and missing-Pi no-op; stub `tmux`, `rex-theme`, `pi-theme`, `twin`, `rex`, `defaults` and `pgrep` on a bare PATH, a temporary `HOME`, and Z1 asserts the real theme file and Pi settings are untouched |
| gwt shell | the subcommand list (checked against `gwt --help`), completion, parent-shell entry and `--cd` refusals, and configured placement in a temporary home with a stub `toclip`; caller HEAD and seeding are tested in `~/dev/gwt` |
| brief completion | what Tab does with `brief resolve <word>`'s answer: a gapped word completes, matches the word does not prefix keep it on the first Tab and cycle on the second, a common prefix still extends, one binary call per Tab, an empty word asks bare; an interactive zsh on a pty with oh-my-zsh's completion styles, a throwaway `HOME`, and a logging stub `brief`, so no case reads a real corpus. Which slugs a word reaches is tested in `~/dev/brief` |
| git wrapper | the branch guard fires on a stale base and follows `gitguard on/off`; under the working tree's `git/.gitconfig`, planlab pushes (clone and worktree) get `repo.pushArgs` and skip the pre-push hook, others run it; local repositories under a temporary home, no user git config, and a check that the live guard marker is untouched |
| main-checkout guard | in the main checkout of a repository twin carries, a checkout or switch that creates a branch is refused with gwt's command, through the working tree's `git/.config/git/dev.gitconfig` as an includeIf on `~/dev` reaches it and through a wrapper in a repository's own hooks path; `git branch`, `worktree add -b`, a linked worktree, an unlisted repository and one outside `~/dev` pass; a repository's own `.git/hooks` still run, and `git init` stays quiet; a throwaway `HOME`, global config and manifest, then read-only live checks of the working tree's manifest through the guard and of each repository on this machine with its own hooks path still carrying the wrapper |
| cwd guard | deleted-directory recovery without touching the caller |
| Stow reach | root-memory and package-ignore invariants from the working tree, over the packages `make -s list` names; the list leaves out non-package directories and names only the launchd package of the machine `~/.config/machine` names, and `scripts/` keeps its entry points out of `HOME`, through `make list` and a `stow -n` dry run in scratch directories and a scratch `HOME` |
| repos map | `docs/repos.md` holds one entry per repository in twin's manifest, except this one and those its left-out line names, and names nothing outside the manifest; read-only over the working tree |
| dangerous-git hook | a new branch's worktree at a real path (`worktree add -b`), force and mirror pushes and work-destroying commands (forced checkouts and switches, whole-tree pathspecs included) refused in any argument order, behind wrappers and inside command substitutions and expanding heredocs; force-with-lease and remote deletes passed; the `branch -D` gate and its per-command bypass; quoted text, quoted heredoc bodies and comments inert; synthetic PreToolUse payloads under the PATH `python3` and `/usr/bin/python3` (3.9) |
| rm-prompt hook | Claude Code's dangerous-rm prompt is approved only when every removal stays strictly inside a temp directory, or there is none, and otherwise left for a person: unresolvable targets, rebound and subshell-scoped variables and directories, symlinks, removals fed by xargs, find or eval; only safety-check prompts (present and empty `permission_suggestions`) are answered; synthetic PermissionRequest payloads under the PATH `python3` and `/usr/bin/python3` (3.9), with the log pointed into a sandbox |
| PR stage hook | the first `gh pr create` of a session in a Planlab checkout, the main one or a worktree, is refused once when claude-steps read the session whole and its `review` label has no step, in a message that names the review snippet and its file, and the prompt check only when `prompts` has no step either; the session's later calls pass and another session is refused again; the command counts wherever the shell runs it (behind `cd … &&`, prefixes and wrappers, inside a command substitution) and nowhere else (quoted text, comments, quoted heredoc bodies, `gh pr view` and `edit`, `--help`, `--dry-run`); outside the table's checkouts, after a review step, on a partial, unreadable or missing view, an answer that is not the documented JSON, a `claude-steps` that fails, outlasts the limit or is absent, no session id, or a marker it cannot write, the call passes with nothing printed; synthetic PreToolUse payloads under the PATH `python3` and `/usr/bin/python3` (3.9), a stub `claude-steps` on a bare PATH that logs what it was asked, so the real one never runs, a temporary `HOME` and state directory, and the last case asserts no marker reached the real state directory |
| closeout hook | in a Planlab checkout a merge a Bash command starts (`land-wait.sh <N> … --merge`, `gh pr merge` by number, URL or the branch's own PR) is recorded for the session, and the turn's end reminds it once, naming the closeout skill's file, when `gh pr view` reads MERGED; an open PR stays owed for a later turn end, one closed unmerged is dropped, a closeout check run for the PR silences it without asking GitHub, and a mention in quoted text or a wait without `--merge` records nothing; outside the table's checkouts, or with no `gh`, nothing is said; synthetic payloads under the PATH `python3` and `/usr/bin/python3` (3.9), a stub `gh` on a bare PATH, a temporary `HOME` and state directory, and the last case asserts no record reached the real state directory |
| closeout check | a merged PR's changed paths pick its domains from the one map, a Loopy path under `application/` included; app and master serving is read for the merge commit, Taodesk, Bench and Steward are named for their notes; owed reads read as unjudged, waiting on a clause, or done; a tagged announcement draft waits; a Loopy merge names its records for the note; the spent brief and the checkout's removal owe, a branch's hold is judged; a docs-only merge, `docs/loopy/` included, reads no serving and owes no release, record or post; an unmerged PR is refused after one read; an unreadable source is a `judge` line; every command it runs is a read; every note it names exists; a fake runner answers every command, from a temporary directory and `HOME` |
| rm guard | a recursive rm of a protected path is refused in every spelling (trailing slash, `..`, symlink, literal `~`, /var→/private/var) and every other call passes through unchanged; probes see only a logging stub `rm` |
| rex job | a Rex shell's command reports (working, done or error with time and status, nothing for an editor), its base64 against `base64(1)`, and a multi-line or overlong command sent as one line that fits; an interactive zsh sourcing the working tree's `rex.zsh` alone under a throwaway `HOME`, no `rexd` on `PATH` |
| account launchers | which x-*/cx-* names exist and which account each hands headroom (unique local part only, never the primary's or a utility's name, ambiguity drops the alias, `.lock` skipped); the host file's name for the primary moves its launcher and `HEADROOM_PRIMARY_NAME`; every launcher that starts a session runs `workspace-trust` before headroom and launches whatever it returns, skipping it only from a directory a clean run is remembered for; a Claude launch hands headroom the args `claude-planlab-overlay` prints and keeps its own when the overlay fails, and does not start it outside a checkout; stub headroom, `workspace-trust` and overlay, throwaway `$HOME` |
| session picker | what `x-sessions` hands `x`: the picked id after x's own args, from the directory `claude-sessions` names, the shell staying there, or where it was, saying so, when no directory is left; Esc, a bad `--days` and an empty store launch nothing; an open session resumes only on a yes typed at a pty; no account's short alias replaces `x-sessions` or `x-resume`; the working tree's `claude-sessions` over fixture transcripts, stub `fzf` and `headroom`, throwaway `$HOME` |
| skill sync | invocation overrides, refreshed cloud exclusions, runtime metadata recovery, metadata preservation, byte-exact document copies, validation before writes, symlink destinations, and the size budget (description limits by invocation, every owned skill's body and companion total and every lesson file recorded and only ratcheting down, a new skill recorded once it fits, unowned skills audited rather than failed); every case runs a copied script with a temporary home, manifests, and sentinel checkout, so scope regressions stay in the sandbox |
| doc check | `update-docs`' `doc-check` in a throwaway repository: word growth per staged doc, each check-block pattern, `§` references resolved against the cited doc's headings, live-doc pathspecs scoping the proposal check, and the refusal when nothing is staged |
| workspace trust | the roots and every repository under them are trusted in each Claude Code account and in Codex, the Planlab overlay's cache in each Claude Code account alone, a settled state is never rewritten, `--prune` removes only what its rule names, and a file it cannot handle is left byte for byte; a fresh temporary `HOME` per case, and W9 asserts the real Codex config is unchanged and no real Claude Code file names a sandbox path |
| session list | `claude-sessions` lists interactive sessions alone, newest first, within the window and each id once, titled as Claude Code titled them, with vendor text defused and the cwd found past the first read; `where` names the checkout root of the newest directory that exists, a removed gwt worktree's main checkout, or nothing with the reason when that is ambiguous or gone; a session is open only when its registry's pid started when the registry says; nothing is written; fixture transcripts, registries and gwt config under a temporary `HOME` per case |
| Planlab overlay | inside a Planlab checkout a launch's args come back with one merged `--settings` (the team `AGENTS.md` import excluded, skills outside the keep-set hidden, the operator's own skill names untouched, added-directory CLAUDE.md loading on, a given `--settings` merged in with its keys and env winning) and `--add-dir=` a directory whose `CLAUDE.md` is the filtered `AGENTS.md` naming its checkout; a typed prompt after it stays a prompt; one stderr line says what it did, a renamed section's miss included; outside one nothing is printed or said; beside `--setting-sources`, with an unreadable `--settings` or config, or under a `python3` without `tomllib`, the args stand and stderr says why; `--show` prints the cuts as a diff, the note, the misses, each team hook's switch, the personal skills and the visible skills; each personal skill is linked into the added directory alone, a link the config no longer names is removed, and one whose path holds no skill is named while the launch goes on; the cases read the repository's own config; a fresh temporary `HOME`, cache and config dir per case, and O9 asserts the real cache and log are untouched |
| toclip | which clipboard a copy reaches: pbcopy at the screen; inside tmux the session's most recently active client, so the ssh client (or a client running in a Rex pane) when the keypress came from the laptop and pbcopy when it came from the mini's screen with the ssh client attached and idle; the buffer kept for oversize payloads; in a Rex pane, the terminal whatever ssh variables it inherited and this machine's pasteboard too, with an oversize copy refused and named; browser-clip follows the same routing for a URL, also when it runs detached from the terminal as Claude Code's link handler runs it; private tmux socket, real clients on ptys, a keypress sent to the client a case means, Rex cases on a `script(1)` pty that keeps what reached the terminal, a stand-in Rex server for the process walk, stub pbcopy and open, and K8 asserts the real clipboard is untouched |
| rex agent | the state each Claude Code hook event reports; a tty-less hook reaching the terminal of `CLAUDE_PID`, nothing when it has none, the nearest ancestor's without it; text Rex keeps (backslashes, control characters, the title's limit); hooks on `script(1)` ptys, and the tty-less cases in detached process trees whose only reachable terminal is a sandbox pty |
| rex resume | Claude Code's hooks record the pane's own conversation, account and flags, and a child `claude -p` takes nothing; only a person's exit forgets it; a shell under the same server resumes nothing, and a conversation running elsewhere gets no second copy; a person's exit is not restored but `xr` brings it back; after a real server restart each pane keeps its block id and its shell enters the resume once, under an rc that replaces `zle-line-init` as Oh My Zsh does; a conversation still exiting is resumed once it has gone; a sidecar's line comes back; `rex-export` reads past 1 MiB; `rexd` starts once. A scratch server under a temporary `HOME`, Claude Code a stub that registers in the sandbox; a restored pane's first shell can read the real `~/.zshrc`, as `docs/rex.md` § Restarting says, and R11 asserts the live server and real records are untouched |
| tomini | the machine `MINI_HOST` names, ssh bounded so a dead host fails fast, and a clipboard it cannot read never reaching ssh; a stub pasteboard reader and `ssh` under a sandbox `HOME` |
| rex open | `prefix u`'s picker lists a pane's URLs and existing files newest first, rejoining a path Claude Code's renderer broke; `rex-open` copies a file to the viewer whole, quarantined and under a name that needs no quoting, and opens only http(s) URLs; a viewer that is unknown or down copies the text and says so; stubs of `ssh`, `open`, `fzf` and `rex` under a sandbox `HOME`, and a scratch Rex server for the action's name for the machine |
| rex edit | `rex-edit` opens files in a new tab of the local Rex session (`here` first, then the local unix app client's session, then creating one), grouping files per directory with safe labels, selecting the tab on the local app client and stripping inherited remote `REX_*` variables; falls back to a standalone Ghostty window (`--wait-after-command=false -e`) when Rex is closed or unattached; `rex-edit-install --app-only` builds, signs and validates `Neovim.app` with imported UTIs in a sandbox via a stub `lsregister`, and E8 asserts the live app and `duti` `.md` handler are untouched |
| rex lab | the working tree's config on a scratch server of the build the app bundles: it loads with no keymap diagnostics, every call the Lua and the tools make matches that server's schemas (`rex-doctor --contract`), and the actions, pressed as keys while another tab is active, act on the pressed pane, a palette question with no app to answer ends the action cleanly and an answer given as an arg acts; `rexd` never names a tab for a status chip; `rexkit.host.copy`'s routing under plain Lua with its dependencies stubbed; a short temporary `HOME`, stub tools, `REX_*` stripped, no pane on a default shell |
| grokbot transcript | the archive keeps every entry past the app's window and reports a gap; `grokbot.zsh`, from the working tree under a sandbox `ZDOTDIR`, logs only the app's own shells and keeps a lone command's exit status, and through the app's wrapper logs each command with its status under its own id whatever the restored shell brings back, concurrent long lines whole; the text view puts each logged command in its request's turn and splices in only the bot's own drive batch; the app's store, the archive and drive's state are sandbox directories, a stub `drive` heads `PATH`, and G6 asserts the real archive is untouched |
| snapshot | a plain run deletes the previous plain run's snapshot only after the new one exists; `--daily` prunes by age and stands down only while Time Machine's destination is attached; a stub `tmutil` on PATH keeps the snapshot dates in a sandbox file, a temporary `HOME` holds the state, and S7 asserts the real state directory is untouched |
| bootstrap | the stow list read from twin's manifest for each machine, across lines and comments and never another table's; the closing report names what installers changed or added in the clone during the run, a file already dirty and changed again included, and nothing that was there before; stow is installed before the stow step; the Brewfile's sections follow each machine's marker (needs `brew`); the script sourced, so no step runs, against a scratch git repository with a fixture manifest |
| remote logins | `remote-logins` signs in only the accounts the other machine's headroom would renew unless named or `--all`; each page opens in the Chrome profile headroom's rule picks, or is printed when none matches; the pasted code reaches `login finish` on that host; Codex signs in by its device page; a Keychain login is handed to one `ssh -t` command and the run exits 1; stub `ssh` playing the other machine's headroom, stub `open`, a fixture Chrome `Local State` |
| planlab tokens | the newest token of each label decides whether a reminder is due; a due token, a rejected local token or a long silence sends one DM, from the app's bot or your own DM without it; a due device login, and `dev`, say to run `planlab-login-all`; the wall rejecting its token is due whatever the list says; `rotate-eval` and `rotate-dashboard` prove the clipboard token before they write; stub `curl`, `slack`, `aws` and `pbpaste`, a temporary `HOME`, and Z1 asserts the real state, env and Slack files are untouched |
| planlab login all | every machine in twin's manifest logs in at once, this one locally and the others over ssh by the manifest's alias in a login shell; every approval link prints before any outcome; options after `--` reach each login intact; an unreachable machine or an unapproved login is named and exits 1 while the rest finish; a named machine narrows the run; stub `ssh`, `zsh` and `planlab`, a temporary `HOME` holding the working tree's manifest, and Z1 asserts the real `~/.planlab/.env` is untouched |
| tmux exit watch | every server in the socket directory is watched and its exit recorded as the kernel reports it — a signal, a clean exit (`kill-server`, SIGTERM), an error exit — with the process table saved for any but a clean one and the patched build's `fatal.log` lines for that pid joined in; a stale socket is not asked again until a new server takes its name; tmux on a sandbox `TMUX_TMPDIR` reached only through a logging wrapper, a stand-in server for the error exit, a sandbox state directory, and X6 asserts no call named a socket outside the sandbox and the real state directory is untouched |
| git warm | a held untracked cache is left alone however many files its read lstats; a stale or missing one is rewritten and logged as rewrote only when the read after it shows the repair; an unreadable or locked worktree is never rewritten; `-n` rewrites nothing; clones under a temporary `HOME` whose `.gitconfig` names only them, and W8 asserts nothing else is in reach |
| fseventsd watchdog | a footprint at or under the limit is only sampled, one over it gets SIGTERM then SIGKILL when it outlasts the wait, and the restart is logged with the new pid; within the hold window nothing is signalled and the hold is logged; top's units read as megabytes, and an unreadable value signals nothing; samples trim to 30 days; install writes a copy identical to the script and a valid plist and loads it, and status reports a copy that differs; a sandbox root holds every path and stub `pgrep`, `top`, `kill`, `sleep` and `launchctl`, the stub `kill` answers only for its own pid, and W12 asserts the real `fseventsd` kept its pid and its real log directory is untouched |
| agy statusline | `agy-statusline` renders compact `~/dev` and `~/` paths, linked worktrees with `nf-fa-clone`, git branch and staged/diff/untracked counts, severity-colored context percentages (with `current_usage` fallback and pre-response `0%`), `terminal_width` wrapping, active `terminal-theme` palette resolution with unknown-theme fallback, and exits non-zero on invalid JSON; local repos under a temporary `HOME`, no live config read or written |
| temp sweep | a prompt-lab diff entry goes after 3 untouched days and any other `loopy-*` entry after 7, untouched meaning nothing inside it changed; an entry a process has open or works in stays; other names stay; a symlink goes as a link and its target stays; `-n` deletes nothing; an empty, relative or home root is refused; every case sweeps its own `--root` in a temporary sandbox, and T9 asserts an aged entry beside each root survives |
| obq | the obelisk skill's wrapper returns one object keyed by machine from this machine's engine and each other one's in a fixture manifest, two machines or three; a machine that is unreachable or never answers is a warning with exit 0, an engine failure or an empty answer is exit 1; the script path reaches the engine here as typed and a search nonce stays on this machine; stub `obelisk` and `ssh` on a PATH without the real engine, a temporary `HOME` holding the tree's twin manifest, the other machine a sandbox directory whose commands run under zsh, and O13 asserts the stubs were reached and nothing is left behind |
| machine context | the session-start hook prints the text of the machine `~/.config/machine` names, then `twin`'s recorded state of this checkout, and reports a machine it cannot name instead of guessing; a `twin` that is absent or slower than the hook's limit adds nothing; a stub `twin` on a bare PATH, so the real one never runs. `twin`'s own behaviour is tested in `~/dev/twin` |
| Claude reply reference | Ctrl+G buffers open the right reply, history and whole-turn views, `:wq` exits with the draft byte-exact, closing either window never strands the editor, the layout follows pane width, lookalike files are ignored; the working tree's full Neovim config against a fixture `CLAUDE_CONFIG_DIR` naming the suite as the claude process, temp XDG state, tmux unset |
| statusline band | the lualine band takes the active colorscheme's `StatusLine` bg and `Normal` fg at startup and after a theme-file rewrite that the live watcher applies; the working tree's full Neovim config, a temporary `HOME` holding the theme file, temp XDG state, tmux unset |
| Neovim clipboard | where Claude Code's Ctrl+G editor opens, `P` at startup and later reads the host's pasteboard, `yy` writes it and round-trips, and `yy` also goes out over OSC 52 in a Rex pane (with or without inherited ssh variables) and over ssh, never at the screen; Cmd+V sent as the key `<D-v>` pastes the pasteboard in insert, normal and command-line mode; in a Rex pane Neovim marks its block while it runs and a pasted image path in Markdown becomes its link in insert mode; the working tree's full Neovim config with a UI on a `script(1)` pty, stub `pbcopy`/`pbpaste` and an image probe (`pngpaste`) that finds none, img-clip's directory in the sandbox (`IMG_CLIP_DIR`), a temporary `HOME` and XDG state, tmux unset, and the last check asserts the real pasteboard is untouched |

The table is a routing map. Case ids and complete behavior inventories stay in
the suites.

The chip and pane-control suites drive the working tree's scripts rather than
the stowed copies, which is what lets them grade a branch instead of whatever
happens to be installed. Both start the test server under a sandbox `HOME`
whose `~/.config/tmux` links the tree's `tmux.conf`, scripts and themes and the
installed plugins.

## A test that escapes its sandbox corrupts live state

This is the constraint that governs every suite here. Because the repo's files _are_
the user's live configuration, a test that reaches past its sandbox doesn't fail
— it quietly damages the running system. Both escape routes are silent, so a new
case has to close them deliberately.

**Drive tmux only through the test socket.** Every call goes through the `R()`
helper with `$TMUX` pointed at the suite's own socket. A call that skips it
falls through to the default socket — the real server — where the test's pane
ids don't exist, so everything no-ops and the assertions pass for the wrong
reason. A green suite that tested nothing is the failure mode to fear here.

**Redirect shared state that lives _outside_ tmux.** resurrect's save directory
is a single path shared by all servers unless `@resurrect-dir` is set, so a test
reaching the real `save.sh` overwrites the user's session snapshot; `fresh()`
sandboxes it and T21 asserts the real directory was never touched. The test
server's own plugins are the same hazard: TPM reads its plugin list from
`$HOME/.config/tmux/tmux.conf`, not tmux's `-f` file, and the plugins act on
`$HOME` (continuum deletes `~/Library/LaunchAgents/Tmux.Start.plist` on every
load, and restores a snapshot on start unless `~/tmux_no_auto_restore`
exists). A server started under the caller's `HOME` runs them against the live
machine; one whose sandbox lacks the config link runs with no plugins at all,
and the cases that depend on them pass over nothing. C34 and T12 hold both
down. Likewise headroom reads and writes the account dirs and the session
store under `$HOME`, and the launchers run `workspace-trust`, which rewrites
every account's trust entries there, so every case in the Claude launch and
account-launcher suites exports a throwaway `HOME` before running anything — ad-hoc
verification that skips the override edits the user's real accounts and
session state. Global patterns like `pkill` need the same care.

Each suite carries a guard case for exactly this reason; when you add state that
crosses the sandbox boundary, add the guard alongside it (the chip suite's C9
guards its quota refresher). **Give a spawned side effect a three-way lever,
not an off switch**, in the shape of `CLAUDE_CTX_REFRESH_CMD`: unset means
production, set-but-empty disables the spawn, and set to a path substitutes a
stub. A lever that could only disable would buy isolation by leaving the
trigger and the throttle permanently unexercised; C22 drives both against the
stub.

**Never delete through a path read from state.** A store directory, a pane
option or a manifest field is empty exactly when the thing under test failed,
and `Path("")` is `.`, the process's working directory: a negative control
run from the checkout, a suite against a binary that does nothing, reaches
`shutil.rmtree(Path(""))` and empties the repository, `.git` included.
Before a delete, check that the path is non-empty, absolute
and inside the sandbox (`test-cout.py`'s `store()` is the pattern), and run
suites from a scratch directory so a relative path can only land there. A
negative control is the run where this state is guaranteed to be empty, so it
goes nowhere near the checkout.

**Strip the caller's identity.** A suite run from a Rex block or a Claude Code
session inherits `REX_BLOCK`, `REX_SERVER`, `TERM_PROGRAM=rex` and
`CLAUDE_PID`, and each one routes production code somewhere real: the Rex
variables send a shell down its Rex branch or a `rex` call to the live server,
and `CLAUDE_PID` makes `rex-agent` write to the live session's terminal. A case
that builds its own environment with `env VAR=…` still passes the rest
through, so it names what it drops (`env -u TERM_PROGRAM -u REX_BLOCK …`). A
stand-in that holds a `script(1)` pty and keeps running needs `script -F`:
macOS flushes the recorded output only every 30 seconds otherwise.

**Watch what runs _inside_ the sandbox, too.** A test pane running the user's
interactive shell loads `~/.zshrc`, and this config's zsh hooks are production
code with opinions: the `precmd` sweep exists to clear a Claude context chip the
moment a prompt returns. In a real pane that inference is right; in a test pane
it makes the shell a **second writer**, racing the case for the same state and
winning whenever zsh finishes loading last. The chip suite gives its panes a
non-shell process for that reason; the timing dependence is invisible while it
happens to pass.
