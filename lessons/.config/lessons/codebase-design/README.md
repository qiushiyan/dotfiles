# Codebase Design

Lessons for code that humans and cold sessions can change safely.

**Start with `~/.agents/skills/codebase-design/SKILL.md`.** Reviews and specs also read:

- [`steering.md`](steering.md) — what a change leaves for the next cold session: visible obligations, earned steering, the deterministic mechanism ladder (ordered by when checks fire), and the next-change walk.
- [`composition.md`](composition.md) — joining or extending an existing call path: the trace, pass-throughs, accretion vs integration, lava layers, and connascence.

**Open what matches the task:**

| Lesson | Read when |
|---|---|
| [`deep-modules.md`](deep-modules.md) | defining a module's interface, seam placement, deletion test, illegal states, or test seam |
| [`design-it-twice.md`](design-it-twice.md) | the interface is uncertain and warrants exploring radically different shapes first |
| [`deepening.md`](deepening.md) | restructuring an existing cluster of shallow modules across DB, network, or external dependencies |

The test-side counterparts live in [`../testing/`](../testing/README.md). Upstream methodology refreshes from `mattpocock/skills` are tracked in [`../.upstream/PINNED.txt`](../.upstream/PINNED.txt).
