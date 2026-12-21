# When the decision rests on a measurement

Give the reader a way to challenge your method before trusting the result.
For a measurement you made, state what was counted, how and what came back.
For a number supplied by someone else, point to the source.

Include the source and window, unit, denominator, exclusions and important
gaps. For judgment calls identify the rater and the boundary. Check that
the query covers the situation the decision concerns. Include receipts
the reader can inspect, especially counterexamples.

Save the queries and raw results beside the brief. Give absolute paths,
what the reader may rerun and what is available only as a snapshot. For
a one-off observation record when and how it was taken. Label truncation
and missing evidence. Keep interpretations with the position.

<example>
- **Source and window:** the Obelisk session index (`~/.obelisk/obelisk.sqlite`), Claude sessions only, 2026-09-01 → 09-22.
- **Population and denominator:** one row is a pickup window — a user turn carrying `Pickup gate:` and `Brief:` up to the next non-meta user turn; 78 windows, 42 with a design packet. Excluded: this session, continuation summaries, sidechains, 7 Codex pickups.
- **Predicates and queries:** `<scratchpad>/consult/last-query.mjs` and its outputs `pickups.json`, `design.json`, `consult.json`; the packet is the last assistant text in the window matching `## 5|ountershape|Framing:`. The voice holds `obelisk --query` and can re-run or vary any of them.
- **Classification:** section 5 of each packet read by one rater into proposal / hybrid / countershape; the hybrid-versus-countershape boundary was a judgment call.
- **Coverage gaps:** stored text truncates at 10,000 chars, so four packets lost their tail; a packet that omitted the section heading is unmatched.
- **Not measured:** consult adoption matched packet → dispatched position → synthesis; the "no foundational objection" count is the voice's own phrase over the whole session.
- **Receipts:** `21cde994` (split sent back), `e10cb080` `9dd07e2f` (a consult replaced the shape), `5cda2689` `f3315735`.
</example>
