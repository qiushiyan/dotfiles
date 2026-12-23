# Codex CLI: when to change the context window

Sessions opened by `start-session` and `drive open` use `astra --long`. The
user chose this for desk and driver work, so removing explicit `/compact`
steps or leaving compaction to the harness does not change it. By hand,
`astra` keeps the model's window; add `--long` when a large comparison needs
to stay together or a pause would interrupt live pairing. `astra-medium`
always includes `--long`; use `astra --medium` for the default window.
See [launchers](agent-clis.md#codex-launchers).
Persistent mode gives the agent more opportunity to keep working; it is not
a memory setting.

## What the numbers mean

For GPT-6.3 Astra in Codex CLI 0.179.0, three numbers described the same
default session:

| Tokens | Meaning |
|---:|---|
| 272,000 | Model window before headroom |
| 258,400 | Usable context reported at 95% of the window |
| 244,800 | Automatic compaction threshold at 90% of the window |

[Codex computes both percentages from the full window](https://github.com/openai/codex/blob/rust-v0.179.0/codex-rs/protocol/src/openai_models.rs#L608-L628).
An explicit threshold can lower the trigger but cannot push it above that
90% cap. The long launcher raises the window to 400k and sets the trigger to
360k for that invocation. Raising just the trigger would not do it. On a
model or CLI change, check the active model catalog and matching CLI source
before interpreting the status display.

For the same model through Pi, use [Pi's context rules](pi.md#codex-models-in-pi-context-and-compaction).
A shared provider does not imply a shared summarizer or trigger.

## What the long window buys

Launched builds run long enough to compact several times. On mini2, sessions
from 11–23 December with at least 100 tool calls compared as follows:

| Astra builds | Default (13) | Long (6) |
|---|---:|---:|
| Compactions per 1,000 tool calls | 4.9 | 3.6 |
| Mean input per model call | 145k | 204k |

Across interactive Astra sessions the median pause was about the same (64 s
and 68 s). About 99% of input was cached in both groups. The tasks differed,
and neither quality nor quota use was measured. The choice buys fewer
interruptions, not a proven better result.

## Why does plain `astra` keep the model's window?

The [32-thread Astra audit](research/2026-12-20-codex-compaction-sessions.md)
found an 80-second median automatic pause. In the ten most frequently
compacted threads, compaction took 2.4% of summed turn time. That can still
break the flow of pairing. It does not show that a larger window would help
unattended work. The strongest scope mismatch also involved new evidence
and a revised recommendation; the audit could not isolate forgetting.

The [December 2026 X survey](research/2026-12-20-codex-compaction-x.md)
records arguments for earlier compaction, larger windows and changing when
the wait happens. The cost argument for Sol does not establish an optimal
Astra threshold. The local audit did not compare window sizes either.

## When to reopen the decision

- **A constraint disappears.** Trace the last still-current instruction to
  the first conflicting action. Check whether the agent reread the agreed
  spec or received a later change. Put chat-only decisions and rejected
  alternatives in the existing brief; account for dropped scope at delivery.
  Reconsider the windows if independent builds repeatedly lose explicit
  decisions across compaction despite rereading them.
- **Pairing stalls.** Measure time actually blocked, not just compaction
  counts. If this recurs, compare similar sessions with and without `--long`.
  Check both waiting time and whether the same constraints survive.
- **Compaction repeats immediately.** Compare input before and after each
  event and count intervening tool calls. Context that fails to shrink is a
  different problem from a long task steadily refilling the window.
- **Quota runs short.** Compare Codex use with and without `--long` before
  dropping it from the launchers.
- **A driven session looks idle.** Check the recorded final reply and task
  completion against the driver's outstanding prompt before restarting.
  A missed completion won't improve with more context.

If the evidence is sparse, keep both defaults.
Record new measurements separately from the dated reports; change this advice
when the evidence changes the decision.
