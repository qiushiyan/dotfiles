#!/usr/bin/env bash
# obq asks every manifest machine and returns one object; unreachable or silent machines warn with exit 0, engine failures exit 1.
# covers: claude/.claude/skills/obelisk/scripts/obq claude/.claude/skills/obelisk/scripts/obq-sql.mjs
#
# Usage: bash test-obq.sh [O1 O3 ...]     (run it from a scratch directory)
#
# ISOLATION. `obelisk` and `ssh` are stubs on a PATH that leaves out every
# directory holding the real engine, and HOME is a temporary directory holding
# the machine marker and a fixture twin manifest. The ssh stub runs
# the remote command under zsh, the login shell of both machines, with its own
# HOME, TMPDIR and engine stub, so "the other machine" is a sandbox directory.

set -uo pipefail

HERE=$(cd "$(dirname "$0")" && pwd -P)
OBQ=$HERE/../scripts/obq
PASS=0; FAIL=0; FAILED=""

SANDBOX=$(mktemp -d "${TMPDIR:-/tmp}/obq-test.XXXXXX")
SANDBOX=$(cd "$SANDBOX" && pwd -P)   # one spelling, so paths the stubs print compare equal
cleanup() {
    [ -n "${KEEP:-}" ] && { echo "kept $SANDBOX"; return; }
    case "$SANDBOX" in */obq-test.*) rm -rf "$SANDBOX" ;; esac
}
trap cleanup EXIT

ok() {  # ok <name> <expected> <actual>
    if [ "$2" = "$3" ]; then PASS=$((PASS+1))
    else FAIL=$((FAIL+1)); FAILED="$FAILED $1"; printf '  FAIL %s\n    expected: %s\n    actual:   %s\n' "$1" "$2" "$3"; fi
}
want() { [ ${#ONLY[@]} -eq 0 ] && return 0; case " ${ONLY[*]} " in *" $CASE "*) return 0;; esac; return 1; }
ONLY=("$@")

JQ_DIR=$(dirname "$(command -v jq)")
mkdir -p "$SANDBOX/bin" "$SANDBOX/peerbin" "$SANDBOX/q"
NODE=$(command -v node); export NODE

# STUB_HERE=db and STUB_THERE=db run the script for real, over a small index.
cat > "$SANDBOX/engine.mjs" <<'EOF'
import { readFileSync } from 'node:fs'; import { DatabaseSync } from 'node:sqlite'; import vm from 'node:vm';
const db = new DatabaseSync(':memory:');
db.exec(`CREATE TABLE sessions(id TEXT, title TEXT, project TEXT, source TEXT);
CREATE TABLE messages(uuid TEXT, session_id TEXT, timestamp TEXT, role TEXT, text TEXT, content_type TEXT, is_meta INT, is_sidechain INT, visibility TEXT, source TEXT);
CREATE TABLE tool_calls(id TEXT, message_uuid TEXT, session_id TEXT, name TEXT, input_json TEXT, file_path TEXT);
CREATE TABLE tool_results(tool_use_id TEXT, content TEXT, is_error INT);
INSERT INTO sessions VALUES ('past0000-1','Past','p','claude'),('claude-ab:self0000-1','Now','p','claude'),('codex:1','C','p','codex');
INSERT INTO messages VALUES ('u1','past0000-1','1','user','fix; it','text',0,0,'visible',NULL),
 ('m1','past0000-1','2','user','a notice','text',1,0,'visible',NULL), ('b1','past0000-1','3','user','a subagent brief','text',0,1,'visible',NULL),
 ('c1','past0000-1','4','user','This session is being continued from','text',NULL,NULL,NULL,NULL), ('r1','past0000-1','5','user','tool output','tool_result',0,0,'visible',NULL),
 ('a1','past0000-1','6','assistant','done','text',0,0,'visible',NULL), ('s1','claude-ab:self0000-1','7','user','the asking session','text',0,0,'visible',NULL),
 ('x1','codex:1','8','user','# AGENTS.md instructions for /x','text',0,0,'visible',NULL), ('x2','codex:1','9','user','\$rex open a tab','text',0,0,'visible',NULL);
INSERT INTO tool_calls VALUES ('t1','a1','past0000-1','Bash','{"command":"gwt list"}',NULL),('t2','a1','past0000-1','exec_command','{"cmd":"gwt list"}',NULL),
 ('t3','a1','past0000-1','run_command','{"CommandLine":"gwt list"}',NULL),('t4','a1','past0000-1','exec','"gwt list"',NULL),('t5','a1','past0000-1','Read','{"file_path":"gwt list"}','x'),
 ('t6','s1','claude-ab:self0000-1','Bash','{"command":"gwt list"}',NULL);
INSERT INTO tool_results VALUES ('t2','boom',1);`);
const context = vm.createContext({ sql: (q, ...p) => db.prepare(q).all(...p), JSON, String });
try { console.log(JSON.stringify(await vm.runInContext(`(async()=>{${readFileSync(process.argv[2], 'utf8')}})()`, context))); }
catch (e) { console.log(JSON.stringify({ error: e.message })); process.exitCode = 1; }
EOF

# Engine stub for this machine: log the call, echo back what it was given.
cat > "$SANDBOX/bin/obelisk" <<'EOF'
#!/bin/sh
printf '%s\n' "$*" >> "$HERE_LOG"
case "${STUB_HERE:-ok}" in
  split)
    for f in a b a b; do echo "Warning: skipped claude artifact $f: Prior Claude root identity cannot be verified" >&2; done
    echo '[[{"n":1}]]'; exit ;;
  db) exec "$NODE" --disable-warning=ExperimentalWarning "$ENGINE" "$2" ;;
  error) printf '{"error":"here boom","stack":"Error: here boom\\n    at x"}\n'; exit 1 ;;
  warnings)
    echo 'Warning: skipped claude artifact a: Prior Claude root identity cannot be verified' >&2
    echo 'Warning: incomplete codex source inventory' >&2
    echo 'Warning: skipped claude artifact b: Prior Claude root identity cannot be verified' >&2 ;;
