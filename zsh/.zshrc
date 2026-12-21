# --------------------------------------------------------------------
# 1. SHELL BEHAVIOR & HISTORY
# --------------------------------------------------------------------
set -o vi
HISTSIZE=100000
SAVEHIST=100000
HISTFILE=~/.zsh_history
setopt HIST_IGNORE_ALL_DUPS    # deduplicate older entries
setopt HIST_REDUCE_BLANKS      # strip extra whitespace
setopt SHARE_HISTORY           # share history across terminals
setopt INC_APPEND_HISTORY      # write immediately, not on exit

# 'v' in vi-mode opens current command in $EDITOR
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M vicmd 'v' edit-command-line

# Restore common Ctrl bindings in vi-insert mode (not bound by default)
bindkey -M viins '^L' clear-screen
bindkey -M vicmd '^L' clear-screen

# ── Ctrl+D ──────────────────────────────────────────────────────────────────
# One widget for both forms of Ctrl+D: the raw C0 byte and the CSI-u form a
# TUI leaves behind when it exits without popping the Kitty keyboard protocol,
# which zsh 5.9 cannot decode and so has no EOF meaning of its own. On a
# non-empty line it deletes or lists; on an empty one it exits.
_ctrl_d() {
  if [[ -n $BUFFER ]]; then
    zle delete-char-or-list
  else
    exit
  fi
}
zle -N _ctrl_d

