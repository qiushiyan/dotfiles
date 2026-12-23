# ~/.config/zsh/agy.zsh
# Antigravity CLI (agy): trust every folder it starts in, and load Planlab-only
# personal rules via --add-dir when launched inside a Planlab checkout.
#
# agy asks "Do you trust the contents of this project?" in each folder it
# starts in. It records trust per exact folder in
# ~/.gemini/antigravity-cli/settings.json (trustedWorkspaces): a parent's
# entry covers nothing below it, no pattern matches, and no setting or flag
# trusts every folder, --dangerously-skip-permissions included (checked on
# agy 1.5.10). So this wrapper trusts the launch folder for that session
# alone, through --settings, which agy never saves: nothing piles up in the
# file. Share the same renderer with Envoy, preserving its own --add-dir.
if whence -p planlab-overlay >/dev/null; then
  export ENVOY_AGY_CMD="planlab-overlay --envoy-agy"
fi

agy() {
  emulate -L zsh
  if whence -p planlab-overlay >/dev/null; then
    command planlab-overlay --agy "$@"
  else
    command agy "$@"
  fi
}

# Explicit Neon launcher; delegates through agy() so folder trust still applies.
# agy() keeps the vendor's --help, since it goes by the vendor's name.
neon() {
  emulate -L zsh
  if [[ "${1-}" == (-h|--help) ]]; then
    print -r -- 'neon [agy arguments]

A wrapper for the Antigravity CLI: runs agy with the Neon model, trusting the
folder it starts in. It has no switches of its own; all arguments pass
through to agy. Read agy --help for the subcommands and options it accepts,
and agy help <subcommand> for one of them.

  neon --conversation <id>
  neon -p "summarize this repo"'
    return
  fi
  local id
  id=$(command models id neon) || return
  agy --model "$id" "$@"
}
