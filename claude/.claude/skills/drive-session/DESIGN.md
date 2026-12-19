# Driving Planlab through review and release

The driver sends what I would type by hand. The same filing and merge
keys should work whether I stay at the keyboard or leave the driver in
charge. Going to bed changes who can settle design questions. It has no
bearing on which CI failures count.

If I am going to start a strategic review anyway, start it when the PR
opens. A review can use the time while automated feedback arrives. The
builder hands over a head and a list of outstanding checks. One session
owns changes at a time. Keep the original worktree, close the builder and
let the reviewer follow the change through the last push.

Treat waiting for a review, running tests and releasing as separate
decisions. Review churn counts the commits `fixed` decisions name,
which can include rework I asked for. Continue reviewing that
work. A test failure still needs its own explanation. An unchanged
mergeable head keeps its results, while a different head needs fresh evidence. Reserve the shared release hold for
the approved merge and closeout so another ready PR can ship while checks
run.
