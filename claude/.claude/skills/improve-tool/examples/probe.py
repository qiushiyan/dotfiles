"""Can the check distinguish a real regression from lost visibility?

Run with python3 ~/.agents/skills/improve-tool/examples/probe.py.
The fictional exporter must deliver both copies. Inspect the received
items independently of the exporter's own success message. For a real
system choose an observable boundary, work in an isolated copy and record
whether the fault actually changed the intended input to the check.
"""

EXPECTED = {"print", "screen"}


def export(layout, drop=None):
    # Stand in for the consumer. An empty receipt is different from no receipt.
    receipts = {}
    injected = False
    for destination in sorted(EXPECTED):
        if destination == drop:
            injected = True
            receipts[destination] = []
        else:
            receipts[destination] = ["page"]
    if layout == "rows":
        receipts = list(receipts.items())
    elif layout == "partial":
        del receipts["screen"]
    return receipts, injected


def check(receipts):
    delivered = dict(receipts)
    # A confirmed loss settles the question even when another receipt is missing.
    if any(delivered[key] != ["page"] for key in EXPECTED.intersection(delivered)):
        return "fail"
    return "pass" if EXPECTED.issubset(delivered) else "unknown"


def challenge(observe):
    cases = [
        ("normal", "map", None, "pass"),
        ("same deliveries, other layout", "rows", None, "pass"),
        ("only the second copy lost", "map", "screen", "fail"),
        ("incomplete evidence", "partial", None, "unknown"),
        ("known loss plus missing evidence", "partial", "print", "fail"),
        ("fault missed its target", "map", "old-name", "unexercised"),
    ]
    for name, layout, drop, expected in cases:
        receipts, injected = export(layout, drop)
        if drop is not None and not injected:
            actual = "unexercised"
        else:
            actual = observe(receipts)
        yield name, expected, actual


def first_only(receipts):
    return "pass" if dict(receipts)["print"] else "fail"


if __name__ == "__main__":
    for label, observe in [("first receipt only", first_only), ("both receipts", check)]:
        for name, expected, actual in challenge(observe):
            comparison = "OK" if actual == expected else f"missed {expected}"
            print(label, name, actual, comparison, sep=" | ")
