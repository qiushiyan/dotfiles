# What is still uncertain?

Pick the question blocking your decision. Each example shows one way
to investigate it. Borrow the comparison, replace the data and follow
any evidence it fails to explain. Skip the examples when none fits.

- **Would my check notice a real change?** [Challenge the check](examples/probe.py)
  with a harmless variation, a broken branch and a fault that never fires.
- **What survived a handoff?** [Compare downstream decisions](examples/handoff.py)
  for what a reader retained and what they discovered independently.
- **Did the work justify the grade?** [Inspect saved runs](ARTIFACTS.md)
  before commissioning another replay.

The Python demos use fictional records. Read or run either locally,
for example `python3 ~/.agents/skills/improve-tool/examples/probe.py`.
Keep real data and any adapted probes in the private study directory.
