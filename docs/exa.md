# Exa web search

An experiment beside Claude's built-in WebSearch, which stays the default. Say
"exa" in a request and the `exa` skill (`claude/.claude/skills/exa/`) loads;
its script's `--help` lists what it can do. It spends the Exa account's credit
through `EXA_API_KEY` in `~/.secrets.shared`, the key Pi uses too
(`docs/pi.md`).

## What the trial showed

On 2026-12-04, 16 questions from past sessions went to both tools, one search
each. Exa found 15 answers and WebSearch 12. The gap is smaller in a whole
session, where Claude goes on to open pages. Neither tool reaches Reddit.

## Why our own script

Exa's short answers and its researched comparison tables tested best, and its
MCP server offers neither. Its Claude Code plugin also ignores the API key,
installs once per account, and steers almost every search to Exa. If the MCP
server gains both, it replaces the script.

## Dropping it

Delete `claude/.claude/skills/exa/`, its line in `docs/testing.md` and this
file, then run `skill-sync`. Keep the key while Pi searches with Exa.
