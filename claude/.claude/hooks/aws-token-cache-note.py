#!/usr/bin/env python3
"""PostToolUse(Bash) hook: when a command reads the AWS SSO token cache or
passes a raw --access-token, add a note to its output so its result is not
read as the state of the sign-in.

Two misreadings, both on 2026-12-15 (mini2 session 3ccdb7bf): the
`expiresAt` in ~/.aws/sso/cache/*.json taken for the end of the sign-in,
when it is the hourly access token the CLI renews on its own; and an
UnauthorizedException from `aws sso list-accounts --access-token <cached
token>` taken for an ended sign-in, when the token was only an hour old.
`aws-login --status` and `aws-login --accounts` answer both questions
(~/dev/aws-login).

The note is context, never a refusal: a command that only names the path,
such as a commit message or a doc edit, gets the note and runs as it would
have. Commands run from aws-login's own checkouts get no note, since working
on the tool reads the cache on purpose. Unreadable input passes silently.
"""
import json
import os
import sys

MARKERS = (".aws/sso/cache", "--access-token")
EXEMPT = ("~/dev/aws-login", "~/dev/.worktrees/aws-login")
NOTE = (
    "AWS sign-in note: the `expiresAt` in ~/.aws/sso/cache is the hourly access "
    "token, which the AWS CLI renews on its own; it is not when the sign-in ends "
    "(that is about 7 days after the browser sign-in). A call with a raw "
    "`--access-token` fails once that token is an hour old even while the sign-in "
    "works. Ask `aws-login --status` whether the sign-in works and `aws-login "
    "--accounts` which accounts and roles it reaches; only if --status exits 1 "
    "has the sign-in ended, and then the person runs `aws-login`."
)


def main():
    try:
        payload = json.load(sys.stdin)
        command = payload["tool_input"]["command"]
    except (ValueError, KeyError, TypeError):
        return
    if not isinstance(command, str) or not any(m in command for m in MARKERS):
        return
    cwd = os.path.realpath(payload.get("cwd") or os.getcwd())
    for root in EXEMPT:
        root = os.path.realpath(os.path.expanduser(root))
        if cwd == root or cwd.startswith(root + os.sep):
            return
    print(json.dumps({"hookSpecificOutput": {
        "hookEventName": "PostToolUse", "additionalContext": NOTE}}))


if __name__ == "__main__":
    main()