esac
if [ "$1" = --query ]; then printf '{"where":"here","script":%s}\n' "$(jq -Rs . < "$2")"
else printf '{"where":"here","argv":%s}\n' "$(printf '%s\n' "$@" | jq -R . | jq -cs .)"; fi
EOF

# Engine stub for the other machine: also records where it ran and from which
# file, so a case can check the script arrived whole and the file is gone.
cat > "$SANDBOX/peerbin/obelisk" <<'EOF'
#!/bin/sh
printf '%s\tcwd=%s\n' "$*" "$PWD" >> "$THERE_LOG"
case "${STUB_THERE:-ok}" in
  db) exec "$NODE" --disable-warning=ExperimentalWarning "$ENGINE" "$2" ;;
  error) printf '{"error":"there boom","stack":"Error: there boom\\n    at x"}\n'; exit 1 ;;
  empty) exit 0 ;;
esac
if [ "$1" = --query ]; then printf '{"where":"there","script":%s}\n' "$(jq -Rs . < "$2")"
else printf '{"where":"there","argv":%s}\n' "$(printf '%s\n' "$@" | jq -R . | jq -cs .)"; fi
EOF

# ssh stub: record the options and the alias, then be the other machine.
cat > "$SANDBOX/bin/ssh" <<'EOF'
#!/bin/sh
printf '%s\n' "$*" >> "$SSH_LOG"
alias=""
while [ $# -gt 0 ]; do
  case "$1" in -o) shift 2 ;; --) shift; break ;; *) alias=$1; shift ;; esac
done
printf '%s\n' "$alias" >> "$SSH_ALIAS_LOG"
case "${STUB_SSH:-ok}" in
  unreachable) printf 'ssh: connect to host %s port 22: Operation timed out\r\n' "$alias" >&2; exit 255 ;;
  hang) echo $$ > "$SSH_PID"; exec sleep 30 ;;
esac
unset ZDOTDIR
cd "$PEER_HOME" && HOME="$PEER_HOME" TMPDIR="$PEER_TMP" PATH="$PEER_BIN:$PATH" exec /bin/zsh -f -c "$1"
EOF
chmod +x "$SANDBOX/bin/obelisk" "$SANDBOX/peerbin/obelisk" "$SANDBOX/bin/ssh"

ln -s "$NODE" "$SANDBOX/bin/node"
export PATH="$SANDBOX/bin:$JQ_DIR:/usr/bin:/bin" ENGINE="$SANDBOX/engine.mjs"
unset CLAUDE_CODE_SESSION_ID CODEX_THREAD_ID ANTIGRAVITY_CONVERSATION_ID
export HERE_LOG="$SANDBOX/here.log" THERE_LOG="$SANDBOX/there.log"
export SSH_LOG="$SANDBOX/ssh.log" SSH_ALIAS_LOG="$SANDBOX/ssh-alias.log" SSH_PID="$SANDBOX/ssh.pid"
export PEER_HOME="$SANDBOX/peerhome" PEER_TMP="$SANDBOX/peertmp" PEER_BIN="$SANDBOX/peerbin"

