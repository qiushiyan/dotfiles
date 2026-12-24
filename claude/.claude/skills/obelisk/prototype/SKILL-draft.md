# Search past agent sessions

`oq` answers from the session index of every machine (`mac`, `mini`, `mini2`)
at once: Claude Code, Codex and Antigravity (`agy`).
It is the `oq` file beside this one.

```bash
oq sql "SELECT timestamp, session_id, title, text FROM turns
        WHERE role='user' AND text LIKE '%rate limit%' AND timestamp > '2026-12-01'
        ORDER BY timestamp DESC LIMIT 10"
```

It prints one line per row, long cells clipped with `…(+N)`. `--full` prints
whole text, `--json` prints JSON keyed by machine, `--on mini2` asks one
machine. Pass several statements separated by `;`, or a heredoc
(`oq sql <<'EOF'`) when the quoting gets awkward. SQLite dialect, times in UTC.

## Two tables answer most questions

- **`turns`**`(session_id, uuid, timestamp, role, text, title, project, source)`: what
  the user typed and what the agent told them. Tool traffic, thinking, subagent
  briefs and harness notices are already out. A consultant session started by
  another agent also has a `user` turn, its brief: those projects look like
  `%-state-envoy-%`.
- **`calls`**`(session_id, id, message_uuid, timestamp, name, command, file_path, input_json,
  result, is_error, sidechain, title, project, source)`: one row per tool call
  with its result, subagents' included. `command` is the shell command whatever
  the harness calls its tool, so filter on `command`, not `name='Bash'`.

Your own session is left out of both (`--self` keeps it).

`sessions(id, title, project, started_at, ended_at, git_branch, message_count,
source)` finds a session. The base tables `messages`, `tool_calls`,
`tool_results` and `memories` are there for anything else.

## Shapes worth copying

```sql
-- one session from a short id: what was asked, decided and reported
SELECT timestamp, role, text FROM turns
WHERE session_id = (SELECT id FROM sessions WHERE id LIKE '%3b49bfe0%') ORDER BY timestamp;

-- by relevance rather than LIKE (words are ANDed; write OR to widen)
SELECT t.timestamp, t.session_id, t.role, snippet(messages_fts, 2, '', '', '…', 32) hit
FROM messages_fts f JOIN turns t ON t.uuid = f.uuid
WHERE messages_fts MATCH 'worktree cleanup' ORDER BY rank LIMIT 10;

-- each correction beside the report it answers
SELECT u.timestamp, u.text, (SELECT a.text FROM turns a WHERE a.session_id = u.session_id
  AND a.role = 'assistant' AND a.timestamp < u.timestamp ORDER BY a.timestamp DESC LIMIT 1) AS report
FROM turns u WHERE u.role = 'user' AND u.text LIKE '%revert%' AND u.timestamp > '2026-12-01';

-- how a CLI is used, and where it fails
SELECT source, COUNT(*) calls, COUNT(DISTINCT session_id) sessions, SUM(is_error) failed
FROM calls WHERE command LIKE '%gwt list%' GROUP BY source;
```

## Reading what comes back

- `is_error` misses a failure hidden by a pipe (`cmd | tail`). Read `result`.
- Codex's `exec` puts a JavaScript program in `command`, with the shell
  strings inside it.
- A message the user rewound and resent still appears in `turns`. Two user
  turns with one `parent_uuid` in `messages` are the sign, and the later stands.
- A command can merely mention a word (a grep, a heredoc, a commit message).
  Read a sample before you trust a count.
- Bound a scan by `timestamp` or `session_id`. Unbounded `LIKE` over every session
  takes seconds and can hit the 30 s limit.
- Text is cut at 10,000 characters in the index.
- Name a machine that was not reached. Cite `machine:session_id` and the time.
- For logic SQL cannot express, write a script that calls `sql()` and `return`s
  a value, then `oq script.mjs`. Both tables work there too.
