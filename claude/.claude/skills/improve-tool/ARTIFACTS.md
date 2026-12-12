# Does the grade describe the work?

On mini2 this example locates what the next user actually runs, even
when grades agree. Substitute your saved run, arms, case and artifact.
This only reads local records.

```sh
cd ~/dev/skill-evals && .venv/bin/python - <<'PY'
from skill_eval import Study

study = Study.open("runs/hc3-opus-20261211")
for pair in study.pairs(arms=["none", "contract"]):
    if not pair.slot.startswith("silent-wiring-bench/"):
        continue
    print(pair.slot, pair.states, pair.matched, pair.comparable)
    for row in pair.cells:
        if row is None:
            continue
        files = [str(p) for p in row.kept if p.name == "run-bench.mjs"]
        print(row.slot, row.judge_evidence, row.checks, files or "artifact unavailable")
PY
```

Compare `row.answer` locally with the saved implementation. Does the
default command exercise the workload the agent measured? Inspect before
running retained code and use isolated copies. Missing files leave
that behavior unknown. Inspect both outcomes even when grades cannot be compared.
Compare only checks in `pair.comparable` after verifying inputs and rubric.
Matching draw numbers imply no shared seed.

This example pairs two arms in one worker directory. For a grid inspect
`run.coverage` and `run.rows` for each run in `study.runs`. To pair the
same arms across runs, use `Study.open(path1, path2).pairs()` instead.
Use [EVALS.md](EVALS.md) if saved work cannot settle the question.
