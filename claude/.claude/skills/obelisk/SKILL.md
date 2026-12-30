---
name: obelisk
description: Search past Claude, Codex and agy sessions and save conclusions. Use when the user wants session analysis, search across histories, mentions past work you need more context.
---

# Search past agent sessions

Answer from what past Claude Code, Codex and Antigravity (`agy`) sessions
said and did, and cite the sessions that show it. `scripts/obq` asks the index
on every machine (`mac`, `mini`, `mini2`) at once. To save, change or forget a
memory, read [MEMORY.md](MEMORY.md) first.

```bash
~/.agents/skills/obelisk/scripts/obq sql "
  SELECT timestamp, session_id, title, text FROM turns
  WHERE role = 'user' AND text LIKE '%rate limit%' AND timestamp > '2026-12-01'
  ORDER BY timestamp DESC LIMIT 10"
```

`obq` below is short for that path. It prints one line per row, clips long cells with `…(+N)`, and says when rows
were left out, so read the output whole. `--full` prints whole cells, `--json`
prints JSON for a file or `jq`, and `obq --on mini2 sql …` asks one machine.
Separate several statements with `;`. Use a heredoc (`obq sql <<'EOF'`) once
quoting gets awkward. It is SQLite, read-only.

## Two tables answer most questions

- **`turns`**`(session_id, uuid, timestamp, role, text, title, project, source)`:
  what the user typed and what the agent told them. Tool traffic, thinking,
  subagent briefs, summaries and injected instructions are already out.
- **`calls`**`(session_id, id, message_uuid, timestamp, name, command, file_path,
  input_json, result, is_error, is_sidechain, title, project, source)`: every
  tool call with its result, subagents' included. `command` is the shell
  command whichever agent ran it, so filter on `command`, not `name = 'Bash'`.

Both leave out your own session unless the statement names its id
(`$CLAUDE_CODE_SESSION_ID`, `$CODEX_THREAD_ID`). The base tables hold the rest:

- `sessions(id, title, project, project_path, started_at, ended_at, git_branch, message_count, source, started_by)`
- `messages(uuid, session_id, parent_uuid, timestamp, role, text, content_type, is_meta, is_sidechain, agent_id, model, skill, cwd, …)`
- `tool_calls`, `tool_results`, `summaries`, `memories`; columns with
  `SELECT name FROM pragma_table_info('memories')`

## Shapes worth copying

```sql
-- one session, from a short or full id; stored ids can carry a prefix, so match with LIKE
SELECT timestamp, role, text FROM turns
WHERE session_id IN (SELECT id FROM sessions WHERE id LIKE '%3b49bfe0%') ORDER BY timestamp;

-- by relevance, with the matched excerpt
SELECT t.timestamp, t.session_id, t.role, snippet(messages_fts, 2, '', '', '…', 32) AS hit
FROM messages_fts f JOIN turns t ON t.uuid = f.uuid
WHERE messages_fts MATCH 'worktree cleanup' ORDER BY rank LIMIT 10;

-- did Y come up while working on X? Find X's sessions, then look for Y inside them
SELECT timestamp, session_id, text FROM turns
WHERE session_id IN (SELECT id FROM sessions WHERE title LIKE '%Rex%' OR git_branch LIKE '%rex%')
  AND text LIKE '%Time Machine%' ORDER BY timestamp LIMIT 20;

-- each correction beside the report it answers; a long user turn is usually a brief
SELECT u.timestamp, u.text, (SELECT a.text FROM turns a WHERE a.session_id = u.session_id
  AND a.role = 'assistant' AND a.timestamp < u.timestamp ORDER BY a.timestamp DESC LIMIT 1) AS report
FROM turns u WHERE u.role = 'user' AND u.text LIKE '%revert%' AND length(u.text) < 1000
  AND u.timestamp > '2026-12-01' LIMIT 10;

-- how a CLI is used
SELECT source, COUNT(*) AS calls, COUNT(DISTINCT session_id) AS sessions
FROM calls WHERE command LIKE '%gwt list%' GROUP BY source;

-- who touched a file, on any machine; edits made in a shell, all of Codex's included, are in command
SELECT timestamp, session_id, name, command FROM calls
WHERE file_path LIKE '%/zsh/.zshrc' OR command LIKE '%zsh/.zshrc%' ORDER BY timestamp DESC LIMIT 20;

-- conclusions saved earlier
SELECT path, summary FROM memories WHERE deleted_at IS NULL AND summary LIKE '%worktree%';
```