# Bind once, from a one-shot precmd hook, so the binding lands after every
# plugin: oh-my-zsh runs `bindkey -e` when sourced (below), making emacs the
# active keymap despite `set -o vi` above, so a ^D bound at this point in
# viins/vicmd would sit in an inactive keymap. The CSI-u Ctrl+C/Ctrl+L binds
# below share the keymap trap; if they misbehave in emacs mode, bind them
# here. Verify in a fresh shell: `bindkey '^D'` prints `"^D" _ctrl_d`.
_ctrl_d_bind() {
  local m
  for m in emacs viins vicmd; do
    bindkey -M $m '^D'        _ctrl_d
    bindkey -M $m '\e[100;5u' _ctrl_d
  done
  add-zsh-hook -d precmd _ctrl_d_bind   # one-shot
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd _ctrl_d_bind
# ────────────────────────────────────────────────────────────────────────────

# Handle CSI u (Kitty Keyboard Protocol) encoded Ctrl keys.
# When a TUI exits without popping KKP, Ghostty sends CSI u sequences
# instead of raw C0 bytes. Zsh 5.9 can't decode these natively,
# so we bind the CSI u forms explicitly. Format: \e[<codepoint>;<modifier>u
# Modifier 5 = Ctrl. Ctrl+L/Ctrl+D are also forced via Ghostty text: keybinds.
bindkey -M viins '\e[99;5u'  send-break     # Ctrl+C (CSI u)
bindkey -M vicmd '\e[99;5u'  send-break     # Ctrl+C (CSI u)
bindkey -M viins '\e[108;5u' clear-screen   # Ctrl+L (CSI u)
bindkey -M vicmd '\e[108;5u' clear-screen   # Ctrl+L (CSI u)
# (Ctrl+D is bound in the block above, from a precmd hook.)

# Reduce vi mode key timeout (default 400ms eats characters after Esc/Ctrl sequences)
KEYTIMEOUT=10

# --------------------------------------------------------------------
# 2. ENVIRONMENT VARIABLES
# Shared by every machine: set a tool's variables only where the tool is
# installed, never by machine name (docs/zsh.md § Machines).
# --------------------------------------------------------------------
export ZSH="$HOME/.oh-my-zsh"
export VISUAL="nvim"
export EDITOR="nvim"

# GCP — only where gcloud is installed
if (( $+commands[gcloud] )); then
  export CLOUDSDK_PYTHON="/opt/homebrew/bin/python3.14"
  export USE_GKE_GCLOUD_AUTH_PLUGIN=True
fi

# Bun
export BUN_INSTALL="$HOME/.bun"

# Misc
export OBJC_DISABLE_INITIALIZE_FORK_SAFETY=YES
export ALLOW_PLAINTEXT_LISTENER=yes
export K9S_CONFIG_DIR="$HOME/.config/k9s"
export COREPACK_ENABLE_AUTO_PIN=0
export DISABLE_AUTO_TITLE=true

# Claude Code
export ENABLE_LSP_TOOLS=1

# Secrets, in two files. ~/.secrets.shared holds the keys both machines use
# and is carried between them by twin; ~/.secrets holds this machine's own
# and never leaves it. A key's reach is decided by the file it is written in.
[ -f ~/.secrets.shared ] && source ~/.secrets.shared
[ -f ~/.secrets ] && source ~/.secrets

# --------------------------------------------------------------------
# 3. OH-MY-ZSH
# --------------------------------------------------------------------
ZSH_THEME=""
plugins=(history zsh-autosuggestions)

# One fpath in every context, or oh-my-zsh deletes and rebuilds the completion
# dump (200-350 ms) whenever it differs from the recorded one. A `brew shellenv`
# line in a machine's ~/.zprofile exports FPATH, so without this a child shell
# inherits oh-my-zsh's entries and adds them again. Drop inherited oh-my-zsh entries, pin the two
# directories that only login shells add, and keep FPATH out of the
# environment. docs/zsh.md § Completion dump.
typeset -gU fpath
fpath=(/opt/homebrew/share/zsh/site-functions(N/) ${fpath:#$ZSH/*} $HOME/.orbstack/shell/completions/zsh(N/))
typeset +x FPATH

# Bind autosuggestion widgets once, at the first prompt, instead of rebinding
# every widget before every prompt. Safe while every widget exists by then:
# zsh-syntax-highlighting hooks zle-line-pre-redraw rather than wrapping
# widgets, and fzf, Oh My Posh and this file define theirs at startup.
ZSH_AUTOSUGGEST_MANUAL_REBIND=1

# No compaudit: oh-my-zsh runs it and then compinit runs it again, 10 ms a
# shell, to find completion directories another user could write to. Every
# directory on this fpath is this account's or Homebrew's.
ZSH_DISABLE_COMPFIX=true

# Never block interactive login shells (`drive open` uses `/bin/zsh -lic`) on
# an oh-my-zsh "[Y/n] Would you like to update?" prompt.
zstyle ':omz:update' mode disabled

source "$ZSH/oh-my-zsh.sh"

# --------------------------------------------------------------------
# 4. TOOL INIT (order matters — oh-my-posh must be last)
# --------------------------------------------------------------------
source "$HOME/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# Register git.zsh completions (compdef needs compinit, set up by oh-my-zsh
# above). git.zsh itself is already sourced once by .zshenv's *.zsh glob.
_git_zsh_register_completions

# nvm — lazy-loaded. toolchain.zsh resolved the default Node into $NVM_BIN;
# re-apply the shared tool paths after login-shell and plugin setup, which
# can reorder PATH. Only `nvm` itself is deferred (~200ms saved).
[ -f "$HOME/.config/zsh/toolchain.zsh" ] && source "$HOME/.config/zsh/toolchain.zsh"
# Homebrew's nvm where it is installed, else nvm's own installer's copy.
nvm() {
  unfunction nvm
  export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
  if [[ -s /opt/homebrew/opt/nvm/nvm.sh ]]; then
    . /opt/homebrew/opt/nvm/nvm.sh
    [ -s /opt/homebrew/opt/nvm/etc/bash_completion.d/nvm ] \
      && . /opt/homebrew/opt/nvm/etc/bash_completion.d/nvm
  else
    . "$NVM_DIR/nvm.sh"
    [ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"
  fi
  nvm "$@"
}

# _init_cached NAME COMMAND [ARG...]: the file to source for a tool's shell
# init, in REPLY. COMMAND's output is kept under ~/.cache/zsh-init and written
# again when the binary changes: its resolved path, which a Homebrew upgrade
# moves, and its modification time are the file's first line. A hit forks
# nothing, where `source <(tool init)` costs 3-6 ms a tool. The caller
# sources REPLY itself, at top level, so the init's own `typeset`s stay global.
_init_cached() {
  emulate -L zsh
  zmodload -F zsh/stat b:zstat 2>/dev/null || return 1
  local name=$1 bin=${commands[$2]:A} file sig first=
  shift
  [[ -n $bin ]] || return 1
  local -a mtime
  zstat -A mtime +mtime -- $bin 2>/dev/null || return 1
  sig="# $bin $mtime[1]"
  file=${XDG_CACHE_HOME:-$HOME/.cache}/zsh-init/$name.zsh
  [[ -r $file ]] && IFS= read -r first <$file
  if [[ $first != $sig ]]; then
    local out
    out=$("$@") && [[ -n $out ]] || return 1
    mkdir -p ${file:h} && print -r -- $sig$'\n'$out >| $file.$$ && mv -f $file.$$ $file || return 1
  fi
  REPLY=$file
}

# fzf
if _init_cached fzf fzf --zsh; then source $REPLY; else source <(fzf --zsh); fi

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# zoxide (directory jumping)
if _init_cached zoxide zoxide init zsh; then source $REPLY; else eval "$(zoxide init zsh)"; fi

# Google Cloud SDK
[ -f "$HOME/google-cloud-sdk/completion.zsh.inc" ] && source "$HOME/google-cloud-sdk/completion.zsh.inc"

# oh-my-posh (must be last — other tools can override shell integration)
eval "$(oh-my-posh init zsh --config ~/.config/ohmyposh/zen.omp.json)"

# Register after the prompt hooks: Oh My Posh consumes the command's exit status
# before cout finalizes the execution record.
_cout_setup

# --------------------------------------------------------------------
# 5. ALIASES
# Aliases live in ~/.config/zsh/aliases.zsh (auto-sourced by .zshenv).
# Add new aliases there, not here.
# --------------------------------------------------------------------
# Planlab Bedrock creds for the agent eval. Exports AWS_ACCESS_KEY_ID /
# AWS_SECRET_ACCESS_KEY / AWS_SESSION_TOKEN from the pl-bedrock profile
# so the @ai-sdk/amazon-bedrock provider (which doesn't read profiles)
# can authenticate. Refresh by re-pasting temp creds from the SSO
# portal's Access keys panel for planlab-ci → BedrockTokenGenerator.
pl-bedrock() {
  if ! aws configure export-credentials --profile pl-bedrock --format env >/dev/null 2>&1; then
    echo "pl-bedrock: profile not found or temp creds expired" >&2
    echo "  refresh from SSO portal → planlab-ci → BedrockTokenGenerator → Access keys" >&2
    return 1
  fi
  eval "$(aws configure export-credentials --profile pl-bedrock --format env)"
  echo "pl-bedrock: Bedrock creds loaded into shell"
}

# git() — the branch-creation guard and planlab's push --no-verify — lives in
# ~/.config/zsh/git.zsh. Don't define another git() here: it would replace that
# one in every interactive shell.

# Claude Code copies this shell's aliases into the ones it runs tools in; a
# helper it defines there must not collide with a short one (see .zshenv).
if [[ -n ${CLAUDECODE-} ]]; then
  unalias -m '?' '??'
fi
