# Did compaction disrupt Astra builds? — 20 December 2026

The pauses were real. The strongest scope mismatch was also real, but the
record did not show that compaction caused it. Two much longer apparent
stalls happened **after Codex finished**. These distinctions informed the
[Codex CLI decision](../codex-compaction.md).

This is a public digest of a saved-session audit. It omits private task names,
thread identifiers, transcript links and deployment details. The
[X survey](2026-12-20-codex-compaction-x.md) supplied hypotheses, not data
for the counts below.

## Sample and measurement

The search covered three machines. The counts come from one workstation's
timestamped Codex CLI records. Of 56 top-level interactive threads with user
input, 32 covered implementation, tooling, documentation or delivery. The
review excluded eight strategic reviews and 16 probes, advice or unrelated
threads. All 32 started on 11–20 December and used GPT-6.3 Astra. Six spanned
multiple files. The unit was a thread, not a file or a project. Counts include
work subsequently rewound; different threads could continue the same task.

| Compactions per thread | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 16 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Threads | 9 | 8 | 5 | 5 | 2 | 1 | 1 | 1 |

Three of 68 events matched explicit `/compact` requests in the driver log.
The other 65 took 85 minutes in total. The recorded input just before them
ranged from 239,058 to 246,992 tokens. These observations are not the CLI's
configured trigger. Of 63 mid-turn automatic events, 62 were followed by a
tool call before the next user message or final answer. In the other case
the agent reported the commits it had just pushed.

| Automatic events | Count | Median input before | Median input after | Median duration |
|---|---:|---:|---:|---:|
| All 32 threads | 65 | 244,600 | 31,279 | 80 s |
| Ten threads with at least three events of either kind | 47 | 244,634 | 31,997 | 89 s |

All ten frequently compacted threads used High effort, none Persistent. All
47 automatic events shrank context. The longest took 135 seconds. Across 40
consecutive pairs in the same thread, including manual events, the median gap
was 192 top-level tool calls and the minimum was 17. This group showed neither
the reported one-tool loop nor repeated growth after compaction.

Including manual events, those ten threads spent 68m 33s compacting over
47.3 summed turn-hours (2.4%). The audit measured compaction start to finish
and task start to completion or interruption. Turns overlap across threads
and include tool and approval waits. This is neither time spent waiting at the
keyboard nor time a larger window would necessarily save.

## Did the next action respect the decision?

Continuing to call tools says little about recall. The audit compared earlier
instructions with later behavior, including cases where a different choice
would have changed the outcome.

- **Withdrawn gate.** An earlier proposal required at least five baseline
  failures out of fifteen to proceed. The brief removed that condition.
  Three compactions later, only three cases failed and the agent correctly
  continued with all three parts of the build without another reminder.
- **Refreshed constraints.** One build still distinguished an absolute limit
  from a separately reported ratio after 15 events. Another escalated a
  latency breach under the agreed rule. Both reread the spec and the work
  instructions, which repeated key decisions. That tests the workflow, not
  unaided model memory.
- **Stop condition.** A release task crossed compaction between the scope
  instruction and delivery. The agent left an unrelated upgrade out and
  stopped before merging as requested.
- **Unexplained scope reduction.** A proposal for a reusable library and
  searchable investigations became a few examples in one place. The user
  approved a narrower recommendation but had to ask what had happened to
  the rest. The agent acknowledged not explaining the reduction. One
  compaction intervened, but so did consultation and experimental results.
  The old proposal was absent verbatim from the visible replacement history;
  the encrypted summary could not show whether it had been forgotten.

For that last case, adding subsequent observed growth to the original input
suggested roughly 333k tokens by recommendation and 390k by delivery. Even a
360k trigger might only have moved the interruption into implementation.
This arithmetic holds later work fixed; it is not a replay.

## Two apparent stalls were missed completions

After interruptions, two recovered turns recorded final answers and task
completion. Drive still treated the prompts as unanswered when follow-ups
arrived roughly 2h28 and 3h26 later. Those intervals overlapped. Both threads
were near the context limit, but neither showed overflow or a compaction loop.
The reader at the time expected a fresh user message in the recovery turn.

The audit also identified a separate ordering hazard: an automatic compaction
could precede the turn's user message and look like a standalone manual command.
It found no missed wake attributable to that sequence. The diagnostic test is
one completed reply per original prompt, with no invented manual command.

This was observational, with no comparison run at a different window size,
no independent retest of the implementations and no Pi sessions. It cannot
estimate the effect of changing thresholds or enabling Persistent mode.
