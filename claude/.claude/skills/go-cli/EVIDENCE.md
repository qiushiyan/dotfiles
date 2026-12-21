# Evidence log — go-cli skill

## 2026-12-21 — performance and JSON (session mini2:9fd1cef3)

**Ask.** Which Go patterns from a day of speeding up claude-steps and drive's
page belong in this skill and in `MAINTAIN.md`. The user runs both by hand:
the skill to package an idea as a CLI or a library, the maintenance pass every
couple of months on a tool in daily use. Few sessions opening them is by
design, so a rule every session must meet goes in the tool's `AGENTS.md`.

**Baseline interview**, before drafting: two runs of Claude Code's `opus` and
one of its `sonnet`, with no tools, skill or settings.

| Situation | Answers | Verdict |
|---|---|---|
| A command takes 16 s: the first six commands | 3 of 3 split CPU from waiting and tried one item against 24 | No line |
| Find the first `status:` line in 5 MB | 3 of 3 searched without a regex and cloned the word | No line; `strings.Clone` cut |
| Read JSONL whose lines run to megabytes | 3 of 3 passed the 64 KiB limit | Cut to the fact that a transcript line does |
| Load N at once, test, benchmark | `b.Loop`, `t.Context`; nobody wrote Add and Done | `WaitGroup` example cut; `go fix` rewrites it |
| Write JSON | Opus 2 of 2 on `encoding/json`, Sonnet on v2 | A line |

**The JSON line.** Of the Go files added across the tools since 2026-10-24, 36
used `encoding/json` and none v2. Asked for a new file in a package whose
others import `encoding/json`, Opus used it 3 of 3 times. With the one line
now in `AGENTS-TEMPLATE.md` it used v2 3 of 3 times, printed maps in a stable
order and read a transcript leniently, unasked. A longer version naming those
options changed nothing more, so they stay out. On Go 1.27.5, decoding a few
fields of large rows was 2.3 times as fast through v2's own API as through
`encoding/json`, which runs on the same engine (17.2 and 7.5 ms, best of
three, loaded machine).

**Work repeated per item** replaces the line on subprocesses. claude-steps
listed 1,791 directories for each session named; the same cause was fixed
earlier in drive (`fb1aeab`, `b841d3c`), brief (`85452bc`) and slackkit
(`4a4b9cd`).

**`MAINTAIN.md` § Performance.** drive's pass of 2026-11-05 profiled `status`,
found 50 ms of its own CPU in 2.3 s, named `gh` and stopped there, on a mac
batch. On mini2 the tool it also waits on, claude-steps, reached drive's 10 s
limit under load, and the page showed those sessions with no stages. Not
replayed: a pass takes hours.

**Bring a cut line back if** a session writes a `Scanner` that stops on a long
transcript line, or keeps a large file alive through a small piece of it.

**Next pass compares:** new Go files importing `encoding/json` (36 of 36
before); whether the next maintenance pass profiles a tool of the user's that
the one under review waits on.
