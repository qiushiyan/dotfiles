# ~/.config/zsh/claude.zsh
# Claude Code launchers — one login per account, keyed by email.
# System model and use patterns: docs/claude-accounts.md.
#
# The filesystem is the account registry:
#   ~/.claude                      primary, logged in per machine (host file)
#   ~/.claude-accounts/<email>/    one dir per extra subscription
#   ~/.claude-accounts/.order      board display order (optional)
#   ~/.claude-accounts/state.json  headroom's own file — its request ledger,
#                                  the usage answers it fetched, session
#                                  re-homes. Nothing here reads or writes it.
#
# A distinct CLAUDE_CONFIG_DIR gives a session its own Keychain login (the
# credentials service name is suffixed with sha256(dir)[0:8]), so /login on
# one account never touches another and all tokens coexist. Account dirs are
# seeded with symlinks to the tracked config in dotfiles/claude/.claude —
# settings, skills, hooks, rules stay shared; login and prompt history stay
# per-account. Session transcripts are machine-global: every account's
# projects/ symlinks to ~/.claude/projects (seeded by `headroom accounts
# add`, verified by `headroom check`), so `x --resume <id>` continues any
# session on any account.
#
# Launch routing belongs to headroom (~/dev/headroom, installed to
# ~/.local/bin/headroom): `headroom launch` validates the account, verifies
# the shared-sessions topology, and builds the child environment from that
# decision alone — every inherited CLAUDE_CONFIG_DIR is stripped, exactly
# one is set for a non-primary — so a polluted shell (a multiplexer server
# started inside a Claude Code session) can never re-route a launch. These wrappers
# only add what is personal: the share source, flags and short aliases. The
# rule behind the split, learned twice: shell functions are frozen at shell
# init and live for weeks, so nothing that can misroute, mutate, or misparse
# belongs here — the binary is re-resolved from PATH at every keystroke.
#
#   x                     permissions bypassed, on the least-loaded account
#                         (headroom places every bare launch)
#   x-<email>             one session on a specific account, permissions
#                         bypassed — generated at shell init from the dirs;
#                         when the local part is unique (and isn't the
#                         primary's name or a reserved word) a short alias
#                         exists too (x-yan, …)
#   x-fable               ≡ x --model <the Fable in models.toml>
#   x-medium              ≡ x --effort medium
#   x-sessions / x-resume every interactive session on this machine, newest
#                         first, in fzf; Enter resumes the one picked with
#                         x --resume <id>, from the checkout it last ran in
#   x-accounts / x-acc    account board (headroom accounts --compact): one
#                         row per account, refreshing while it is open; it
#                         records nothing and starts no session
#   x-check               ≡ headroom check — verifies the reverse-engineered
#                         machinery after a Claude Code update
#   x-account             ≡ claude-account <name|email> [args...] — prompted
#                         (no bypass) session on that account
#   x-account-add         ≡ claude-account-add <email> — seed a new account
#                         dir, then /login
#   x-account-remove      ≡ claude-account-remove <email> — delete an
#                         account dir + its Keychain item (also removes
#                         stranded <dir>.lock vendor debris)
#
# To bypass permissions on every invocation instead — plain `claude`
# included — set  "permissions": { "defaultMode": "bypassPermissions" }  in
# claude/.claude/settings.json (shared by all accounts). PreToolUse hooks
# such as block-dangerous-git.py still fire and block in bypass mode.
#
# Every bypass launcher passes CLAUDE_X_BYPASS, one array, so a flag lands
# on all of them or none. permissions.deny rules survive bypass.
#
# Every launcher above that starts a session also takes `--fast`: that one
# session runs in fast mode, and nothing is saved (_claude_launch_args).
#
typeset -g CLAUDE_ACCOUNTS_ROOT="$HOME/.claude-accounts"
typeset -ga CLAUDE_X_BYPASS=(--dangerously-skip-permissions)
# Per-workspace effort for every launch that starts in $PWD (x, x-<name>,
# claude-account). The default stays settings.json's (modelSettings; a
# model with no entry runs at its own default); a launch inside a listed dir
# adds `--effort <level>`, which Claude Code applies to that one session and
# never saves. Pairs of <dir> <level> (low medium high xhigh max); a dir covers its subdirs, and the most
# specific match wins, so order carries no meaning. An explicit `--effort`
# on the command line beats the table; CLAUDE_CODE_EFFORT_LEVEL beats both.
# Like every table here, edits reach a shell at its next init (zshreload).
typeset -ga CLAUDE_X_EFFORT=(
  "$HOME/wiki"                high
  "$HOME/dotfiles"            high
  "$HOME/dev/qiushiyan.dev"   high
)
# The primary (default ~/.claude) answers to its login's local part, as every
# extra's short alias does. Which login it holds is a fact about the machine,
# so each host file names it with _claude_primary (below); until one does it
# is "primary", headroom's own name for a primary nothing names. headroom
# derives the local part from the logged-in email unless told, and its records
# name the dir, never the name: the pin keeps `--account <name>` and x-<name>
# agreeing across a primary logout, and changing it moves nothing. Exported:
# the launchers and hooks inherit it.
typeset -g CLAUDE_PRIMARY_NAME="primary"
export HEADROOM_PRIMARY_NAME="$CLAUDE_PRIMARY_NAME"
# The board advertises `headroom launch --account <name>` by default; this
# shell has x-<name> for every account, so let it promise that spelling.
export HEADROOM_LAUNCHER_FORMAT="x-%s"
# envoy (~/dev/envoy — what /consult and /review dispatch through) spawns the
# bare provider binary with its caller's environment unless told otherwise:
# a Claude voice then lands on whatever account the dispatching session is on.
# Route it through headroom instead, so every turn — fresh, resumed or a
# fan-out member — is placed on the least-loaded account at dispatch.
# envoy splits this on whitespace and runs no shell. Exported only when
# headroom exists: envoy never falls back from a configured launcher, so on a
# machine without headroom the variable must stay unset for envoy to work.
# (The Codex twin lives in codex.zsh.) whence -p, not $+commands: the first
# $commands lookup hashes every PATH dir, ~3 ms of every shell's startup.
if whence -p headroom >/dev/null; then
  # Envoy sets cwd to the target checkout before running this prefix.
  if whence -p planlab-overlay >/dev/null; then
    export ENVOY_CLAUDE_CMD="planlab-overlay --envoy-claude"
  else
    export ENVOY_CLAUDE_CMD="headroom launch --"
  fi