# fresh [machine [extra-machine]]: a new HOME naming this machine (none when
# omitted) with a manifest of mac and mini, in twin's shape, plus the extra
# machine when given; empty logs, an empty other machine, default stub
# behaviour. Every other machine is the one sandbox the ssh stub enters.
fresh() {
    rm -rf "$SANDBOX/home" "$PEER_HOME" "$PEER_TMP" "$SANDBOX/tmp"
    mkdir -p "$SANDBOX/home/.config/twin" "$PEER_HOME" "$PEER_TMP" "$SANDBOX/tmp"
    export HOME="$SANDBOX/home" TMPDIR="$SANDBOX/tmp"
    {
        printf 'reconciles = "mac"\n\n[machines.mac]\nssh = "mac"\n\n'
        printf '[machines.mini]\nssh = "mini"\npackages = [\n  "claude", "zsh",\n]\n\n'
        [ -n "${2:-}" ] && printf '[machines.%s]\nssh = "%s"\n\n' "$2" "$2"
        printf '[dotfiles]\nrepo = "dotfiles"\n\n[repos.dotfiles]\npath = "~/dotfiles"\n'
    } > "$HOME/.config/twin/twin.toml"
    [ -n "${1:-}" ] && echo "$1" > "$HOME/.config/machine"
    : > "$HERE_LOG"; : > "$THERE_LOG"; : > "$SSH_LOG"; : > "$SSH_ALIAS_LOG"; rm -f "$SSH_PID"
    unset STUB_HERE STUB_THERE STUB_SSH OBQ_TIMEOUT OBQ_CONNECT_TIMEOUT
}
# run <args…>: call the wrapper from the query directory; sets out, err, rc.
run() { out=$(cd "$SANDBOX/q" && "$OBQ" "$@" 2>"$SANDBOX/err"); rc=$?; err=$(cat "$SANDBOX/err"); }
j() { printf '%s' "$out" | jq -r "$1" 2>&1; }

SCRIPT_TEXT='return sql(`SELECT 1`); // it'\''s "quoted" $HOME `x` \n'
printf '%s\n' "$SCRIPT_TEXT" > "$SANDBOX/q/obq-test.mjs"
SCRIPT_BYTES=$(cat "$SANDBOX/q/obq-test.mjs")

CASE=O1; if want; then
    fresh mac
    run ./obq-test.mjs
    ok "O1 exit 0" 0 "$rc"
    ok "O1 one object, this machine first" "mac,mini" "$(j 'keys_unsorted | join(",")')"
    ok "O1 the engine here gets the path as typed" "--query ./obq-test.mjs" "$(cat "$HERE_LOG")"
    ok "O1 the script reaches the other machine whole" "$SCRIPT_BYTES" "$(j '.mini.script' | sed '$d')"
    ok "O1 it runs there from a file under that machine's temp dir, in its home" 1 \
       "$(grep -c "^--query $PEER_TMP/obq\.[A-Za-z0-9]*	cwd=$PEER_HOME\$" "$THERE_LOG")"
    ok "O1 the file there is removed" "" "$(ls -A "$PEER_TMP")"
    ok "O1 ssh is non-interactive, bounded, and reaches the manifest's alias" "1 mini" \
       "$(grep -c -- '-o BatchMode=yes -o ConnectTimeout=4 ' "$SSH_LOG") $(cat "$SSH_ALIAS_LOG")"
fi

CASE=O2; if want; then
    fresh mac; export STUB_SSH=unreachable
    run ./obq-test.mjs
    ok "O2 an unreachable machine still exits 0" 0 "$rc"
    ok "O2 this machine's answer is intact" "here" "$(j '.mac.where')"
    ok "O2 the other is marked with ssh's reason" "ssh: connect to host mini port 22: Operation timed out" "$(j '.mini.not_reached')"
    ok "O2 the warning names the machine" 1 "$(printf '%s' "$err" | grep -c 'mini not reached')"
    run --on mini ./obq-test.mjs
    ok "O2 nobody answered: exit 1" 1 "$rc"
fi

CASE=O3; if want; then
    # row: what fails | stub | failing machine | its error | the other machine | its answer
    while IFS='|' read -r what stub failing error other answer; do
        fresh mac; export "$stub"
        run ./obq-test.mjs
        ok "O3 $what: exit 1" 1 "$rc"
        ok "O3 $what: the error, without the stack" "{\"error\":\"$error\"}" "$(j ".$failing | tojson")"
        ok "O3 $what: the other answer is intact" "$answer" "$(j ".$other.where")"
    done <<'ROWS'
