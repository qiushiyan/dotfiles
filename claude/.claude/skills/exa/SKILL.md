---
name: exa
description: Web search through Exa. Use when the user says exa.
---

# Search the web with Exa

The user asked for Exa, so answer from it. Done is an answer with links, where
every fact it turns on was checked on the page of whoever owns that fact.

```sh
# one fact: a short written answer
~/.agents/skills/exa/scripts/exa answer 'How long is a token from claude setup-token valid?'
# the same question about several things: one call, first column is the name
~/.agents/skills/exa/scripts/exa table 'Which of these let a user branch a conversation: ChatGPT, Cursor, Windsurf' product 'can branch (yes/partly/no)' 'feature name'
# anything else: describe the page you want in a sentence, then read the best one
~/.agents/skills/exa/scripts/exa search 'Cloudflare blog post announcing the cf CLI' --domain cloudflare.com --since 2026-09-01
~/.agents/skills/exa/scripts/exa read https://blog.cloudflare.com/cloudflare-cf-cli-launch/
```

- **`answer` and `table` are written by a model** and can state an outdated
  value with confidence, or rest on third-party blogs. Check with `read` on
  the owner's docs, changelog or announcement.
- **Reddit is closed to Exa**, and to WebSearch. Say so when the user wants
  threads from there.
- **Queries go to an outside company.** Leave out the user's personal details
  and anything internal to their employer.