fi
# Local parts that never get a short launcher alias: x-<these> are utilities.
# Purely this file's concern — headroom advertises only the guaranteed
# x-<email> identities, so there is no naming policy to keep in sync anymore.
typeset -ga CLAUDE_X_RESERVED=(usage account account-add accounts acc check fable medium sessions resume)

# The launch layer both vendors share; codex.zsh, sourced after this file,
# uses it too.
#
# "headroom not found" is the one refusal a wrapper says itself (status 127);
# every later refusal is headroom's own. No fallback to the bare vendor binary.
_headroom_required() {  # <vendor>
  command -v headroom >/dev/null 2>&1 && return 0
  print -u2 "$1 accounts: headroom not found (is ~/.local/bin on PATH?) — $1 was not started"
  return 127
}

# Neither vendor has a switch for trusting every workspace: each records it
# per repository, and Claude Code per account as well. workspace-trust
# (scripts/) records ~/dev, ~/dotfiles and ~/wiki in every account's state,
# and the Planlab overlay's cache in every Claude account's, and every launch
# runs it first, so a new clone, a new account or the overlay's --add-dir is
# never asked about. It writes only when something is missing, and a launch never
# depends on its outcome; its header owns the rule and the cleanup (--prune).
#
# A run that had nothing to write still starts Python and walks ~/dev, 65 ms
# before every launch. So a clean run is remembered for the directory it was
# launched from, and a launch from a remembered directory skips it. The memo
# says nothing of the rule: it starts over when the set of account
# directories changes or it is a day old, which is how long trust taken away
# behind it (a hand-edited .claude.json) can go unrestored.
_workspace_trust() {
  emulate -L zsh
  whence -p workspace-trust >/dev/null || return 0
  zmodload zsh/datetime 2>/dev/null
  local memo=${XDG_CACHE_HOME:-$HOME/.cache}/workspace-trust.covered here=${PWD:A}
  local -a lines accounts=($HOME/.claude-accounts/*(/N:t) codex $HOME/.codex-accounts/*(/N:t))
  local -i current=0
  # Line 1 is when the memo was started, line 2 the accounts it holds for,
  # and the rest the directories a clean run was launched from.
  [[ -r $memo ]] && lines=("${(@f)$(<$memo)}")
  if [[ ${lines[1]-} == <-> && ${lines[2]-} == "${accounts[*]}" ]] \
      && (( EPOCHSECONDS - lines[1] < 86400 )); then
    current=1
    (( ${lines[(Ie)$here]} > 2 )) && return 0
  fi
  workspace-trust --quiet || return 0
  {
    if (( current )); then
      print -r -- $here >> $memo
    else
      mkdir -p ${memo:h} && print -rl -- $EPOCHSECONDS "${accounts[*]}" $here >| $memo
    fi
  } 2>/dev/null
  return 0
}

# Inside a Planlab checkout, claude-planlab-overlay (scripts/) rewrites a
# launch's args to this operator's view of the checkout: AGENTS.md without the
# team's Bench tracking and transcript text, and only the skills it keeps; its
# header owns the rule. It prints the args NUL-ended; anywhere else, or on any
# failure, it prints nothing and the args stand. The args land in $reply.
#
# Its checkout is a directory holding the team's Bench skill, so with no such
# directory above this one it would start Python (30 ms) to print nothing, and
# the launch does not run it. The overlay's `checkout` owns the full rule and
# says that this is the part of it relied on here.
_claude_overlay() {
  emulate -L zsh
  reply=("$@")
  local dir=${PWD:A}
  until [[ -d $dir/.agents/skills/pl-bench-tasks ]]; do
    [[ $dir == / ]] && return 0
    dir=${dir:h}
  done
  whence -p claude-planlab-overlay >/dev/null || return 0
  local out
  out=$(claude-planlab-overlay "$@") && [[ -n "$out" ]] || return 0
  reply=("${(@0)${out%$'\0'}}")
}

# _account_launchers <prefix> <root> <primary> <launch-fn> [reserved...]
# Defines <prefix>-<email> for every account dir under <root>, each running
# `<launch-fn> <email> "$@"`; it always exists and is the guaranteed identity.
# A short <prefix>-<local-part> alias is added only when the local part is
# unique among accounts, isn't the primary's name and isn't reserved for a
# utility, so a short name can never launch the wrong account; an alias a
# newly added account made ambiguous is dropped. <prefix>-<primary> runs
# `<launch-fn> <primary>`. Short aliases are the shell's convenience alone:
# headroom advertises the full identity. Runs at every shell init: one glob,
# no subprocess — startup-perf safe.
_account_launchers() {
  emulate -L zsh
  local prefix=$1 root=$2 primary=$3 launch=$4 d email name
  shift 4   # argv is now the reserved local parts
  local -a emails
  local -A count   # local part → number of accounts claiming it
  for d in "$root"/*(/N); do
    [[ "${d:t}" == *.lock ]] && continue  # stranded vendor lock dir, not an account
    emails+=("${d:t}")
    name="${${d:t}%%@*}"
    count[$name]=$(( ${count[$name]:-0} + 1 ))
  done
  for email in "${emails[@]}"; do
    name="${email%%@*}"
    functions[$prefix-$email]="$launch ${(q)email} \"\$@\""
    if [[ "$name" != "$email" && "$name" != "$primary" ]] && (( ! ${argv[(Ie)$name]} )); then
      if (( count[$name] == 1 )); then
        functions[$prefix-$name]="$launch ${(q)email} \"\$@\""
      else
        unfunction "$prefix-$name" 2>/dev/null || true
      fi
    fi
  done
  functions[$prefix-$primary]="$launch ${(q)primary} \"\$@\""
  # A primary named by its email answers to its local part too, unless an
  # extra account or a reserved launcher already holds it.
  name="${primary%%@*}"
  if [[ "$name" != "$primary" ]] && (( ! ${count[$name]:-0} )) && (( ! ${argv[(Ie)$name]} )); then
    functions[$prefix-$name]="$launch ${(q)primary} \"\$@\""
  fi
}

# Expand a personal shorthand to the canonical name headroom knows: the
# primary's name and full emails pass through, a unique local part becomes
# its email, the primary's included. Convenience only — headroom revalidates whatever this prints,
# so an ambiguous or stale shorthand fails there by name instead of routing
# anywhere.
_claude_canonical() {
  emulate -L zsh
  local q="$1" d
  local -a hits
  if [[ -z "$q" || "$q" == "$CLAUDE_PRIMARY_NAME" || -d "$CLAUDE_ACCOUNTS_ROOT/$q" ]]; then
    print -r -- "$q"
    return 0
  fi
  for d in "$CLAUDE_ACCOUNTS_ROOT"/*(/N); do
    [[ "${d:t}" == *.lock ]] && continue  # stranded vendor lock dir, not an account
    [[ "${${d:t}%%@*}" == "$q" ]] && hits+=("${d:t}")
  done
  (( ${#hits} == 1 )) && { print -r -- "${hits[1]}"; return 0 }
  # No extra claims it: the local part of a primary named by its email.
  (( ${#hits} == 0 )) && [[ "$q" == "${CLAUDE_PRIMARY_NAME%%@*}" && "$q" != "$CLAUDE_PRIMARY_NAME" ]] \
    && { print -r -- "$CLAUDE_PRIMARY_NAME"; return 0 }
  print -r -- "$q"
}

# The launcher to advertise for <email> — the short alias when it exists,
# else the guaranteed full-email selector.
_claude_selector() {
  emulate -L zsh
  local email="$1"
  local name="${email%%@*}"   # separate `local`: zsh expands a typeset's words before any assignment lands
  if [[ "$name" != "$email" && "$name" != "$CLAUDE_PRIMARY_NAME" ]] \
       && (( ! ${CLAUDE_X_RESERVED[(Ie)$name]} )) && (( ${+functions[x-$name]} )); then
    print -r -- "x-$name"
  else
    print -r -- "x-$email"
  fi
}

# x-* names for the whole toolkit, so one prefix reaches everything.
x-account()        { claude-account "$@" }
x-account-add()    { claude-account-add "$@" }
x-account-remove() { claude-account-remove "$@" }
x-check()       { headroom check "$@" }
# Account board (headroom accounts): live usage for every account, refreshing
# itself while it is open, and the account bare `x` would take next. It
# records nothing: `x` places every session, and `x-<name>` names one. The
# wrapper asks for the compact layout — one row per account, percent and
# time-to-reset per window, every warning at the row's end — a presentation
# flag and nothing more: same refresh, same data.
# The presentation choice lives here, in the shell layer, by design; bare
# `headroom` / `headroom accounts` keeps the block layout with bars.
x-accounts()    { headroom accounts --compact "$@" }
x-acc()         { x-accounts "$@" }
# Launch claude through headroom, which owns the whole decision: name
# validation, the shared-sessions topology check, and the child environment.
# This wrapper parses nothing back and checks nothing itself: a check that
# lives in a shell function is frozen at shell init, and a stale copy is worse
# than none.
#
#   _claude_launch <name|""> [claude args...]
#
# "" means a bare launch, which headroom places on the least-loaded account;
# a name headroom does not know refuses rather than silently becoming the
# primary with permissions bypassed.
#
# No fallback to bare `claude` when headroom is missing or refuses: a loud
# stop is recoverable, a silent wrong-account session is not. The unmanaged
# escape hatch is deliberately explicit —
#   env -u CLAUDE_CONFIG_DIR claude              # the primary
#   CLAUDE_CONFIG_DIR=<dir> claude               # a specific account
# — because in a polluted shell, bare `claude` is exactly the misroute the
# managed path exists to prevent.
#
# On the failure messages: "headroom not found" is this wrapper's to say
# (_headroom_required); every later refusal prints its own reason from
# headroom. Nothing is added to a nonzero exit after that point — post-exec
# it is claude's own status and must pass through untouched.
_claude_launch() {
  emulate -L zsh
  local sel="$1"; shift
  _headroom_required claude || return
  # Claude Code ignores TMPDIR: its temp base is CLAUDE_CODE_TMPDIR or a
  # hardcoded /tmp, with claude-<uid>/ appended (verified in the 2.1.215
  # binary). Uncomment to make Ctrl+G prompt files (and all other Claude
  # temp files — child-process caches included) land in ./.tmp instead;
  # cleanup becomes manual, so it stays off by default.
  # CLAUDE_CODE_TMPDIR="$PWD/.tmp" \
  _claude_launch_args "$@" || return
  set -- "${reply[@]}"
  _claude_overlay "$@"
  set -- "${reply[@]}"
  local -a effort=()
  if (( ! ${argv[(I)(--effort|--effort=*)]} )) && _claude_workspace_effort; then
    effort=(--effort "$REPLY")
  fi
  _workspace_trust
  if [[ -n "$sel" ]]; then
    headroom launch --account "$sel" -- "${effort[@]}" "$@"
  else
    headroom launch -- "${effort[@]}" "$@"
  fi
}

# Keep x-fable, start-session and Drive (including account switches) on
# the same Fable release. Only rewrite options before the prompt separator.
# `--fast` starts one session in fast mode: the wrapper swaps it for
# `--settings '{"fastMode":true}'`, which Claude Code applies to that session
# and never saves; settings.json's fastModePerSessionOptIn keeps a mid-session
# /fast from carrying over to the next one. Claude Code has no --fast of its
# own. Only words before a `--` are flags. One --settings per launch: --fast
# beside an explicit --settings is refused rather than letting one silently
# replace the other. The rewritten argv lands in $reply.
_claude_launch_args() {
  emulate -L zsh
  local a fast=0 ended=0
  reply=()
  for a in "$@"; do
    if (( ! ended )); then
      case "$a" in
        --fast) fast=1; continue ;;
        --model=fable) a=$(command models id fable) || return; a="--model=$a" ;;
        fable)
          if [[ "${reply[-1]-}" == --model ]]; then
            a=$(command models id fable) || return
          fi ;;
      esac
    fi
    [[ "$a" == -- ]] && ended=1
    reply+=("$a")
  done
  (( fast )) || return 0
  if (( ${reply[(I)(--settings|--settings=*)]} )); then
    print -u2 'claude: --fast is --settings {"fastMode":true}; put "fastMode": true in your own --settings instead — claude was not started'
    return 2
  fi
  reply=(--settings '{"fastMode":true}' "${reply[@]}")
}

# The level CLAUDE_X_EFFORT gives $PWD, in $REPLY; status 1 when no listed
# dir covers it. Both sides are resolved (:A), so a symlinked path matches
# its target and ~/dotfiles-old never matches ~/dotfiles.
_claude_workspace_effort() {
  emulate -L zsh
  local here="${PWD:A}" dir level root best=""
  REPLY=""
  for dir level in "${CLAUDE_X_EFFORT[@]}"; do
    root="${dir:A}"
    if [[ "$here" == "$root" || "$here" == "$root"/* ]] && (( ${#root} > ${#best} )); then
      best="$root" REPLY="$level"
    fi
  done
  [[ -n "$REPLY" ]]
}

# The x family's own help, printed when <arg>, a launcher's first, asks for
# it; status 1 otherwise. Later on, --help belongs to a claude subcommand.
_claude_x_help() {  # <arg>
  [[ "$1" == (-h|--help) ]] || return 1
  print -r -- 'x [--fast] [Claude Code arguments]

A wrapper for Claude Code: runs claude with permissions bypassed, on the
least-loaded account. It handles only the switches below; all other
arguments pass through to claude. Read claude --help for the commands and
options it accepts, and claude <command> --help for one of them.

  --fast          Fast mode, for this session only
  --model fable   The Fable release pinned in models.toml

Without --effort, some directories set their own level (CLAUDE_X_EFFORT).

  x-fable         Same as x --model fable
  x-medium        Same as x --effort medium
  x-<name>        x on that account; x-accounts lists them
  x-account <name>
                  That account, with permission prompts
  x-sessions      Pick a past session and resume it

  x --fast --resume <session-id>
  x -p "summarize this repo"'
}

# _claude_x <name|""> [claude args...]: a launch with permissions bypassed,
# what x and every generated x-<name> run.
_claude_x() {
  emulate -L zsh
  _claude_x_help "${2-}" && return
  local sel="$1"; shift
  _claude_launch "$sel" "${CLAUDE_X_BYPASS[@]}" "$@"
}

# Bypassed permissions on the least-loaded account: headroom places it.
x() { _claude_x "" "$@" }
# x on Fable, placed the same way.
x-fable() { _claude_x_help "${1-}" || x --model fable "$@" }
# x at medium effort, over CLAUDE_X_EFFORT's level for the directory.
x-medium() { _claude_x_help "${1-}" || x --effort medium "$@" }

# Every interactive Claude Code session on this machine, newest first, in
# fzf; Enter resumes the one picked. claude-sessions (scripts/) reads the
# transcript store and says where the session goes on working: the checkout
# it last ran in, an earlier one when that is gone, or the main checkout of a
# worktree since removed. The shell moves there and stays after claude
# exits; with nowhere to go it resumes here, since Claude Code takes a
# session id from any directory. The resume is `x --resume <id>`, so headroom
# puts it on the account that last drove it. ● marks a session a running
# claude has open, and picking one asks first: two processes appending to
# one transcript fork it.
#
#   x-sessions [--days N] [x args...]     N=0 lists every session (default 14)
x-sessions() {
  emulate -L zsh
  local days=14 tool
  case ${1-} in
    --days)   days=${2-}; shift; (( $# )) && shift ;;
    --days=*) days=${1#--days=}; shift ;;
  esac
  if [[ $days != <-> ]]; then
    print -u2 "x-sessions: --days takes a whole number of days, 0 for every session"
    return 2
  fi
  for tool in claude-sessions fzf; do
    whence -p $tool >/dev/null || { print -u2 "x-sessions: $tool not found"; return 127 }
  done
  local rows; rows=$(claude-sessions list --days $days) || return
  if [[ -z $rows ]]; then
    print -u2 "x-sessions: no interactive Claude Code session in the last $days days"
    return 1
  fi
  local -a lines=("${(@f)rows}")
  local header="${#lines} sessions"
  (( days )) && header+=", last $days days"
  local pick rc
  pick=$(print -r -- $rows | fzf --ansi --delimiter=$'\t' --with-nth=3.. --tiebreak=index \
      --layout=reverse --height=90% --prompt='resume> ' --header="$header · enter resumes" \
      --preview='claude-sessions preview {1}' --preview-window='down,50%,wrap')
  rc=$?
  (( rc == 1 || rc == 130 )) && return 0   # nothing matched, or Esc
  (( rc )) && return rc
  local id=${pick%%$'\t'*} rest=${pick#*$'\t'}
  local pid=${rest%%$'\t'*}
  if [[ -n $pid ]]; then
    # Asked here, not as read's prompt, which a shell with no terminal
    # replaces with an error of its own.
    print -nu2 "x-sessions: a running claude (pid $pid) has this session open; resume a second copy? [y/N] "
    if ! read -q 2>/dev/null; then
      print -u2
      return 1
    fi
    print -u2
  fi
  local dir
  if dir=$(claude-sessions where $id); then
    [[ $dir == ${PWD:A} ]] || builtin cd -- $dir || return
  else
    print -u2 "x-sessions: resuming in ${(D)PWD}"
  fi
  x "$@" --resume $id
}
x-resume() { x-sessions "$@" }

# Prompted (no bypass) session on the account named.
claude-account() {
  emulate -L zsh
  if [[ "${1-}" == (-h|--help) ]]; then
    print -r -- 'claude-account <name|email> [--fast] [Claude Code arguments]   (also x-account)

A wrapper for Claude Code: runs claude on the account named, with its normal
permission prompts. Arguments after the name are handled as x handles them:
see x --help for the switches, and claude --help for everything else.
x-accounts lists the accounts.'
    return
  fi
  if [[ -z "${1-}" ]]; then
    echo "usage: claude-account <name|email> [claude args...]" >&2
    return 1
  fi
  local name; name=$(_claude_canonical "$1"); shift
  _claude_launch "$name" "$@"
}

# Onboard a subscription: `headroom accounts add` owns the seeding (dir,
# projects/ → the machine-global store, the topology check it must pass);
# what is personal here is the share source — the tracked config package in
# this repo, every entry of it — and regenerating the launchers afterwards.
claude-account-add() {
  emulate -L zsh
  headroom accounts add --share-config="$HOME/dotfiles/claude/.claude" "$@" || return $?
  _claude_gen_launchers
  [[ "${1-}" == *@* ]] && echo "launcher: $(_claude_selector "$1")"
  return 0
}

# Retire a subscription (or delete stranded `<dir>.lock` debris): the engine
# refuses while a session is live, asks for the dir name back, deletes the
# account's own Keychain item and the dir, and scrubs `.order` and its
# reservation. Transcripts are machine-global and survive. This wrapper only
# drops the launchers the shell generated.
claude-account-remove() {
  emulate -L zsh
  headroom accounts remove "$@" || return $?
  local a
  for a in "$@"; do
    [[ "$a" == -* ]] && continue
    unfunction "x-$a" 2>/dev/null || true
  done
  _claude_gen_launchers
  echo "exec zsh drops stale short aliases"
  return 0
}

# One x-<name> per account dir (_account_launchers). Each starts one session
# on its account and nothing more: a named launch is scoped ("this session,
# that account"), and nothing in headroom records a default.
_claude_gen_launchers() {
  _account_launchers x "$CLAUDE_ACCOUNTS_ROOT" "$CLAUDE_PRIMARY_NAME" _claude_x "${CLAUDE_X_RESERVED[@]}"
}
_claude_gen_launchers

# _claude_primary <name>: this machine's primary answers to <name>, its login's
# local part. A host file calls it, after the launchers exist, so it moves
# them: the old name's launcher goes, and a short alias the old name held
# back comes back.
_claude_primary() {
  [[ -n "$1" && "$1" != "$CLAUDE_PRIMARY_NAME" ]] || return 0
  unfunction "x-$CLAUDE_PRIMARY_NAME" 2>/dev/null || true
  typeset -g CLAUDE_PRIMARY_NAME="$1"
  export HEADROOM_PRIMARY_NAME="$1"
  _claude_gen_launchers
}
