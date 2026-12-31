---
name: codebase-design
description: Codebase design and steering roadmap for agent-navigable code. Use when designing or reviewing module structure, interfaces, call paths, seams, or patterns later sessions will copy.
---

# Codebase design

Aim for **independence of change**: a rule is changed once, wherever its
consequences are used, and two rules that differ for good reasons can each move
alone. Simple means little is entangled. A small diff or a familiar pattern can
still be tangled.

## Taking a position

- **Find what makes the behaviour right,** beneath the example that raised it.
  “Skip the holiday email for the Oslo office” is an example. “Skip it where the
  office is closed that day” is the reason, and other offices need it too. When
  the reason reaches past the request, offer the wider change as a choice.
- **Try three cases:** the one you were given, a neighbour that should work the
  same way, and the nearest one that should stay different.
- **Extend what exists.** Find where this behaviour is decided today and change
  that. Design as if the system had always needed it. A second way beside the
  first needs a reason the first could not carry it, and a flag or special case
  is a second way.
- **Earn the structure.** Share a part when places make the same decision for
  the same reason today. Leave a one-off direct, and look-alikes that change
  for different reasons apart.

For a choice that is costly to undo, sketch a second shape with a different
owner or interface, and take the one whose callers need to know least to use it
correctly.

## Building

- **One owner for each decision.** Others ask it, and a copied condition is a
  second owner. Many may read a fact while one may change it: a report uses the
  exchange rate that billing sets. Check outside input where it enters, and
  again only what can change in between, such as a permission since withdrawn.
- **A small door.** Export what callers need and keep the raw parts private, or
  the shortcut becomes the interface.
- **The wrong version does not compile.** Prefer required fields, closed unions
  and named states. Where others will copy the shape and no type can hold it,
  add a test or lint rule that names the fix.
- **Finish the move.** Change the callers and delete the old way together. Keep
  it only for stored data, public APIs and clients still running.

## Before review

Walk the change through its callers. If the rule changed tomorrow, what else
would have to change with it? If others will copy this shape, walk the next
change as a session that copies yours: what does its search find, and what can
it skip while every check stays green? Fix what either walk shows, or report it
when you are the reviewer.

When a finding lands on an earlier fix, or several share an assumption, write
that assumption down and test it before fixing again.

## Read when it fits

In `~/.config/lessons/codebase-design/`:

- `composition.md` to join or extend an existing call path, by tracing one real
  path from entry to effect
- `steering.md` when others will copy the shape: worked examples, and where a
  check should fire
- `deep-modules.md` for an interface, or for the vocabulary (module, interface, depth,
  seam, adapter, leverage, locality) and the deletion test
- `design-it-twice.md` to explore different shapes, `deepening.md` to
  restructure a cluster of shallow modules

Tests and doubles: `~/.config/lessons/testing/README.md`.
