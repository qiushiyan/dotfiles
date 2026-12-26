#!/usr/bin/env bash
# fresh-session.sh [account] [permission-mode] — start an interactive Claude Code session, let it
# answer one word, end it, and print its id for inventory.py. [account] is a directory under
# ~/.claude-accounts, its mail domain optional (default: this session's account); the mode
# defaults to the settings' own.
# It runs in its own tmux server, so it needs no terminal and touches none you have open.
set -euo pipefail
dir=${CLAUDE_CONFIG_DIR:-$HOME/.claude}
if [ -n "${1:-}" ]; then
  dir=$HOME/.claude-accounts/$1
  [ -d "$dir" ] || for dir in "$HOME/.claude-accounts/$1@"*; do break; done
fi
[ -f "$dir/settings.json" ] || { echo "no account at $dir" >&2; exit 1; }
id=$(uuidgen | tr '[:upper:]' '[:lower:]'); tm=(tmux -L "audit-$id")
mode=(); [ -z "${2:-}" ] || mode=(--permission-mode "$2")
trap '"${tm[@]}" kill-server 2>/dev/null || true' EXIT
"${tm[@]}" new-session -d -x 150 -y 45 -c "$HOME/dotfiles" \
  env -u CLAUDECODE -u REX_BLOCK -u CLAUDE_CODE_SESSION_ID CLAUDE_CONFIG_DIR="$dir" \
  claude --session-id "$id" --effort low ${mode[@]+"${mode[@]}"} 'Reply with the single word ok.'
for _ in $(seq 60); do
  sleep 1
  if grep -qs '"subtype":"turn_duration"' "$dir"/projects/*/"$id".jsonl; then echo "$id"; exit 0; fi
done
echo "no answer within 60 s; its screen:" >&2; "${tm[@]}" capture-pane -p >&2; exit 1
