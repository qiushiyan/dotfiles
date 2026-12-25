#!/usr/bin/env python3
"""SessionStart(compact) hook: a session driving a live batch is told, straight
after a compaction, to read its driving documents again.

A compaction puts back SKILL.md at most, never the files beside it, and a
driver without them misjudged a release by a rule it had read that morning.
Replayed on real drivers, this notice was followed 6 times in 6 before any
other step, and 0 in 3 without it (drive-session's EVIDENCE.md, 2026-12-25).

Only the driver hears it. `drive batch current --session` matches the
conversation's own id, so a session being driven, a helper started from the
driver's pane and a driver whose batch has ended get nothing. When drive cannot
say, the hook exits 1 with one line, which Claude Code shows the user and never
the model: silence there would look like "not a driver".
"""
import json
import os
import subprocess
import sys

DRIVE = os.path.expanduser("~/.local/bin/drive")
LIMIT = 4  # seconds drive has to answer
SKILL = "~/dotfiles/claude/.claude/skills/drive-session"
NOTICE = """This conversation was just compacted, and this session drives the batch {batch}. The summary does not carry your driving instructions, and only SKILL.md may have been put back.

Before you next send a step, answer an ask, or judge what a session did, read these again:

- {skill}/PLANLAB.md if you drive Planlab sessions, ITELL.md if you drive iTELL ones
- ~/dotfiles/docs/session-pipeline.md, sections The stages and Who decides
- {skill}/SESSION.md and REPORTING.md, and SKILL.md if its text is not above

Then work from `drive status` and `drive log`, not from the summary."""


def unknown(why):
    print(f"driver-compacted: could not tell whether this session drives a batch: {why}", file=sys.stderr)
    return 1


def main():
    try:
        event = json.load(sys.stdin)
        session, source = event["session_id"], event["source"]
    except (ValueError, KeyError, TypeError):
        return unknown("the hook's input has no session id or source")
    if source != "compact":
        return 0
    try:
        found = subprocess.run([DRIVE, "batch", "current", "--session", session],
                               capture_output=True, text=True, timeout=LIMIT)
    except OSError as e:
        return unknown(f"{DRIVE}: {e.strerror}")
    except subprocess.TimeoutExpired:
        return unknown(f"drive did not answer in {LIMIT} s")
    if found.returncode:
        return unknown((found.stderr.strip().splitlines() or [f"drive exited {found.returncode}"])[0])
    batch = found.stdout.strip()
    if batch:
        print(json.dumps({"hookSpecificOutput": {
            "hookEventName": "SessionStart",
            "additionalContext": NOTICE.format(batch=batch, skill=SKILL)}}))
    return 0


sys.exit(main())
