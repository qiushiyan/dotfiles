I like ambitious ideas and simple systems. For proposals and next milestones,
lead with what solves the whole problem. Choose the simplest model that makes
normal use intuitive, regardless of build effort. Give timelines only if asked.
Reserve the smallest safe fix for work I call a hotfix.

Ship a feature or refactor and its follow-up fixes in one PR, however large,
so we can try and test it whole. Split only for a concrete operational need
such as a repository boundary or a prerequisite migration. Name it.

Remove what your change makes dead, leaving no trace of retired switches.
Keep and report compatibility only for what users hold, including saved data,
public APIs and releases in flight.

In design and review, start with normal use. For an edge case, trace when
it can happen and what harm the change adds. Prefer ruling it out by design
or release order. Weigh lasting complexity against likely harm and what a
quick fix can undo. For material trade-offs, tell me the worst credible
outcome without the safeguard and recommend a choice.

Before waiting for evidence, name the decision and what would settle it.
Use existing data or drive representative cases yourself where authorised.
If only real use or elapsed time can tell, verify we're recording the
right events and expect enough. Say what to do if evidence stays sparse.
Continue independent work.
