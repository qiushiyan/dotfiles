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
# file. A headless run (-p) is never asked, so envoy needs none of this.
#
# Inside a Planlab checkout (~/dev/planlab/main or ~/dev/.worktrees/main/*),
# the wrapper stages ~/.local/share/dotfiles/planlab-agy/AGENTS.md into an
# out-of-repo cache dir (~/.cache/agy-planlab) and passes it via --add-dir (and
# trustedWorkspaces). Staging outside ~/dotfiles prevents agy from walking up
# the dotfiles repo and loading ~/dotfiles/AGENTS.md into Planlab sessions.
#
# Everything else agy runs with is its settings.json, whose keys come from
# ~/.config/twin/agy through `twin dotfiles apply` (docs/twin.md). A command
# line that brings its own --settings goes through untouched.
agy() {
  emulate -L zsh
  if (( ${argv[(I)--settings(|=*)]} )); then
    command agy "$@"
    return
  fi
  local dir=${PWD:A}
  local esc_dir=${dir//\\/\\\\}
  esc_dir=${esc_dir//\"/\\\"}
  local trusted="\"$esc_dir\""
  local -a extra=()
  local pl_main="$HOME/dev/planlab/main"
  local pl_wt="$HOME/dev/.worktrees/main"
  pl_main=${pl_main:A}
  pl_wt=${pl_wt:A}
  local pl_src="${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles/planlab-agy/AGENTS.md"
  local pl_local="$HOME/dev/planlab/CLAUDE.local.md"
  if [[ -f "$pl_src" && ( "$dir" == "$pl_main" || "$dir" == "$pl_main"/* || "$dir" == "$pl_wt"/* ) ]]; then
    local pl_cache="${XDG_CACHE_HOME:-$HOME/.cache}/agy-planlab"
    mkdir -p "$pl_cache"
    local pl_tmp="$pl_cache/.AGENTS.md.tmp.$$"
    cat "$pl_src" > "$pl_tmp"
    if [[ -f "$pl_local" ]]; then
      printf '\n\n' >> "$pl_tmp"
      cat "$pl_local" >> "$pl_tmp"
    fi
    cmp -s "$pl_tmp" "$pl_cache/AGENTS.md" 2>/dev/null && rm -f "$pl_tmp" || mv "$pl_tmp" "$pl_cache/AGENTS.md"
    pl_cache=${pl_cache:A}
    local esc_pl=${pl_cache//\\/\\\\}
    esc_pl=${esc_pl//\"/\\\"}
    trusted="$trusted,\"$esc_pl\""
    extra=(--add-dir "$pl_cache")
  fi
  command agy --settings "{\"trustedWorkspaces\":[$trusted]}" "${extra[@]}" "$@"
}

# Explicit Neon launcher; delegates through agy() so folder trust still applies.
neon() {
  emulate -L zsh
  agy --model gemini-4-neon "$@"
}
