## 2026-12-23 — The description follows how the skill is used

Obelisk on all three machines since 10 December (session `mac:8a5c35c0`;
mini had none). 35 sessions loaded the skill by the Skill tool or by reading
its file. Launches from a literal prompt came from 21 sessions, replies to an
open tab from 18, briefs from 5 and drivers from 3. Some of the prompt and
reply sessions were testing the tool. Seven of the loads read closely were an
independent answer or a reader in a neighbouring pane (`blind-pair` and
`peer` snippets).

The old description opened on briefs and named only "an approved reply to an
attended tab". It now says what the skill does, then prompts before briefs,
and names neighbouring panes. `/consult` and `/review` run their voices
headless, so the description keeps ideas and reviews tied to a pane.

**Next pass compares:** whether a plain "run a consult" starts loading this
skill, which would mean the wording reaches too far.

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

## 2026-12-17 — `reply-to-tab`

A Planlab desk session sent seven approved replies by hand. Rex did not find
a block outside the caller's session until given its session too, three of
four Claude Code tabs sat in vim NORMAL mode, and each send needed its own
check that it arrived whole. `drive send` covers this only inside a batch.

Run live on disposable Rex sessions, Claude Code (vim on) and Codex:
arrived whole in INSERT and in NORMAL, with line breaks, quotes, backticks
and a dollar sign; refused a stale view, typed text (left in place), a tab
mid-turn, and a menu or a panel over the input box. Against a tab a driver
held, it refused, and `--driven` passed that check and stopped at a stale
view. A cold read had found that it typed into a covered box and that it
took drive's "text nobody sent" line for an arrival; it now checks only the
prompt itself, by containment, since Claude Code wraps a long paste in a tag.

**Not run:** a `--driven` send that arrives, and Claude Code with vim mode
off, where the `i` is taken back as `insert` in drive's
`internal/drive/action.go` does.

## 2026-12-18 — "Ask a tab", and an exit 3 that had arrived

A Planlab desk session (`mini2:32d91bf8`) advised from a tab's last reply
while the tab's design file recorded a different decision, and had no way
to ask it: every send was a reply in the user's voice, on their word. The
section lets a planning session ask in its own name.

The same session sent five replies and two driver prompts with
`reply-to-tab`. Six reported arrival. The seventh, a `/drive-session` line
with an `@` attachment sent to Claude Code, exited 3, and
`drive read --user` showed it whole about ten seconds later. The cause is
not established (the arrival wait, or how a slash command's prompt reads
back), so the script is unchanged and the exit-3 rule covered it.

**Not run:** a question sent under the new section.

## 2026-12-21 — a long `/skill` reply never ran

A Planlab desk session sent its driver a `/drive-session` prompt of one line
and over 900 characters. `reply-to-tab` exited 3: `rex send --submit` is one
paste, Claude Code folded it, and `pasted-command-check.py` stopped it. The
same week on mini2, agents used `reply-to-tab` 20 times and raw
`rex send --submit` 39 times, so the fix sits under both, in `rex-submit`.

Run live on Claude Code 2.1.353 (Haiku) in disposable tabs, with a skill that
starts only when typed. One paste, and the same text without paste markers,
both folded. Pieces of 400 characters did not, and 37 of 37 recorded prompts
matched what was sent, up to 22,000 characters, but for tabs, which Claude
Code turns into four spaces. Each of these broke once and set a rule in
`rex-submit`: a newline inside a piece folded in a 9-row terminal; a final
`@path` left the file menu open, which took Enter; a line holding only an
image's path became an image and left the prompt.

**Not run:** a long prompt to Codex, and a pane on another machine.
