# The second office mini, the office workstation (docs/qiushi-mini-2.md), where
# ~/.config/machine says `mini2`. .zshenv sources this last, in every shell.
# Only what is about being this machine belongs here; a tool's setup goes in
# the shared files behind a check for the tool.

# Machine badge: the shared oh-my-posh prompt reads it.
export PROMPT_MACHINE=mini2

# The login ~/.claude holds here; the primary answers to its local part
# (claude.zsh, _claude_primary).
(( $+functions[_claude_primary] )) && _claude_primary qiushi@planlab.ai   # x-qiushi too

# The other machine that drives these accounts, as ssh reaches it: headroom
# pulls its readings, so an account in use there reads current here too
# (headroom --help, HEADROOM_PEERS). The old mini stays out while it is idle.
export HEADROOM_PEERS=mac   # the laptop

# Temporary, from 2026-11-09: sessions that ran a command while an earlier
# VITEST_MAX_WORKERS cap was exported here carry it in their shell environment,
# and vitest applies it over fileParallelism: false, running serial suites in
# parallel. Remove once every session started before then has been restarted.
unset VITEST_MAX_WORKERS

# pnpm looks before every command whether node_modules is the lockfile's: 1.2 s,
# and 3 to 4 s with this machine busy. In planlab a merge installs what it changed
# instead (git/.config/git/install-after-merge); anywhere else, install by hand.
export pnpm_config_verify_deps_before_run=false

# Reached from the laptop over ssh as the mini is, so the same two fixes
# (hosts/mini.zsh says why): OSC 8 links over sshd, and URLs that follow the
# screen last typed at.
[[ -n $SSH_CONNECTION ]] && export FORCE_HYPERLINK=1
export BROWSER="$HOME/.local/bin/browser-clip"

# aws sso login's default flow redirects to a localhost listener here, which a
# browser on the laptop can't reach; the device-code flow works from any
# browser, at the desk or over ssh.
aws() {
  if [[ $1 == sso && $2 == login && " $* " != *" --use-device-code "* ]]; then
    command aws "$@" --use-device-code
  else
    command aws "$@"
  fi
}

alias v=nvim
