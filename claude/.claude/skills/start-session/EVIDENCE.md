## 2026-12-16 — Attended launches on mini2

The live check used Neon (agy 1.5.21), one disposable Rex session, a
clone of Drive and a copy of its wake-claude-steps-summary brief. The
launcher tests cover Claude and Codex through their shell functions with
stand-ins. This run made no live claim for those providers.

- **Literal in a new tab.** The reply preserved a line break, quotes,
  dollar sign and backticks. The screen rendered the backticks as markup.
  `drive read <block> --user` showed the literal text.
- **Splits.** A right split ran `/show-me` and answered with a diagram.
  To distinguish skill loading from a model following the request alone,
  a lower split in a directory with a space loaded a temporary local
  skill. It returned a marker known only to the skill body plus the
  argument from the opening line.
- **Trust.** The first session opened under `/tmp`. Drive showed the
  correct prompt and a permission block. The same prompt under
  `/private/tmp` ran. After aligning the vendor's working directory
  with its trusted path, the lower split under `/tmp` ran directly.
- **Brief.** Saved JSON entered the new linked checkout and delivered
  the pointer through its final gate. Drive omitted the terminal newline.
  The agent read the brief and gate but drift failed because the fixture
  placed under a different home than the one Neon used. With the same
  project mapping, direct pickup resumed the worktree, delivered the same
  prompt as the new placement JSON and ran drift successfully. Both brief
  turns were interrupted there. The check covers startup only.
- **Exit.** Each agent returned to a shell. The test session was closed
  and its processes checked. The user's active sessions stayed open.
