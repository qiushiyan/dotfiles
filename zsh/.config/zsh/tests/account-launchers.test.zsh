#!/usr/bin/env zsh
# Which account each x-*/cx-* launcher hands headroom, and what a launch carries: effort, --fast, overlay args; whose --help each prints; workspace-trust runs first and never blocks.
# covers: zsh/.config/zsh/astra-bin/codex scripts/.local/bin/models scripts/.local/share/dotfiles/models.toml zsh/.config/zsh/claude.zsh zsh/.config/zsh/codex.zsh zsh/.config/zsh/agy.zsh
#
# A short alias that pointed at the wrong account would start a
# bypass-permissions session there. Each probe is a `zsh -f` sourcing the
# working tree's modules in .zshenv's order, with a throwaway $HOME holding
# both accounts roots and a stub headroom first on PATH that only logs its
# arguments; headroom's own validation is tested in ~/dev/headroom.

emulate -L zsh
setopt pipe_fail no_unset

DOT="${0:A:h:h:h:h:h}"
MODS="$DOT/zsh/.config/zsh"
ZSH_BIN=$(whence -p zsh)
PYTHON=$(whence -p python3)
typeset -i PASS=0 FAIL=0
# The release models.toml gives a name, read apart from the code under test.
model_id() { sed -n "s/^$1 *= *\"[a-z]*:\([^:\"]*\).*/\1/p" "$DOT/scripts/.local/share/dotfiles/models.toml" }

t() {
  local name="$1"; shift
  local log; log=$(mktemp "${TMPDIR:-/tmp}/al-test-log.XXXXXX")
  if "$@" >"$log" 2>&1; then
    (( PASS++ )) || true
    print -r -- "PASS $name"
  else
    (( FAIL++ )) || true
    print -r -- "FAIL $name"
    sed 's/^/    /' "$log"
  fi
  rm -f "$log"
}

# sandbox <account dir>...: a fresh $HOME whose ~/.claude-accounts and
# ~/.codex-accounts both hold the given dirs, and the logging headroom stub.
# The stub's `accounts add` creates the dir, as the real one does.
sandbox() {
  SB=$(mktemp -d "${${TMPDIR:-/tmp}%/}/al-test.XXXXXX") || return 1
  H="$SB/home"
  mkdir -p "$SB/bin" "$H/.claude-accounts" "$H/.codex-accounts"
  local d
  for d in "$@"; do mkdir -p "$H/.claude-accounts/$d" "$H/.codex-accounts/$d"; done
  cat >"$SB/bin/headroom" <<EOS
#!/bin/sh
printf '%s\n' "\$*" > "$SB/headroom.log"
if [ "\$1 \$2" = "accounts add" ]; then
  root="$H/.claude-accounts"
  case " \$* " in *" --vendor codex "*) root="$H/.codex-accounts" ;; esac
  for a; do last=\$a; done
  mkdir -p "\$root/\$last"
fi
EOS
  print -r -- "#!/bin/sh
exec '$PYTHON' '$DOT/scripts/.local/bin/models' \"\$@\"" >"$SB/bin/models"
  chmod +x "$SB/bin/headroom" "$SB/bin/models"
}

# probe <script> [-i]: the launcher modules, sourced as .zshenv does, then
# <script>, in which `route <fn>...` prints "<fn> => <headroom argv>" or
# "<fn> => absent". It runs in $AL_CWD, or the sandbox, never where the suite
# was started: a launch reads the directory it is in, and the memo of covered
# directories lands under the sandbox $HOME.
probe() {
  env -i HOME="$H" PATH="$SB/bin:/usr/bin:/bin" "$ZSH_BIN" -f "${@:2}" -c '
    cd -q -- $3 || exit 1
    log=$2/headroom.log
    for f in "$1"/{claude,codex,agy}.zsh; do source "$f"; done
    route() {
      local fn
      for fn; do
        if (( $+functions[$fn] )); then
          : >| $log; $fn >/dev/null 2>&1
          print -r -- "$fn => $(<$log)"
        else
          print -r -- "$fn => absent"
        fi
      done
    }
    '"$1" zsh "$MODS" "$SB" "${AL_CWD:-$SB}"
}

