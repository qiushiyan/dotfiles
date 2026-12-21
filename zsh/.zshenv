
# Keep $PATH free of duplicates regardless of how config is (re)loaded.
typeset -U path PATH

[[ -r "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"

# Tool paths, Homebrew's among them, for ALL zsh invocations, including
# non-interactive SSH sessions: /etc/zprofile only loads for login shells, so
# `ssh host cmd` (e.g. mosh spawning mosh-server) would otherwise miss them.
[ -f "$HOME/.config/zsh/toolchain.zsh" ] && source "$HOME/.config/zsh/toolchain.zsh"

# Default locale for non-interactive shells (e.g., SSH command execution).
# mosh-server refuses to start without a UTF-8 locale, and macOS doesn't set
# one in non-login non-interactive shells.
: "${LANG:=en_US.UTF-8}"
: "${LC_ALL:=en_US.UTF-8}"
export LANG LC_ALL

# Pi: keep recent activity compact without folding the user's prompt.
export PI_COMPACT_ACTIVITY_RECENT=4
export PI_COMPACT_ACTIVITY_ICONS=plain
export PI_COMPACT_ACTIVITY_USER_HEAD=0

# Custom functions (sourced here so they're available in all zsh invocations)
for f in ~/.config/zsh/*.zsh(N); do
  [[ "$f:t" == "toolchain.zsh" ]] && continue
  source "$f"
done

# ── This machine ──────────────────────────────────  docs/zsh.md § Machines
# Everything above is shared: it checks for the tools it needs rather than for
# the machine it runs on. Only a machine's identity (its prompt badge, its SSH
# client quirks) lives in hosts/<name>.zsh, chosen by the untracked one-word
# ~/.config/machine (`mac`, `mini`). hosts/ sits outside the module glob; with
# no marker, no host file loads. Last, so a host file can override a module.
if [[ -r "$HOME/.config/machine" ]]; then
  DOTFILES_MACHINE=${"$(<$HOME/.config/machine)"//[[:space:]]/}
  if [[ -r "$HOME/.config/zsh/hosts/$DOTFILES_MACHINE.zsh" ]]; then
    source "$HOME/.config/zsh/hosts/$DOTFILES_MACHINE.zsh"
  elif [[ -o interactive ]]; then
    print -u2 "zshenv: ~/.config/machine names '$DOTFILES_MACHINE', but ~/.config/zsh/hosts/$DOTFILES_MACHINE.zsh does not exist"
  fi
fi

# ── No FORCE_HYPERLINK in Claude Code's tool shells ──────────────────────
# rex.zsh and hosts/mini.zsh set it so Claude Code's own screen draws OSC 8
# links. Every program that reads it writes them, into a pipe too, and a shell
# Claude Code runs a tool in (CLAUDECODE) hands that output to the model, which
# reads the sequences as text. After the host file, so nothing sets it again.
if [[ -n ${CLAUDECODE-} ]]; then
  unset FORCE_HYPERLINK

  # Claude writes bash. An unmatched glob reaches the command as written, as
  # in bash, instead of aborting the line (`grep --include=*.ts`), and no one-
  # or two-letter alias breaks a helper named like it (`c() { … }`).
  # .zshrc drops oh-my-zsh's, which load after this.
  unsetopt NOMATCH
  unalias -m '?' '??'
fi

# ── EQUALS off ────────────────────────────────────────────  docs/zsh.md
# zsh expands a leading-`=` word to that command's path (`=ls` → /bin/ls),
# on assignment right-hand sides too (`x==ls`). Nothing here uses it, and it
# is fatal to agent-authored one-liners: `cat a; echo ====; cat b` becomes a
# lookup for a command named `===`, which aborts the eval'd line — so `cat b`
# silently never runs and only the trailing error says so. Here rather than
# in .zshrc because the shells that hit it are non-interactive.
unsetopt EQUALS
