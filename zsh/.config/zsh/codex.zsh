# ~/.config/zsh/codex.zsh
# Codex CLI — several subscriptions, launched through headroom.
#
# The Codex counterpart of claude.zsh, deliberately smaller, and built on its
# shared launch layer (_headroom_required, _workspace_trust,
# _account_launchers), which .zshenv's glob sources first. One state dir
# ("home") per extra subscription lives at ~/.codex-accounts/<email>; the
# default ~/.codex is the primary. headroom's own files sit beside them:
#
#   ~/.codex-accounts/state.json  headroom's request ledger and the usage
#                                 responses it fetched — Codex's own, never
#                                 shared with Claude Code's
#
# Sessions are machine-global here too: every extra home's sessions/ is a
# symlink to ~/.codex/sessions (seeded by `headroom accounts add --vendor
# codex`), so Codex's own `resume` reaches any session from any account.
# Continuing a session on another account is naming it — `cx-<other> resume`
# (this directory's sessions) or `cx-<other> resume --all`.
#
# Launch routing belongs to headroom: `headroom launch --vendor codex`
# validates the account, verifies the sessions/ link, and builds the child
# environment from that decision alone — inherited CODEX_HOME,
# CODEX_SQLITE_HOME, CODEX_API_KEY and CODEX_ACCESS_TOKEN are stripped, and
# CODEX_HOME is set for an extra and absent for the primary.
#
#   astra [options] [args] Pin Astra for one session. See astra --help.
#   cx [args]              Headroom launcher for Drive, scripts and astra.
#   codex [args]           Launches as cx does in interactive zsh. Scripts and
#                          `command codex` reach the vendor binary directly.
#   cx-<email> [args]      Codex on that account, this session only.
#                          cx-<local-part> exists when the local part is
#                          unique, the primary's included; cx-qiushi ≡ ~/.codex
#   cx-accounts / cx-acc   Codex accounts only. `x-acc` shows Claude Code,
#                          Codex and Antigravity in one scrolling list.
#   cx-account-add <email> seed a new home (sessions/ link + shared config),
#                          then log in once: cx-<email> login
#
# There is no cx-account-remove: headroom refuses to remove a Codex home — it
# cannot tell whether a codex session is running on it — and names the
# directory to delete by hand.
#
# No bypass array here: approval_policy and sandbox_mode live in config.toml,
# which every home shares (see cx-account-add), so one edit lands on all.
typeset -g CODEX_ACCOUNTS_ROOT="$HOME/.codex-accounts"
typeset -g CODEX_PRIMARY_NAME="qiushi@planlab.ai"   # cx-qiushi ≡ default ~/.codex
# Pinned for the same reason as HEADROOM_PRIMARY_NAME: a derived name would
# change under a primary logout, and cx-<name> with it. headroom's records
# name the dir, so the pin is for the launchers alone.
export HEADROOM_CODEX_PRIMARY_NAME="$CODEX_PRIMARY_NAME"
# The board's captions promise the spelling that resolves in this shell.
# (Its log-in hints keep the engine's own spelling on purpose.)
export HEADROOM_CODEX_LAUNCHER_FORMAT="cx-%s"
# envoy's Codex voices would otherwise always run on ~/.codex — no Claude
# session carries a CODEX_HOME to inherit — whatever the quota says. See the
# ENVOY_CLAUDE_CMD note in claude.zsh for why this is guarded.
if whence -p headroom >/dev/null; then
  export ENVOY_CODEX_CMD="headroom launch --vendor codex --"
fi
# The Planlab team's hooks run under Codex too and read these to stay quiet;
# Codex has no settings env, so they ride the shell. Claude gets them from
# claude/.claude/settings.json's env, which also covers launches from no shell.
export PLANLAB_BENCH_REMINDERS=off PLANLAB_CORPUS_REMINDERS=off
# Local parts that never get a short launcher alias: cx-<these> are utilities.
typeset -ga CODEX_CX_RESERVED=(account-add accounts acc)

