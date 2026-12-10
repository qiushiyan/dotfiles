#!/usr/bin/env zsh
# gwt's shell wrapper knows the binary's exact subcommands, enters the created worktree on --cd, and refuses --cd for any other subcommand.
# covers: zsh/.config/zsh/git.zsh
#
# The working tree's git.zsh against the installed gwt binary; every checkout
# and config stays in a temporary home.
emulate -L zsh
setopt err_exit pipe_fail
module="${0:A:h:h}/git.zsh"
binary="$(whence -p gwt)" || { print -u2 'gwt.test: install gwt on PATH first'; exit 1; }
sandbox="$(mktemp -d)"; sandbox="${sandbox:A}"
trap 'cd /; command rm -rf "$sandbox"' EXIT
export HOME="$sandbox" XDG_CONFIG_HOME="$sandbox/config"
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
unset GWT_CONFIG GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR
mkdir -p "$sandbox/bin" "$XDG_CONFIG_HOME/gwt"
cp "$binary" "$sandbox/bin/gwt"
# At a terminal gwt copies each new path; this stub keeps the real clipboard out.
print -r -- '#!/bin/sh
cat > "$HOME/clipboard"' > "$sandbox/bin/toclip"
chmod +x "$sandbox/bin/toclip"
export PATH="$sandbox/bin:$PATH"
source "$module"
# _gwt_commands is the binary's command list, the first words of the Commands
# block in gwt --help. A stale list once turned `gwt --cd list` into
# `gwt create list`.
binary_commands=(${(fu)"$(command gwt --help | sed -nE '/^Commands:/,/^$/s/^  ([a-z]+).*/\1/p')"})
[[ "${(o)binary_commands}" == "${(o)_gwt_commands}" ]] || {
  print -u2 "_gwt_commands ($_gwt_commands) differs from gwt --help ($binary_commands)"; exit 1
}
# A configured root with a space, from a linked worktree on another branch.
print 'worktree_root = "~/custom trees"' > "$XDG_CONFIG_HOME/gwt/config.toml"
command git init -q -b main "$sandbox/repo"
cd "$sandbox/repo"
command git config user.name Test
command git config user.email test@example.invalid
command git commit --allow-empty -qm initial
command git worktree add -qb topic "$sandbox/topic"
cd "$sandbox/topic"
command git commit --allow-empty -qm topic
# gwt --cd enters the created checkout in this shell.
gwt --cd -n feat/flag
[[ "$PWD" == "$sandbox/custom trees/repo/feat/flag" ]]
cd "$sandbox/topic"
# Every other subcommand refuses --cd, rather than becoming `gwt create <name>`.
rc=0; gwt --cd list -n 2>/dev/null || rc=$?
[[ $rc == 2 && "$PWD" == "$sandbox/topic" && ! -e "$sandbox/custom trees/repo/list" ]]
print 'PASS: subcommand list matches gwt --help, gwt --cd enters, and --cd is refused for list'
