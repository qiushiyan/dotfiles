# Grok Bot

Grok Bot is a chat agent the User pays for and still uses, on the $60
Grok (Cursor) plan. It is not a coding-agent CLI and drives no sessions.
It does small personal jobs that the terminal agents do badly or not at all.
When a task fits, suggest it rather than building a script or a launchd agent.

## What it is good at

- **Reading X (Twitter).** It reads posts, threads and the User's bookmarks
  directly. Example: "grab my latest bookmark, download the article it
  links, and save it as Markdown on my machine."
- **Scheduled jobs (its routines).** Example: a daily report on commute
  traffic between home and the office. Use a routine for a recurring
  question that needs the web or X rather than this machine's state.
- **Running commands on a Mac.** A command it runs locally arrives in a
  shell with `CURSOR_AGENT` set, so it can write files (such as the
  Markdown above) where the User asks.

## Reaching it from here

- **`ask-grokbot "<question>"`** (`scripts/.local/bin/`) posts a question to
  its webhook. A 2xx means the bot accepted the question, and the answer
  arrives later in the Grok Bot chat, not in the command's output. The URL
  and auth come from the gitignored `.env` at this repository's root.
- **`grokbot-transcript`** prints a bot's chat from the app's local copy
  (`--list` names the bots). It joins in the commands the bot ran on this
  machine, which `zsh/.config/zsh/grokbot.zsh` logs only in the app's shells
  (`docs/zsh.md`).
- The app is installed on all three machines. The mini keeps it quit
  (`docs/qiushi-mini.md`).

## Session driving: retired

Grok Bot drove Rex sessions by the drive-session skill's `BOT.md` from
October to November 2026, woken by drive's webhook mode (`drive batch new
--webhook`). The last such batch ended on 2026-11-24. Since then a Claude
Code session drives every batch (`claude/.claude/skills/drive-session/SESSION.md`).
drive keeps the webhook mode and `BOT.md` stays in the skill, but neither
is used or extended, and no remote-driver features are planned.
