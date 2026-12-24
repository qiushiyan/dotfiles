# Prototype, 2026-12-24: not wired to anything

`oq` wraps `scripts/obq` with a `sql` command, the `turns` and `calls` tables
and automatic self-exclusion. `SKILL-draft.md` is its guide. Session
`6477756d`.

## What the record says

Population: shell calls running `obq` or `obelisk --…` since 2026-10-06 on
all three machines, deduplicated by call id, that session excluded. 3,144
inline scripts in 437 sessions, classified by regex over their text.

- `sql()` is in 91–96% of scripts in every month since September (3,614
  scripts); 81% use no other main helper. `messages()` is in 1–3%.
- 62% are SELECTs with no logic, or one SELECT per item.
- "What the user typed" was written with 87 different filter sets. Replaying
  the SQL part of 703 session reads, 47% admitted rows the user did not write.
  Upper bound: filters applied later in JavaScript are not seen.
- Of 11,657 Claude user turns since November that pass `is_meta=0 AND
  is_sidechain=0`, one is an interruption and none a continuation: the text
  patterns in the skill only matter for transcripts lost before engine 0.4.0.
- A peer no longer waits four seconds for identity (0.4 s and 0.8 s measured).

## Trial: three questions, one Sonnet run per cell

| | calls | tokens | seconds |
|---|---|---|---|
| current skill | 46 | 284k | 370 |
| `oq` and its guide | 37 | 250k | 321 |
| a guide as short, plain `obq` | 48 | 286k | 324 |

All nine answers were right on the reference facts. One plain-`obq` run
forgot to exclude the calling session and read this session's own answer.
The arms ran an earlier `oq`: `ts` was renamed `timestamp` and the output
budget split afterwards, because of what they reported.

## Claude history split by a reboot

`mini2` rebooted on 2026-12-07 and its volume went from device 16777232 to
16777231. Engine 0.5.0 identifies a Claude store by device, inode and creation
time, so 1,365 sessions were orphaned and later ones got a `claude-b232…:`
prefix. The 1,365 root warnings that `obq` collapses are this. Fix and tests:
branch `fix/claude-device-renumber` in `~/dev/oss/obelisk`. On a clone of
mini2's index: full text for 0 of 40 sampled messages became 40 of 40, 309
missing messages returned, no warnings. Two sessions stay stored twice.
