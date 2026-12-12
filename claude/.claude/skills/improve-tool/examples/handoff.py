"""Did the next reader keep one decision at the expense of noticing another?

Run with python3 ~/.agents/skills/improve-tool/examples/handoff.py.
Hold the task and checkout fixed and vary what reaches the reader. Inspect
the exact brief and final work. Here the brief asks for keyboard access.
The existing product also requires offline use. Score both from evidence
in the final design, keeping missing outcomes visible. If the original brief
is unavailable, report differences without attributing them to its wording.
With only marginal totals, joint success is bounded by max(0, a+b-n) and
min(a, b) for counts a and b over the same n designs.
"""

# One fictional task, one writer, multiple reader attempts. None means no
# final design available. An empty set means neither issue was addressed.
designs = {
    "goal alone": [{"offline"}, {"keyboard", "offline"}, set()],
    "goal and brief": [{"keyboard"}, {"keyboard"}, None],
}


def summarize(attempts):
    observed = [design for design in attempts if design is not None]
    counts = {issue: sum(issue in design for design in observed)
              for issue in ("keyboard", "offline")}
    counts["both"] = sum({"keyboard", "offline"} <= design for design in observed)
    return len(observed), counts


if __name__ == "__main__":
    print("One task. Check both outcomes again on fresh tasks and writers.")
    for condition, attempts in designs.items():
        n, counts = summarize(attempts)
        print(condition, "missing", len(attempts) - n)
        for issue, count in counts.items():
            print(" ", issue, f"{count}/{n}" if n else "unknown")
