---
name: wiki
description: "The user's personal wiki: facts about their life, work, visa, money, health, preferences. Use when a task needs those facts, or the user asks to record something there (记到 wiki)."
---

# wiki

`~/wiki` is a private git repo of markdown pages about the user. Its `CLAUDE.md` holds all of its rules, and they apply from any working directory.

1. Run `git -C ~/wiki pull --rebase`, then read `~/wiki/CLAUDE.md` and `~/wiki/index.md`.
2. **To answer, or assemble a preamble:** open the pages the index leads to and cite them. Where a page contradicts newer information in this session, say so and offer to update it.
3. **To record:** grep for what the wiki already says about the subject and edit that section as *Writing a page* asks. A dev project, snippet or skill starts from `~/wiki/projects/index.md`. A document to keep is the user's to file with `/add-source` in `~/wiki`. Finish as *Committing* and *Pushing* say.
