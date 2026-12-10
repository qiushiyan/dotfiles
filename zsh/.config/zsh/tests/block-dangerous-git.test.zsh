#!/usr/bin/env zsh
# Force/mirror pushes, work-destroying git, unbypassed `branch -D` and misordered macOS pkill are refused wherever the shell runs them; leases, daily commands and quoted text pass.
# covers: claude/.claude/hooks/block-dangerous-git.py claude/.claude/settings.json
#
# Drives the WORKING-TREE hook with synthetic PreToolUse payloads on stdin; the
# hook reads stdin and writes stderr only, so no sandbox is needed. Exit 2 = the
# hook refused the command, exit 0 = passed through. This suite owns the shell
# lexer the other Claude hooks import from this file, and the settings row
# that wires all five hooks.

emulate -L zsh
setopt pipe_fail no_unset

DOT="${0:A:h:h:h:h:h}"
HOOK="$DOT/claude/.claude/hooks/block-dangerous-git.py"
typeset -i PASS=0 FAIL=0

[[ -x "$HOOK" ]] || { print -u2 "block-dangerous-git.test: no executable hook at $HOOK"; exit 1 }

payload() { jq -cn --arg c "$1" '{tool_name:"Bash",tool_input:{command:$c}}' }

# Every row runs under the PATH python3 and under macOS's /usr/bin/python3
# (3.9). Claude Code treats a hook's exit 1 as non-blocking, so a SyntaxError
# under 3.9 would let every destructive command through; the other hooks load
# this file's lexer, so this is the one suite that keeps the floor.
typeset -aU PYS=(${commands[python3]} /usr/bin/python3(N))

# t <want-exit> <command>
t() {
  local want="$1" cmd="$2" rc err py json
  json=$(payload "$cmd")
  for py in $PYS; do
    err=$(print -r -- "$json" | "$py" "$HOOK" 2>&1 >/dev/null); rc=$?
    if (( rc == want )); then
      (( PASS++ )) || true; print -r -- "PASS ($rc) ${cmd//$'\n'/⏎}"
    else
      (( FAIL++ )) || true; print -r -- "FAIL want=$want got=$rc [$py]  ${cmd//$'\n'/⏎}"
      print -r -- "$err" | sed 's/^/    /'
    fi
  done
}

# --- unconditional overwrites: refused in any argument order ------------------
t 2 "git push --force"
t 2 "git push -f origin feat"
t 2 "git push origin main --force"                       # trailing flag
t 2 "git push -fu origin feat"                           # short-flag cluster
t 2 "git push origin +main"                              # +refspec
t 2 "git push --mirror origin"
t 2 "git push --force-with-lease --force origin feat"    # a lease does not excuse --force
t 2 "git -C /tmp/p push --force"                         # global option before the subcommand
t 2 "GIT_SSH_COMMAND='ssh -v' /usr/bin/git push origin feat -f"   # assignment prefix, absolute path
t 2 "cd /tmp/p; git push --force"                        # after a separator

# --- lease-guarded force and remote deletes: allowed --------------------------
t 0 "git push --force-with-lease origin feat"
t 0 "git push -q --force-with-lease=feat:abc123 origin feat"
t 0 "git push --force-with-lease --force-if-includes origin feat"
t 0 "git push --delete origin feat"

# --- work-destroying commands: never allowed ----------------------------------
t 2 "git reset --hard"
t 2 "git fetch && git reset --hard origin/main"
t 2 "git clean -fd"
t 2 "git clean -xdf"
t 2 "git checkout ."
t 2 "git checkout -- ."
t 2 "git checkout HEAD -- ."
t 2 "git restore ."
t 2 "git restore --staged --worktree ."                  # the unstage-only exemption must not swallow --worktree
t 2 $'cat <<< hi\ngit reset --hard'                      # a here-string is not a heredoc
t 0 "git checkout .claude/settings.json"                 # a dotted path is not `.`
t 0 "git checkout -- src/x"
t 0 "git restore --staged ."
t 0 "git reset --soft HEAD~1"

# --- whole-tree discards: forced checkouts and root pathspecs -----------------
t 2 "git checkout --force"
t 2 "git checkout -f main"
t 2 "git switch --discard-changes main"
t 2 "git switch -f main"
t 2 "git restore :/"
t 0 "git checkout main"
t 0 "git checkout -b feat"
t 0 "git switch -c feat"

# --- force branch delete: gated, with a per-command bypass --------------------
t 2 "git branch -D feat"
t 0 "CLAUDE_ALLOW_BRANCH_DELETE=1 git branch -D feat"
t 2 "CLAUDE_ALLOW_BRANCH_DELETE=1 git branch -D a && git branch -D b"   # the bypass covers only its own command
t 0 "git branch -d feat"

# --- ordinary pushes go through, trunk included -------------------------------
t 0 "git push -u origin feat"
t 0 "git push origin main"