the engine on the other machine|STUB_THERE=error|mini|there boom|mac|here
the engine here|STUB_HERE=error|mac|here boom|mini|there
an empty answer there|STUB_THERE=empty|mini|exit 0 with no JSON on stdout|mac|here
ROWS
fi

CASE=O4; if want; then
    fresh mac; export STUB_HERE=warnings
    run --on mac ./obq-test.mjs
    ok "O4 the query still answers" "0 here" "$rc $(j '.mac.where')"
    ok "O4 a split index is said once, with its count, beside other warnings" "2 1 1" \
       "$(printf '%s\n' "$err" | grep -c .) $(printf '%s' "$err" | grep -c 'mac: 2 Claude sessions are frozen') $(printf '%s' "$err" | grep -c 'incomplete codex source inventory')"
    export STUB_HERE=split; run --on mac sql "SELECT 1 n"
    ok "O4 sql prints it with the rows, counting each session once" "0 1" \
       "$rc $(printf '%s' "$out" | grep -c '^!! mac: 2 Claude sessions are frozen')"
    run --on mac --json sql "SELECT 1 n"
    ok "O4 JSON output stays JSON" "1 1" "$(j '.mac[0].n') $(printf '%s' "$err" | grep -c 'frozen')"
fi

CASE=O6; if want; then
    fresh mac; export STUB_SSH=hang OBQ_TIMEOUT=1
    start=$(date +%s); run ./obq-test.mjs; took=$(( $(date +%s) - start ))
    ok "O6 a machine that never answers is cut off with exit 0" 0 "$rc"
    ok "O6 it is marked not reached" 1 "$(j '.mini.not_reached' | grep -c 'within 1s')"
    ok "O6 within the cap, not the 30 s it would have taken" 1 "$( [ "$took" -lt 10 ] && echo 1 || echo 0 )"
    ok "O6 this machine's answer is intact" "here" "$(j '.mac.where')"
    ok "O6 the warning names the machine" 1 "$(printf '%s' "$err" | grep -c 'mini not reached')"
    ok "O6 the ssh process is gone" 1 "$( kill -0 "$(cat "$SSH_PID")" 2>/dev/null && echo 0 || echo 1 )"
fi

CASE=O9; if want; then
    fresh mac
    run --search "it's two words" plain
    ok "O9 search: exit 0, both machines" "0 mac,mini" "$rc $(j 'keys_unsorted | join(",")')"
    ok "O9 the other machine gets the text, quoting intact" '["--search","it'\''s two words","plain"]' "$(j '.mini.argv | tojson')"
fi

CASE=O14; if want; then
    fresh mac mini2
    run ./obq-test.mjs
    ok "O14 three machines: one object, this machine first, the others in manifest order" "0 mac,mini,mini2" \
       "$rc $(j 'keys_unsorted | join(",")')"
    ok "O14 each other machine is reached by its own alias" "mini mini2" "$(sort "$SSH_ALIAS_LOG" | tr '\n' ' ' | sed 's/ $//')"
    fresh mini
    run ./obq-test.mjs
    ok "O14 on the mini the other machine is the mac, by the manifest's alias" "0 mini,mac mac" \
       "$rc $(j 'keys_unsorted | join(",")') $(cat "$SSH_ALIAS_LOG")"
    fresh mini2 mini2
    STUB_SSH=unreachable run ./obq-test.mjs
    ok "O14 from mini2, both others unreachable: exit 0 on its own answer" "0 here" "$rc $(j '.mini2.where')"
    ok "O14 one warning for each, naming it" "2 1 1" \
       "$(printf '%s\n' "$err" | grep -c 'not reached') $(printf '%s\n' "$err" | grep -c 'mac not reached') $(printf '%s\n' "$err" | grep -c 'mini not reached')"
fi

CASE=O20; if want; then
    fresh mac
    export STUB_HERE=db STUB_THERE=db
    run sql --json "SELECT uuid FROM turns ORDER BY timestamp"
    ok "O20 turns holds only what the user typed and the agent said, on both machines" \
       '0 {"mac":["u1","a1","s1","x2"],"mini":["u1","a1","s1","x2"]}' "$rc $(j 'map_values(map(.uuid)) | tojson')"
    run --json sql --on mac "SELECT id, is_error FROM calls WHERE command = 'gwt list' ORDER BY id"
    ok "O20 calls reads the command in every agent's shape" "t1 t2 t3 t4 t6 / t2" \
       "$(j '.mac | "\(map(.id) | join(" ")) / \(map(select(.is_error == 1).id) | join(" "))"')"
    export CLAUDE_CODE_SESSION_ID=self0000-1
    run --on mac sql --json "SELECT (SELECT COUNT(*) FROM turns) t, (SELECT COUNT(*) FROM calls) c"
    ok "O20 the session asking is left out of both" "3 5" "$(j '.mac[0] | "\(.t) \(.c)"')"
    run --on mac sql --json "-- a comment first