# expect <output> <fn> <want-pattern>...: each pair must appear as a line.
expect() {
  local out="$1" fn want line bad=0; shift
  local -a lines=("${(@f)out}")
  for fn want in "$@"; do
    line=${(M)lines:#"$fn => "*}
    if [[ "$line" != "$fn => "$~want ]]; then
      print -r -- "$fn: want ${(qqq)want}, got ${(qqq)line}"
      bad=1
    fi
  done
  return bad
}

ACCOUNTS=(yan@a.com dup@a.com dup@b.com qiushi@b.com qiushi.yann@b.com acc@a.com yan@a.com.lock)

# Every host file names its primary by email. Its local part is the primary's
# short alias only while no extra account claims it (me@c.com); an extra that
# does (qiushi@b.com) keeps it, and _claude_canonical, behind x-account, agrees.
test_claude_launcher_names() {
  sandbox $ACCOUNTS || return 1
  local B='-- --dangerously-skip-permissions'
  expect "$(probe '_claude_primary me@c.com
    route x-me x-me@c.com
    print -r -- "canonical => $(_claude_canonical me)"
    _claude_primary qiushi@c.com
    print -r -- "export => $HEADROOM_PRIMARY_NAME"
    route x-yan x-yan@a.com x-dup x-dup@a.com x-dup@b.com x-qiushi x-qiushi@b.com x-qiushi@c.com x-qiushi.yann x-acc x-acc@a.com x-yan@a.com.lock
    print -r -- "canonical-claimed => $(_claude_canonical qiushi)"')" \
    x-me              "launch --account me@c.com $B" \
    x-me@c.com        "launch --account me@c.com $B" \
    canonical         me@c.com \
    export            qiushi@c.com \
    x-yan             "launch --account yan@a.com $B" \
    x-yan@a.com       "launch --account yan@a.com $B" \
    x-dup             absent \
    x-dup@a.com       "launch --account dup@a.com $B" \
    x-dup@b.com       "launch --account dup@b.com $B" \
    x-qiushi          "launch --account qiushi@b.com $B" \
    x-qiushi@b.com    "launch --account qiushi@b.com $B" \
    x-qiushi@c.com    "launch --account qiushi@c.com $B" \
    x-qiushi.yann     "launch --account qiushi.yann@b.com $B" \
    x-acc             "accounts --compact" \
    x-acc@a.com       "launch --account acc@a.com $B" \
    x-yan@a.com.lock  absent \
    canonical-claimed qiushi@b.com
}

# Codex shares _account_launchers; its delta is the vendor flag, its own
# primary's local part, and the board name.
test_codex_launcher_names() {
  sandbox $ACCOUNTS || return 1
  local V='launch --vendor codex'
  expect "$(probe 'CODEX_PRIMARY_NAME=me@c.com; _codex_gen_launchers
    route cx-yan cx-me cx-acc')" \
    cx-yan            "$V --account yan@a.com --" \
    cx-me             "$V --account me@c.com --" \
    cx-acc            "accounts --compact --vendor codex"
}

test_codex_session_launchers() {
  sandbox || return 1
  ln -s /bin/echo "$SB/bin/codex"
  local V='launch --vendor codex --'
  local long='-c model_context_window=400000 -c model_auto_compact_token_limit=360000'
  local astra="$V --model $(model_id astra)"
  expect "$(probe 'route codex astra astra-medium
    astra-medium resume --last; print -r -- "shortcut => $(<$log)"
    astra --long --medium; print -r -- "medium => $(<$log)"
    astra --medium --long resume --last; print -r -- "resume => $(<$log)"
    astra --persistent --long; print -r -- "persistent => $(<$log)"
    astra --high -- --medium; print -r -- "literal => $(<$log)"
    cx -- "keep --persistent literal"; print -r -- "prompt => $(<$log)"
    command codex direct "=>" vendor' -i)" \
    codex        "$V" \
    astra        "$astra" \
    astra-medium "$astra $long -c model_reasoning_effort=medium" \
    shortcut     "$astra $long -c model_reasoning_effort=medium resume --last" \
    medium       "$astra $long -c model_reasoning_effort=medium" \
    resume       "$astra $long -c model_reasoning_effort=medium resume --last" \
    persistent   "$astra $long -c model_reasoning_effort=persistent" \
    literal      "$astra -c model_reasoning_effort=high -- --medium" \
    prompt       "$V -- keep --persistent literal" \
    direct       vendor || return 1
  expect "$(probe 'codex script "=>" vendor')" script vendor
}

# A wrapper answers a first --help itself and starts nothing; after a
# subcommand, or under the vendor's own name, --help reaches the vendor.
test_wrapper_help() {
  sandbox yan@a.com || return 1
  ln -s /bin/echo "$SB/bin/agy"
  local B='launch -- --dangerously-skip-permissions' V='launch --vendor codex --'
  local -a want
  local c h usage vendor
  for c usage vendor in \
      x              'x ?--fast?*' 'Claude Code' \
      x-yan          'x ?--fast?*' 'Claude Code' \
      x-fable        'x ?--fast?*' 'Claude Code' \
      x-medium       'x ?--fast?*' 'Claude Code' \
      claude-account 'claude-account <*'   'Claude Code' \
      x-account      'claude-account <*'   'Claude Code' \
      cx             'cx ?Codex*'         'the Codex CLI' \
      cx-yan         'cx ?Codex*'         'the Codex CLI' \
      astra          'astra ?--long?*'   'the Codex CLI' \
      astra-medium   'astra ?--long?*'   'the Codex CLI' \
      neon           'neon ?agy*'         'the Antigravity CLI'; do
    for h in --help -h; do
      want+=("$c $h" "$usage | A wrapper for $vendor | ")
    done
  done
  expect "$(probe 'first() {
      : >| $log
      local -a out=("${(@f)$("$@")}")
      print -r -- "$* => ${out[1]} | ${out[3]%%:*} | $(<$log)"
    }
    for c in x x-yan x-fable x-medium claude-account x-account cx cx-yan astra astra-medium neon; do
      first $c --help; first $c -h
    done
    x mcp --help; print -r -- "x-sub => $(<$log)"
    cx exec --help; print -r -- "cx-sub => $(<$log)"
    codex --help; print -r -- "codex => $(<$log)"
    print -r -- "neon-sub => $(neon mcp --help)"
    print -r -- "agy => $(agy --help)"' -i)" \
    "${want[@]}" \
    x-sub    "$B mcp --help" \
    cx-sub   "$V exec --help" \
    codex    "$V --help" \
    neon-sub "--model $(model_id neon) mcp --help" \
    agy      "--help"
}

