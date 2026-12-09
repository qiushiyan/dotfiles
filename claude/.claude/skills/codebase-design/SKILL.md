---
name: codebase-design
description: Codebase design and steering roadmap for agent-navigable code. Use when designing or reviewing module structure, interfaces, call paths, seams, or patterns later sessions will copy.
---

# Codebase Design

Design code that steers the next cold session through visible obligations, small doors, and deterministic checks rather than prose. All methodology lives in `~/.config/lessons/codebase-design/`.

- **Required reading:**
  - `~/.config/lessons/codebase-design/steering.md` — visible obligations, earned steering, the mechanism ladder ordered by when checks fire, and the next-change walk.
  - `~/.config/lessons/codebase-design/composition.md` — how a change joins existing call paths (the trace, pass-throughs, accretion vs integration, lava layers, connascence).
  Skip either only when a caller asks for a single companion below.
- **Situational companions:** open `~/.config/lessons/codebase-design/README.md` to pick the matching lesson (includes `deep-modules.md` for module/interface/depth/seam/adapter vocabulary and the deletion test, and `design-it-twice.md` for parallel interface exploration).
- **Tests and doubles:** `~/.config/lessons/testing/README.md`.
