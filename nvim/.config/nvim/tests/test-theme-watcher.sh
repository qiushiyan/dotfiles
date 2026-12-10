#!/usr/bin/env bash
# A running Neovim applies the theme that theme-set writes to ~/.config/terminal-theme by atomic rename.
# covers: nvim/.config/nvim/init.lua nvim/.config/nvim/lua/* nvim/.config/nvim/colors/*
# covers: nvim/.config/nvim/lazy-lock.json
#
# Isolation: a temp HOME holds ~/.config/terminal-theme (the startup theme and
# the live-swap watcher's file); XDG config links the working tree's config,
# XDG state/cache are temp; TMUX/TMUX_PANE are unset so the path-publishing
# autocmd cannot reach the live tmux server. Plugins are read from the real
# ~/.local/share/nvim.

set -u
REPO_NVIM=$(cd "$(dirname "$0")/.." && pwd)
REAL_DATA=${XDG_DATA_HOME:-$HOME/.local/share}
T=$(cd "$(mktemp -d)" && pwd -P)
trap 'rm -rf "$T"' EXIT
FAIL=0

mkdir -p "$T/home/.config" "$T/cfg" "$T/state" "$T/cache"
ln -s "$REPO_NVIM" "$T/cfg/nvim"
export HOME="$T/home" XDG_CONFIG_HOME="$T/cfg" XDG_DATA_HOME="$REAL_DATA" \
  XDG_STATE_HOME="$T/state" XDG_CACHE_HOME="$T/cache" TERMINAL_THEME=
unset TMUX TMUX_PANE
SOCK="$T/n.sock"

ok() { echo "ok   $1"; }
bad() { echo "FAIL $1: $2"; FAIL=1; }
R() { nvim --server "$SOCK" --remote-expr "$1" 2>/dev/null; }

# Start nvim on terminal theme $1; fire UIEnter, which headless never does, so
# lazy.nvim's VeryLazy loads config/autocmds.lua (which registers the watcher)
# as it would under a UI. lualine's highlight marks that VeryLazy has run.
start() {
  printf '%s\n' "$1" >"$HOME/.config/terminal-theme"
  rm -f "$SOCK"
  nvim --headless --listen "$SOCK" "$T/x.txt" >/dev/null 2>&1 &
  NVIM_PID=$!
  for _ in $(seq 50); do
    [ -S "$SOCK" ] && [ "$(R 'v:vim_did_enter')" = 1 ] && break
    sleep 0.1
  done
  R 'execute("doautocmd UIEnter")' >/dev/null
  for _ in $(seq 30); do
    [ "$(R 'hlexists("lualine_a_normal")')" = 1 ] && break
    sleep 0.1
  done
}
stop() { kill "$NVIM_PID" 2>/dev/null; wait "$NVIM_PID" 2>/dev/null; }

# W1: a live switch arrives the way theme-set sends it, an atomic rewrite of
# the theme file, so the file watcher (config/theme.lua, registered from
# config/autocmds.lua) is what has to apply it; it polls once a second.
start tokyo_night_moon
printf 'vellum\n' >"$HOME/.config/terminal-theme.tmp"
mv -f "$HOME/.config/terminal-theme.tmp" "$HOME/.config/terminal-theme"
for _ in $(seq 50); do
  [ "$(R 'g:colors_name')" = vellum ] && break
  sleep 0.1
done
[ "$(R 'g:colors_name')" = vellum ] && ok "W1 the watcher applies the rewritten theme" \
  || bad W1 "colorscheme still $(R 'g:colors_name') after the theme file changed"
stop

exit $FAIL