# Every launcher that starts a session runs workspace-trust before headroom
# and launches whatever it returns: the stub fails each time, as the real one
# does while Claude Code holds .claude.json.lock.
test_launchers_record_trust_first() {
  sandbox yan@a.com || return 1
  cat >"$SB/bin/workspace-trust" <<EOS
#!/bin/sh
if [ -s "$SB/headroom.log" ]; then echo "after headroom" >> "$SB/trust.log"
else echo "\$*" >> "$SB/trust.log"; fi
exit 1
EOS
  chmod +x "$SB/bin/workspace-trust"
  local B='-- --dangerously-skip-permissions'
  expect "$(probe 'route x x-yan cx cx-yan')" \
    x         "launch $B" \
    x-yan     "launch --account yan@a.com $B" \
    cx        "launch --vendor codex --" \
    cx-yan    "launch --vendor codex --account yan@a.com --" || return 1
  local got="$(<"$SB/trust.log")"
  [[ "$got" == $'--quiet\n--quiet\n--quiet\n--quiet' ]] \
    || { print -r -- "workspace-trust ran as: ${(qqq)got}"; return 1 }
}

# Drive can resume on another account. Its model must match the hand launch.
test_fable_launch() {
  sandbox yan@a.com || return 1
  local B='--dangerously-skip-permissions'" --model $(model_id fable)"
  expect "$(probe 'resume_other() { x-yan --model fable --effort high --resume abc }
    route x-fable resume_other')" \
    x-fable "launch -- $B" \
    resume_other "launch --account yan@a.com -- $B --effort high --resume abc"
}

# Inside a dir CLAUDE_X_EFFORT lists, a launch gets its --effort, which
# x-medium's own replaces; x --fast becomes the one-session fastMode setting,
# and claude never sees a --fast.
test_launch_carries_effort_and_fast() {
  sandbox || return 1
  mkdir -p "$H/dotfiles/sub"
  local B='--dangerously-skip-permissions'
  expect "$(AL_CWD="$H/dotfiles/sub" probe 'route x x-medium')" \
    x        "launch -- --effort high $B" \
    x-medium "launch -- $B --effort medium" || return 1
  expect "$(probe 'xfast() { x --fast }; route xfast')" \
    xfast "launch -- --settings {\"fastMode\":true} $B"
}

