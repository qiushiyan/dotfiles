---
name: emil-design
description: Use when the user names emil-design, Emil’s UI skills or aiforui to borrow a pattern, explore designs, improve or review UI, or asks how other products design something.
---

# Use Emil’s UI skills

Read `~/dev/aiforui-skills/README.md` through **Choosing skills**. Search its
cluster or project headings only as needed. Read selected skills and required
siblings at `~/dev/aiforui-skills/<name>/SKILL.md`. They aren't installed.
Keep `~` in handoffs and paid text private.

Use a working neighbor to show what to borrow and why. Project components,
tokens and decisions win. Report conflicts. Record transferable project
lessons under the matching README heading when edits are in scope.

## 1. Pick the route

- **Reference** for a question, a pattern within another task or a read-only
  review. Give the relevant rule, how it fits here and a check, or return
  findings in the caller’s format. Resume the caller’s task. Stop this
  workflow here. “How do other products do this?” is `emil-ui-research` with
  README § emil-ui-research in practice.
- **Prototype** when design direction is open or unclear. Steps 2 to 6.
- **Improve** for a known change or “no prototype”. Step 2, build directly,
  then step 6.
- **Finish** to implement a pick or close on built work. Step 5 for a live
  prototype, then step 6. Reproduce and fix assigned findings first.

Use requested skills. Otherwise start with one or two per pass, plus required
prototype skills. Compare the same action after each change.

## 2. Look at it live, then split the findings

Walk the UI as its users do before reading code: the real roles and data,
desktop and 390px wide, and the worst content (the longest name, forty rows,
the empty state).

Record timing issues in motion. Keep probes within scope.

**Prototype only.** Fix what holds across directions first. For each open
decision, name the directions you would build. Where many products have
solved it, offer `emil-ui-research` first. Recommend a default for
open product questions. Give this split in your first reply with the skills
from `emil-prototype` Phase 3 and a reason for each. Wait for the answer
before building variants.

## 3. Prototype

Run `emil-prototype` (the course's; the personal `prototype` is for logic and
state models) with README § emil-prototype in practice. Use the project’s
harness where available, such as Planlab’s `pl-prototype-bar`, and meet its
conditions for rendering.

Put a choice that cuts across variants, such as a font or a nav mode, on the
control panel beside the numbers, with a button that copies the settings, so
the user's reply is a paste.

## 4. Hand over a preview the user can open

The user often reads your work from another machine, so a `localhost` link
reaches nothing. On any machine:

- Publish the dev server with `tailscale serve --bg --https=<port>
  http://127.0.0.1:<dev port>` on a port `tailscale serve status` does not
  list. On mini2 the CLI is
  `/Applications/Tailscale.app/Contents/MacOS/Tailscale`. The host name is
  `.Self.DNSName` in `tailscale status --json`.
- Make the app accept that origin: sign-in callbacks and dev allowed-origin
  lists usually name only localhost.
- Open the exact link in a fresh, signed-out `agent-browser` session, then
  sign in and reach the picker as the user will. A link that works only in
  your session is a 404 for the user.

After `emil-prototype`'s comparison table, give that link, the account and
sign-in steps, the route, and the URL parameter or keys that switch variants.

## 5. After the choice

- A reply that takes parts from several variants is a mix. Run
  `emil-prototype/MIX.md`, as Phase 6 directs. Show its matrix
  with the rows you would take and stop, then build the ticked rows as a new
  variant beside the originals, so it has to beat them on the page. If the
  user leaves the parts to you, skip the matrix: state the base you chose,
  build that variant, and list each part with its source and cost.
- When the user settles, record why the choice won and which options lost where
  the project keeps design decisions (a spec, a design doc, the PR body), or
  ask where. An alternative the user wants kept goes there with the gist of
  how to build it.
- Promote the winner as `emil-prototype` Phase 7 says, and remove any origin
  allowance step 4 added. A project's harness retires by its own skill's
  rules. A picker or control panel the user keeps on purpose stays.

## 6. Close on the real code

On the integrated diff (or the PR if unchanged), replay the original action
with the worst content. Check what the user can now do.

1. `emil-ui-polish`.
2. `emil-ui-review`. Fix blockers and should-fixes in scope. Report the rest.
3. `emil-prep-for-prod <changed paths>`, reading its lanes yourself: at this
   scope its subagent fan-out costs more than it finds.

One report gives each verdict, what you fixed, what you checked only by
reading, what still needs a device or a person, and a link to the built UI as
in step 4.
