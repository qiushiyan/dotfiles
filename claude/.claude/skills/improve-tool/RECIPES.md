# What would change the decision?

Read just the section that helps with the uncertainty you have now.
Combine methods, return when a result surprises you, or invent a better
check. The study paths below start at `~/dev/agent-experiments/`. Name the source
when reporting a result. Distinguish user history, replays and synthetic
tasks. Keep real data and adapted probes in the private study directory.

- **Could a passing check miss a failure?** Run the fictional [fault
  demo](examples/probe.py) with `python3 ~/.agents/skills/improve-tool/examples/probe.py`.
  Did the fault fire? In `docs/2026-12-12-downstream.md` § When a check passes,
  a synthetic benchmark exposes two plausible checks making opposite errors.
  Run `python3 docs/benchmark_audit.py` from that checkout.
- **Did the grade capture what mattered?** `docs/experiments.md` § Inspect
  saved work pairs results while keeping missing evidence visible.
  Follow the actual output into its next use.
- **Who had to get something right next?** Choose a section of
  `docs/2026-12-12-downstream.md`. The historical replays in § Handoff pickup
  compare what a fresh reader retained and discovered. § Strategic review
  tests the final fix against an objection. § Codebase design injects a
  regression into a synthetic project after another author changes it.
- **Could you reconstruct the decision?** Use `docs/turn-replay.md` for
  the original request or `docs/pr-replay.md` for a reviewed revision.
  For repeated intervention, trace the user's replies through [MINE.md](MINE.md)
  and compare what actually changed.

The studies are readable without private runs. Where the checkout is
unavailable, test the same question against local evidence. Mark what
you cannot observe.
