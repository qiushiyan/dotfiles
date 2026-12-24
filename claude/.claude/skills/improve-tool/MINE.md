# Reading the record

No single record tells the story. Sessions show what was said and tried. What
it led to usually sits somewhere else, and the finding is often in the join.

| To learn | Look in |
|---|---|
| What was asked, run, retried or worked around | [Obelisk](../obelisk/SKILL.md), on every machine |
| What a reader saw at that moment | the file at that revision (`git show <rev>:<path>`), and `raw()` for a clipped result |
| What shipped, broke or waited | `git log`, and `gh` for pull requests, reviews and CI runs with their timestamps |
| Who sent a turn and who decided | `drive batch list`, then `drive log --batch NAME --json`, on the machine that ran the batch (mostly mini2) |
| What a consultant was told and answered | `prompt.md` and `result.md` in `~/.local/state/envoy/jobs/<job>/<round>/`, with a folder per voice when several were asked |
| What the team already decided or is doing | `bench search <words>` |
| What a hook said | attachments in the raw transcript, since the index keeps only shell output |
| What we already learned | the tool's `EVIDENCE.md`, Obelisk memories, saved runs in `~/dev/agent-experiments` |

## From a hunch to a count

Name the decision and what would reverse it. Then define one use: the unit,
the eligible tasks, the dates and what you exclude. Retries, delegated work
and two panes on one question are one use.

Searching finds candidates. Reading decides membership. A skill typed in
Claude carries `<command-name>/NAME</command-name>` or `skill='NAME'`, in
Codex `$NAME`, in agy a leading `/NAME`. Separate direct use from quotes,
borrowed methods and continuations before you count, then follow
each confirmed use through the replies to its end. Where the ending is
missing, say unknown.

When a whole population is cheap to measure, take it. Otherwise sample across
dates, tasks and providers. Stop when more reading would leave the decision
and its limits unchanged. Report the predicate, population, exclusions and
which machines answered.

## Whose words are these?

A driver, a neighbouring agent and a consultant's brief all arrive in the
user role. Start from Obelisk's `turns` table with `role = 'user'`, which has
already dropped harness notices, summaries and subagent briefs. Then read for
authorship:

- **My corrections rarely name the tool.** "Please revert" and "go ahead"
  decide a pass. Take every later turn in the session, each with the report
  it answers.
- **Length and delay are not verdicts.** A short reply can approve, correct
  or restart. A new requirement can look like a repeated complaint.
- **I tag some corrections `friction:`.**
- **Consultants' briefs.** agy's voices sit in projects like
  `%-state-envoy-%`. Claude's and Codex's sit in the repository's own project,
  so tell those by reading.

## Counting traps

- **Every agent's shell.** Count on `command` in Obelisk's `calls` table.
  `name = 'Bash'` misses Codex and agy.
- **Copies.** A session moved between machines keeps its id. Compare paths
  relative to home, and deduplicate sessions and calls.
- **Reads and writes go through the shell too.** Count `cat`, `sed -n`,
  `head` and `tail` beside `Read`, and heredocs, `python3 - <<` and `sed -i`
  beside `Edit` and `Write`. Strip heredoc bodies first, so a write that
  names a path is not counted as a read.
- **A stored result of exactly 10,000 characters** was cut by the index. The
  agent may have seen more.
- **A keyword is a lead.** `falsif%` finds claims that a document was wrong.
  Check each at the revision its writer had and the one its reader had.
- **A fix date splits the window.** Counts that straddle it describe neither
  side.

## When one session writes and another reads

For a handoff, spec or status page, pair the reader with the exact version
its writer left. The reader's window runs from the message carrying the
pointer to my next turn. Compare the two sessions' reads: what the reader
rebuilt, and what it had to recheck, is what the document failed to carry.
Only an error already wrong when written belongs to the writer. If no writer
turns up, look on the other machines.