For a broad question, or why something was decided, look for saved conclusions
too. Then read the sessions your first hits name.

## Before you trust a result

- **An empty.** `MATCH` needs every word, so a long phrase quietly returns
  nothing. Use two or three telling words and `OR` to widen. Double-quote a
  phrase and any term with punctuation: `MATCH '"claude-code" worktree'`. Once
  the terms are that lean, an empty is an answer.
- **A count.** A command can merely mention the word: in a `grep`, a heredoc or
  a commit message. Read a sample first. Codex's `exec` puts a JavaScript
  program in `command`, with the shell strings inside it.
- **A success.** `is_error` misses a failure hidden by a pipe (`cmd | tail`).
  Read `result`.
- **The user's words.** A brief from another agent is a `user` turn too, often
  opening `# Review`, `# Consult` or `You are`. Read a turn before you quote it.
  Only agy's consult and review voices have their own projects,
  `%-state-envoy-%`. A message the user rewound and resent appears twice: the
  two share a `parent_uuid` in `messages`, and the later one stands.
- **A scope.** `project` is the path with dashes, and homes differ by machine:
  use `'%-dotfiles'`. A repository's worktrees are projects of their own
  (`'%worktrees-<repo>-%'`; planlab's are `'%worktrees-main-%'`).
- **A copy.** One session id on two machines is one session that moved; the
  copy that ends later is the whole of it.
- **Cut text.** The index keeps the first 10,000 characters of a message,
  command or result, and a search misses the rest. Where that matters, list the
  transcripts that hold a phrase, on each machine:
  `rg -lFz --no-ignore --hidden 'phrase' ~/.claude/projects ~/.codex/sessions ~/.gemini/antigravity-cli/brain`
  (they are JSON, so no quotes or line breaks in it). Read past the cut with
  `raw(uuid, { offset, limit })` in a script. For a result, pass
  `tool_results.message_uuid` (its `tool_use_id` is `calls.id`). Codex's `exec`
  results stay cut.

Times are UTC. Bound a scan by `timestamp` or `session_id`: a `LIKE` over
every session can hit the 30-second limit. Name any machine that was not
reached. Cite `machine:session_id` with the time.

A failed call is answered by fixing the call. Reading the SQLite file or the
transcripts instead misses the newest sessions, which `obq` indexes first. A
`readonly` or `EPERM` error on `~/.obelisk` means your shell is sandboxed:
rerun outside it, or report that you cannot.

When the search settled something future sessions will need, such as a design
decision or the cause of a repeated failure, end with a one-paragraph memory
in English for the user to approve.

## When SQL is not enough

Write a script, under a file name no other session would use, and run
`obq script.mjs`. It is the body of an async function:
`sql(statement, { name: value })` binds `:name` and returns rows, both tables
work, and what you `return` prints as JSON keyed by machine. Nothing limits
that output, so use `LIMIT` and `substr()`. `raw()` and the other helpers are
in [api-reference.md](references/api-reference.md); they and the base tables
include your own session.

- **Codex** ids are `codex:<thread id>`. Subagents are in the parent's
  session, by `agent_id`. A session with a second file
  (`rollout-*<thread id>_*.jsonl`) has lost earlier messages: read the files.
- **agy** ids are `antigravity-cli:<conversation id>`. `model` and `skill` are
  empty: the model is in `raw()` text, a skill invocation begins `/<name>`.
- **A voice missing from the index** left its files in
  `~/.local/state/envoy/jobs/<job>/<round>/`.
- **`/obelisk recap …`** follows [recap/overview.md](references/recap/overview.md).

To upgrade Obelisk or change this skill, start from
[PINNED.txt](.upstream/PINNED.txt) and [LESSONS.md](LESSONS.md).
