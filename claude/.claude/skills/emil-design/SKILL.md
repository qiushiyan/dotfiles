---
name: emil-design
description: UI work through Emil Kowalski's aiforui skills, from prototyped variants to the ship check. Use when the user asks for emil-design, or names the emil or aiforui skills.
---

# Design a UI change with Emil's skills

## The skills

Read `~/dev/aiforui-skills/README.md` § Choosing skills first. For unfamiliar
cases search `MAP.md` beside it. Read each selected skill and required sibling
by path at `~/dev/aiforui-skills/<name>/SKILL.md`. They aren't installed.
Keep `~` in handoffs across machines. Keep paid text private.

Find a working example nearby. Name what to borrow and why. Project tokens,
components and design decisions win. Report conflicts. If screens repeatedly
drift, trace the shared component and its allowed overrides before proposing
a system review. Add transferable project lessons to the private README.

## 1. Pick the route

Decide from the request; when it is unclear, prototype.

- **Prototype:** the direction is open. Steps 2 to 6.
- **Improve:** the user knows the change or says no prototype. Step 2,
  then build with the narrowest matching skill and continue to step 6.
- **Finish:** the user has picked a variant, or the UI is already built, as in
  an open PR. Step 5 if a prototype is still up, then step 6.

Include requested skills. Beyond the prototype loadout, apply one or two
at a time. Compare the same action before and after each pass.

## 2. Look at it live, then split the findings

Walk the UI as its users do before reading code: the real roles and data,
desktop and 390px wide, and the worst content (the longest name, forty rows,
the empty state).

Describe the failure as an action and an observable result. For overflow
try `emil-break-ui`, for jumps on load `emil-fix-layout-shift`, for motion
that breaks on rapid reversal `emil-interrupt-ui`. Keep probes in scope.
Record timing issues in motion. Replay the failing action after the fix.

**Prototype only.** Fix what holds across directions first. For each open
decision, name the directions you would build. Recommend a default for
open product questions. Give this split in your first reply with the skills
from `emil-prototype` Phase 3 and a reason for each. Wait for the answer
before building variants.

## 3. Prototype

Run `emil-prototype` (the course's; the personal `prototype` is for logic and
state models) with the README's adjustments. Where the project has its own
harness, such as planlab's `pl-prototype-bar`, use it instead of `PICKER.md`
and meet its conditions for rendering.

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
2. `emil-ui-review`. Fix its blocking and should-fix findings.
3. `emil-prep-for-prod <changed paths>`, reading its lanes yourself: at this
   scope its subagent fan-out costs more than it finds.

One report gives each verdict, what you fixed, what you checked only by
reading, what still needs a device or a person, and a link to the built UI as
in step 4.