# --- executable git wherever the shell runs it --------------------------------
t 2 'echo "$(git push origin main --force)"'             # double-quoted substitution
t 2 'x=$(git reset --hard)'                              # plain substitution
t 2 $'cat <<EOF; echo done\nkeep\nEOF\ngit reset --hard' # a command after a heredoc body
t 2 "env -u GIT_DIR git reset --hard"                    # wrapper option with a value
t 2 "timeout 5 git push --force"                         # wrapper operand
t 2 "if true; then git reset --hard; fi"                 # shell keyword

# --- inert text: a dangerous phrase that is not executed ----------------------
t 0 "git commit -m 'never git push --force here'"
t 0 "git commit -m \"undo with git reset --hard\""
t 0 $'git commit -m "line one\nmention git reset --hard in the body"'
t 0 "git status  # then git push --force"
t 0 $'git commit -F - <<\'EOF\'\nwhy git clean -fd is blocked\nEOF'
t 0 $'git commit -m "$(cat <<\'EOF\'\nSay "hi"; git reset --hard, not $(git clean -fd)\nEOF\n)"'   # Claude Code's commit form: a quoted body never runs

# --- a new branch's worktree goes through gwt; throwaway checkouts pass ---------
t 2 "git worktree add -b feat ~/dev/.worktrees/feat"
t 0 "git worktree add --detach ~/dev/.worktrees/base HEAD"
t 0 "git worktree add -b spike /tmp/spike"
t 0 "git worktree add -q -b base /private/tmp/claude-501/x/scratchpad/wt main"

# --- pkill options after the pattern, which macOS reads as patterns -------------
# Where pkill takes them in any order (Linux), nothing is refused.
pk() { [[ $OSTYPE == darwin* ]] && t "$@" || t 0 "$2" }
pk 2 "pkill node -f vite"
pk 2 "pkill -f 'vite --port 3000' -9"
t 0 "pkill -f vite"
t 0 "pkill -9 -f 'vite --port 3000'"
t 0 "pkill -f vite 2>/dev/null; ls -f"

# --- the messages carry the tokens the model acts on ----------------------------
msg=$(payload "git push origin main --force" | "$HOOK" 2>&1 >/dev/null) || true
if [[ "$msg" == *"--force-with-lease"* ]]; then
  (( PASS++ )) || true; print -r -- "PASS force-push message offers the lease"
else
  (( FAIL++ )) || true; print -r -- "FAIL force-push message"; print -r -- "$msg" | sed 's/^/    /'
fi
msg=$(payload "git branch -D feat" | "$HOOK" 2>&1 >/dev/null) || true
if [[ "$msg" == *"CLAUDE_ALLOW_BRANCH_DELETE=1 git branch -D"* && "$msg" == *"git branch -d"* ]]; then
  (( PASS++ )) || true; print -r -- "PASS branch-delete message gives the bypass and the -d alternative"
else
  (( FAIL++ )) || true; print -r -- "FAIL branch-delete message"; print -r -- "$msg" | sed 's/^/    /'
fi

if [[ $OSTYPE == darwin* ]]; then
  msg=$(payload "pkill node -f vite" | "$HOOK" 2>&1 >/dev/null) || true
  if [[ "$msg" == *"pkill -f <one pattern>"* && "$msg" != *"pkill -f node"* ]]; then
    (( PASS++ )) || true; print -r -- "PASS pkill message never offers two patterns"
  else
    (( FAIL++ )) || true; print -r -- "FAIL pkill message with two patterns"; print -r -- "$msg" | sed 's/^/    /'
  fi
  msg=$(payload "pkill -f 'vite --port 3000' -9" | "$HOOK" 2>&1 >/dev/null) || true
  if [[ "$msg" == *"pkill -9 -f 'vite --port 3000'"* ]]; then
    (( PASS++ )) || true; print -r -- "PASS pkill message gives the command with its options first"
  else
    (( FAIL++ )) || true; print -r -- "FAIL pkill message"; print -r -- "$msg" | sed 's/^/    /'
  fi
fi

# --- settings wire each Claude hook to its event and matcher ------------------
# A dropped registration silently turns a hook off; nothing else would notice.
if python3 - "$DOT/claude/.claude/settings.json" <<'PY'
import json, sys
hooks = json.load(open(sys.argv[1]))["hooks"]
def wired(event, matcher, name):
    return any(h.get("command", "").endswith("/" + name)
               for e in hooks.get(event, []) if e.get("matcher") == matcher
               for h in e.get("hooks", []))
want = [("PreToolUse", "Bash", "block-dangerous-git.py"),
        ("PreToolUse", "Bash", "pr-stage-check.py"),
        ("PermissionRequest", "Bash", "answer-rm-prompts.py"),
        ("UserPromptSubmit", None, "pasted-command-check.py"),
        ("PostToolUse", "Bash", "closeout-owed.py"),
        ("Stop", None, "closeout-owed.py")]
missing = [w for w in want if not wired(*w)]
if missing:
    print("    unwired:", missing); sys.exit(1)
PY
then
  (( PASS++ )) || true; print -r -- "PASS settings.json wires all five hooks"
else
  (( FAIL++ )) || true; print -r -- "FAIL settings.json hook wiring"
fi

print -- "----"
print -- "$PASS passed, $FAIL failed"
(( FAIL == 0 ))