SELECT uuid FROM turns WHERE session_id LIKE '%self0000%'"
    ok "O20 naming it brings it back" "s1" "$(j '.mac[0].uuid')"
    printf 'const id = "past0000-1";\nreturn sql(`WITH x AS (SELECT t.* FROM sessions s,\n turns t WHERE s.id = t.session_id AND t.session_id = :id) SELECT COUNT(*) n FROM x`, { id })[0].n;\n' > "$SANDBOX/q/uses.mjs"
    run --on mac uses.mjs
    ok "O20 a script gets the tables, beside its own WITH and parameters" "0 2" "$rc $(j .mac)"
    unset CLAUDE_CODE_SESSION_ID
fi

CASE=O21; if want; then
    fresh mac
    export STUB_HERE=db
    out=$(printf "SELECT 'a;b' x; -- note; here\nSELECT nope FROM turns;\nSELECT 2 y" | "$OBQ" --on mac sql 2>&1); rc=$?
    ok "O21 a failed statement exits 1 and leaves the others' rows" "1 a;b 2 1" \
       "$rc $(printf '%s\n' "$out" | sed -n '3p;$p' | tr '\n' ' ')$(printf '%s' "$out" | grep -c 'mac #2: error: no such column: nope')"
    run --on mac sql "WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i+1 FROM n WHERE i<3000) SELECT i, printf('%0400d', i) t FROM n"
    ok "O21 output stops at its limit and says how much is missing" "1 1" \
       "$( [ "${#out}" -lt 30000 ] && echo 1) $(printf '%s' "$out" | grep -cE '^… [0-9]+ of 3000 rows not printed')"
    export STUB_SSH=unreachable; run sql "SELECT 1 one"
    ok "O21 an unreachable machine is named in the text, exit 0" "0 1" "$rc $(printf '%s' "$out" | grep -c '^== mini: not reached')"
    out=$(sleep 12 | { began=$SECONDS; "$OBQ" sql 2>&1; echo "took $((SECONDS - began))"; })
    ok "O21 no statement on an open stdin gives up instead of waiting" "1 1" \
       "$(printf '%s' "$out" | grep -c 'sql needs a statement') $( [ "${out##*took }" -lt 9 ] && echo 1)"
fi

CASE=O22; if want; then
    # The index holds the start of each text, so a search inside one can miss.
    fresh mac
    export STUB_HERE=db
    notice='first 10,000 characters'
    said() { run --on mac sql "$1"; printf '%s' "$out" | grep -c "$notice"; }
    for q in "SELECT uuid FROM turns WHERE text LIKE '%fix%'" "SELECT uuid FROM turns WHERE t.text NOT LIKE '%' || 'x'" \
        "SELECT id FROM calls WHERE instr(command, 'gwt') > 0" "SELECT id FROM calls c WHERE c.result GLOB '*boom*'" \
        "SELECT t.uuid FROM messages_fts f JOIN turns t ON t.uuid = f.uuid WHERE messages_fts MATCH 'fix'"; do
        ok "O22 a text search says what it covered: $q" 1 "$(said "$q")"
    done
    for q in "SELECT uuid FROM turns WHERE title LIKE '%Past%'" "SELECT id FROM calls WHERE command LIKE 'gwt %'" "SELECT substr(text, 1, 5) FROM turns"; do
        ok "O22 a query that reads no text's inside does not: $q" 0 "$(said "$q")"
    done
    run --on mac --json sql "SELECT uuid FROM turns WHERE text LIKE '%fix%'"
    ok "O22 JSON output stays JSON, the notice beside it" "u1 1" "$(j '.mac[0].uuid') $(printf '%s' "$err" | grep -c "$notice")"
    printf 'return sql(`SELECT uuid FROM turns WHERE text LIKE :p`, { p: "%%fix%%" });\n' > "$SANDBOX/q/finds.mjs"
    run --on mac finds.mjs
    ok "O22 a script that searches is told too" "u1 1" "$(j '.mac[0].uuid') $(printf '%s' "$err" | grep -c "$notice")"
    run --on mac uses.mjs
    ok "O22 a script that does not is not" 0 "$(printf '%s' "$err" | grep -c "$notice")"
fi

printf '\n%d passed, %d failed%s\n' "$PASS" "$FAIL" "${FAILED:+ ($FAILED )}"
[ "$FAIL" -eq 0 ]