# Launch codex through headroom. "" means a bare launch, which headroom places
# on the least-loaded account. No fallback to the binary when headroom is
# missing or refuses: a loud failure beats a session on the wrong account.
_codex_launch() {
  emulate -L zsh
  local sel="$1"; shift
  _headroom_required codex || return
  _workspace_trust
  if [[ -n "$sel" ]]; then
    headroom launch --vendor codex --account "$sel" -- "$@"
  else
    headroom launch --vendor codex -- "$@"
  fi
}

# _cx <name|""> [codex args...]: what cx and every generated cx-<name> run.
# Only a first --help is the wrapper's; after a subcommand it is codex's.
_cx() {
  emulate -L zsh
  if [[ "${2-}" == (-h|--help) ]]; then
    print -r -- 'cx [Codex arguments]

A wrapper for the Codex CLI: runs codex on the least-loaded account. It has
no switches of its own; all arguments pass through to codex unchanged. Read
codex --help for the subcommands and options it accepts, and
codex <subcommand> --help for one of them.

  astra           The Astra model, with window and effort switches;
                  see astra --help
  cx-<name>       cx on that account; cx-accounts lists them

  cx resume --last
  cx-<name> login'
    return
  fi
  _codex_launch "$@"
}
cx() { _cx "" "$@" }

# Under the vendor's own name, --help stays the vendor's.
if [[ -o interactive ]]; then
  codex() { _codex_launch "" "$@" }
fi

astra() {
  emulate -L zsh
  local -a window effort
  # Stop at the first Codex argument so prompts and subcommands stay intact.
  while (( $# )); do
    case $1 in
      --long) window=(-c model_context_window=400000 -c model_auto_compact_token_limit=360000) ;;
      --medium|--high|--persistent) effort=(-c "model_reasoning_effort=${1#--}") ;;
      -h|--help)
        print -r -- 'astra [--long] [--medium | --high | --persistent] [Codex arguments]

A wrapper for the Codex CLI: runs codex with the Astra model on the
least-loaded account. It handles only the switches below; all other
arguments pass through to codex unchanged. Read codex --help for the
subcommands and options it accepts, and codex <subcommand> --help for
one of them.

  --long          400k context, compact at 360k
  --medium        Medium reasoning effort (astra-medium adds --long)
  --high          High reasoning effort
  --persistent    Keep working on a long-running task

Omit either choice to keep its default. Put these switches first: from the
first other argument on, everything goes to codex.

  astra --long --medium resume --last
  astra --high exec "run the tests"'
        return ;;
      *) break ;;
    esac
    shift
  done
  local id
  id=$(command models id astra) || return
  # Model overrides normally select embedded Codex, inaccessible to !fast.
  # Let Headroom pick the account before starting a private server and UI.
  if [[ -t 0 && -t 1 ]] && (( $#window + $#effort )); then
    case ${1-} in
      ''|resume|fork|--|*' '*)
        local -x ASTRA_ORIGINAL_PATH="$PATH"
        local -x PATH="$HOME/.config/zsh/astra-bin:$PATH" ;;
    esac
  fi
  cx --model "$id" "${window[@]}" "${effort[@]}" "$@"
}

astra-medium() { astra --long --medium "$@" }

cx-accounts() { headroom accounts --compact --vendor codex "$@" }
cx-acc()      { cx-accounts "$@" }

# Onboard a subscription: headroom seeds the home (the sessions/ link, the
# topology check launch applies) and shares the primary home's config:
# ~/.codex/config.toml, which `twin dotfiles apply` renders on each machine,
# and the AGENTS.md and themes this repo stows beside it. Approvals, models
# and instructions are then one edit for every account. Then regenerate the
# launchers so cx-<email> exists in this shell without a restart.
cx-account-add() {
  emulate -L zsh
  headroom accounts add --vendor codex --share-config "$@" || return $?
  _codex_gen_launchers
}

# One cx-<name> per account home; the naming rule is _account_launchers'
# (claude.zsh).
_codex_gen_launchers() {
  _account_launchers cx "$CODEX_ACCOUNTS_ROOT" "$CODEX_PRIMARY_NAME" _cx "${CODEX_CX_RESERVED[@]}"
}
_codex_gen_launchers