# A Claude launch hands headroom the args claude-planlab-overlay prints,
# NUL-ended, an empty one kept (lost, --tools would swallow the next flag); an
# overlay that fails leaves the launch's own args. The overlay runs only under
# a directory holding the team's Bench skill. The real overlay is never on the
# sandbox PATH, so the other cases run without one.
test_launchers_take_the_overlay_args() {
  sandbox yan@a.com || return 1
  mkdir -p "$SB/checkout/.agents/skills/pl-bench-tasks" "$SB/checkout/apps/web"
  local AL_CWD="$SB/checkout/apps/web"
  export AL_CWD
  cat >"$SB/bin/claude-planlab-overlay" <<'EOS'
#!/bin/sh
printf -- '--settings\0/tmp/s.json\0--tools\0\0'
for a; do printf '%s\0' "$a"; done
EOS
  chmod +x "$SB/bin/claude-planlab-overlay"
  local B='--dangerously-skip-permissions'
  expect "$(probe 'route x x-yan')" \
    x     "launch -- --settings /tmp/s.json --tools  $B" \
    x-yan "launch --account yan@a.com -- --settings /tmp/s.json --tools  $B" || return 1
  printf '#!/bin/sh\nprintf -- "--half\\0"\nexit 1\n' >"$SB/bin/claude-planlab-overlay"
  expect "$(probe 'route x')" x "launch -- $B" || return 1
  unset AL_CWD
}

test_envoy_prefixes() {
  sandbox || return 1
  local show='print -r -- "$ENVOY_CLAUDE_CMD|${ENVOY_AGY_CMD-}"'
  [[ "$(probe "$show")" == "headroom launch --|" ]] || return 1
  ln -s /usr/bin/true "$SB/bin/planlab-overlay"
  [[ "$(probe "$show")" == "planlab-overlay --envoy-claude|planlab-overlay --envoy-agy" ]]
}

# A private server must see the selected account and the long window. The UI
# must receive the same socket and the original resume arguments.
test_astra_server() {
  sandbox || return 1
  cat > "$SB/bin/codex" <<'PYTHON'
#!/usr/bin/env python3
import os, signal, socket, sys
from pathlib import Path

sock = Path(os.environ["ASTRA_CODEX_SOCKET"])
assert os.environ["CODEX_HOME"] == str(Path.home() / "selected")
assert "ASTRA_ORIGINAL_PATH" not in os.environ
endpoint = "unix://" + str(sock)
settings = ["-c", "model_context_window=400000", "-c", "model_reasoning_effort=medium"]
if sys.argv[1] == "app-server":
    assert sys.argv[2:] == ["--listen", endpoint, *settings]
    listener = socket.socket(socket.AF_UNIX)
    listener.bind(str(sock))
    signal.pause()
else:
    assert sys.argv[1:] == ["--remote", endpoint, "--model", "test", *settings, "resume", "test-id"]
    assert sock.is_socket()
    print(sock)
PYTHON
  chmod +x "$SB/bin/codex"
  local sock
  sock=$(HOME="$H" CODEX_HOME="$H/selected" ASTRA_ORIGINAL_PATH="$SB/bin:$PATH" \
    "$MODS/astra-bin/codex" --model test -c model_context_window=400000 \
    -c model_reasoning_effort=medium resume test-id) || return 1
  [[ -n "$sock" && ! -e "${sock:h}" ]]
}

t "Astra preserves the account and window and cleans up the server" test_astra_server
t "Envoy prefixes follow available executables" test_envoy_prefixes
t "x-* launchers: names and the account each reaches"   test_claude_launcher_names
t "cx-* launchers: the Codex delta"                      test_codex_launcher_names
t "Codex sessions use headroom, scripts and command codex bypass it" test_codex_session_launchers
t "wrappers print their own help, vendors keep theirs"  test_wrapper_help
t "session launchers run workspace-trust first"         test_launchers_record_trust_first
t "Fable stays pinned on an account switch" test_fable_launch
t "a launch carries workspace effort and --fast"        test_launch_carries_effort_and_fast
t "claude launches take the overlay's args"             test_launchers_take_the_overlay_args

rm -rf "${TMPDIR:-/tmp}"/al-test.*(N)
print -r -- "----"
print -r -- "$PASS passed, $FAIL failed"
(( FAIL == 0 ))
