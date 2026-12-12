# Mining a tool's usage history

**Start with one decision.** Name the change under consideration and what
evidence would reverse it. Turn claims into questions. For example, do
agents inspect a schema before guessing a column?

1. **Define one use.** Choose the unit, eligible tasks, dates and exclusions
   before querying. For recurrence, count independent questions. Link
   retries, delegated work and parallel sessions on the same question.
2. **Find candidates.** Follow [Obelisk](../obelisk/SKILL.md). Adapt the
   [usage query](#usage-and-follow-ups) or [pair query](#match-writers-to-readers).
   Record which machines answered. Sample across relevant dates, tasks and
   providers. Keep the exact query and constants beside the local ledger.
3. **Verify membership.** Read requests in context. Separate direct use,
   borrowed methods, quotes, continuations and adjacent tasks. Check
   [authorship](#predicates-that-are-easy-to-get-wrong) and
   [deduplicate copies](#counting-rules) before counting.
4. **Follow each confirmed use.** Read the report and later replies through
   the end of the task. Compare what the next person saw with what changed.
   Link each outcome to its evidence. Mark missing follow-through unknown.
5. **Challenge the explanation.** Compare a difficult episode with a similar
   success. Could a new requirement explain the repeated request? Follow
   linked sessions. Ask before widening the sweep. Stop when more reading
   would leave the decision and its limits unchanged.
6. **Report what holds.** Give the predicate, population, sample, exclusions,
   dates and missing coverage per machine. Compute rates on confirmed uses
   within the task window. Separate observed consequences from inferences.

## Counting rules

- **Check overlaps.** Use paths relative to home. In the usage query,
  insert `return [...new Set(events.map(r=>r.sid))]` before E and check
  `jq '[.[]|arrays|.[]]|group_by(.)|map(select(length>1))'`.
  Deduplicate copied sessions and their calls. Compare event IDs when
  copies diverge.
- **Writes and reads go through the shell too.** Count writes across
  `Edit`/`Write` and Bash heredocs (`cat >`, `python3 - <<`, `sed -i`), and
  reads across `Read` and `cat`/`sed -n`/`head`/`tail` after stripping
  heredocs (`<<…`) so heredoc writes naming a path do not inflate reads.

## Predicates that are easy to get wrong

- **Candidate user turns** match `role='user' AND content_type='text' AND
  COALESCE(is_meta,0)=0 AND COALESCE(is_sidechain,0)=0`, minus
  `This session is being continued%` and `[Request interrupted%`.
  Check authorship in context. A driver or neighbouring agent can speak
  through the same role. Separate their instructions and consultant briefs
  (including agy under `%-state-envoy-%`) from the user's corrections.
- **Corrections are scoped by session, never by whether the text names the
  tool.** The ones that decide a pass ("please revert", "go ahead") rarely do.
- **A reply's length and delay are not verdicts.** Read the report before it
  to tell approval from clarification, correction and restart.
- **A stored result of exactly 10,000 characters was cut by the index;**
  `raw()` windows the source. The harness's own output limit is separate.
- **Hook findings live in raw JSONL attachments, not the index.** Obelisk sees
  only shell output; read raw transcripts for hook findings, and split them by
  door (`Bash` vs `Edit`/`Write`) before judging hook noise.

## What evidence would test the explanation?

- **CLI:** check what the caller had to do to use the output. Look for
  retries, workarounds and consequences in the next action.
- **Reports:** follow each finding class into the repair. Verify the
  consequence before treating recurring maintenance as noise.
- **Documents:** among sessions doing the relevant work, how often did
  agents follow the pointer before editing? Check loaded context, alternate
  tools, task mix, initial prompts, extra searches and the eventual outcome.
- **Skill or snippet alone:** set `cli` to `''`. Compare follow-ups and
  changed files with similar unaided tasks.
- **Pipeline:** [match writers to readers](#match-writers-to-readers).

## Usage and follow-ups

Copy the JavaScript below into your Obelisk query file. Replace the example
identifiers, signatures and date. Save each round separately. Check warnings
before interpreting results. The reply sample is capped and takes only
the first candidate per event. For a complete candidate list, insert
`return events.map(({sid,uuid,ts}) => ({sid,uuid,ts}))` before E.

```bash
S=$(mktemp -d)
Q='/tmp/obq-<session-id>.mjs'  # substitute the literal ID as in Obelisk
~/.agents/skills/obelisk/scripts/obq "$Q" > "$S/mine.json" 2> "$S/warnings"
head -c 1000 "$S/warnings"
jq -c 'to_entries[] | {(.key): (.value | if has("not_reached") or has("error") then . else with_entries(.value |= length) end)}' "$S/mine.json"
jq -r 'to_entries[] | .key as $m | .value.subcommands[]? | [$m,.k,.calls,.sessions] | @tsv' "$S/mine.json" | head -40
```

```js
const self  = '<indexed session id per Obelisk>';
const cli   = 'envoy ';                 // the engine's Bash signature, trailing space included
const skill = 'review';                 // messages.skill value and /name
const path  = 'skills/review/SKILL.md'; // how the user invokes it by path
const outdir = '.local/state/envoy/';   // the engine's state dir or output files, as a path fragment
const since = '2026-08-01';             // verified fix date for the comparison window
const shell = `tc.name IN ('Bash','run_command')`;   // Claude's shell tool and agy's
const out   = {};

// A. population — who used it, how often, through which door
const candidate = `role='user' AND content_type='text' AND COALESCE(is_meta,0)=0 AND COALESCE(is_sidechain,0)=0
  AND text NOT LIKE 'This session is being continued%' AND text NOT LIKE '[Request interrupted%'`;
const invWhere = `${candidate} AND session_id <> '${self}' AND timestamp > '${since}'
  AND (skill='${skill}' OR text LIKE '%/${skill}%' OR text LIKE '%${path}%')`;
out.invocations = sql(`
  SELECT CASE WHEN skill='${skill}' OR text LIKE '%<command-name>/${skill}</command-name>%'
    OR text='/${skill}' OR text GLOB '/${skill}[ \t\r\n]*' THEN 'direct'
    WHEN text LIKE '%${path}%' THEN 'by-path' ELSE 'mention' END door,
    COUNT(*) n, COUNT(DISTINCT session_id) sessions FROM messages WHERE ${invWhere} GROUP BY door`);

const events = sql(`SELECT session_id sid, uuid, timestamp ts FROM messages WHERE ${invWhere}`);
const tally = (rows, keyOf) => {
  const t = {};
  for (const r of rows) { const k = keyOf(r); if (!k) continue; (t[k] ??= { calls: 0, s: new Set() }); t[k].calls++; t[k].s.add(r.sid); }
  return Object.entries(t).map(([k, v]) => ({ k, calls: v.calls, sessions: v.s.size })).sort((a, b) => b.calls - a.calls).slice(0, 15);
};

if (cli) {
  out.sessions = sql(`
    SELECT s.id, substr(s.title,1,50) title, substr(s.project,-30) project, substr(s.started_at,1,10) day, COUNT(*) calls
    FROM tool_calls tc JOIN sessions s ON s.id = tc.session_id JOIN messages m ON m.uuid=tc.message_uuid
    WHERE ${shell} AND m.timestamp > '${since}' AND tc.input_json LIKE '%${cli}%' AND s.id <> '${self}'
    GROUP BY s.id ORDER BY s.started_at DESC LIMIT 10`);
  // B. usage shape
  const calls = sql(`
    SELECT tc.message_uuid uuid, tc.session_id sid, tc.input_json, tr.content, tr.is_error, m.timestamp ts
    FROM tool_calls tc JOIN messages m ON m.uuid = tc.message_uuid
    LEFT JOIN tool_results tr ON tr.tool_use_id = tc.id
    WHERE ${shell} AND tc.input_json LIKE '%${cli}%' AND tc.session_id <> '${self}' AND m.timestamp > '${since}'`);
  for (const call of calls) events.push(call);
  const cmdOf = r => { try { const i = JSON.parse(r.input_json); return i.command || i.CommandLine || ''; } catch { return ''; } };
  const shellNoise = t => /^(2>|&&|\|{1,2}|>|;|"|\$|`)/.test(t);
  out.subcommands = tally(calls, r => { const i = cmdOf(r).indexOf(cli); if (i < 0) return '';
    return cmdOf(r).slice(i + cli.length).split(/\s+/).filter(t => t && !shellNoise(t)).slice(0, 2).join(' '); });
  out.flags       = tally(calls.flatMap(r => (cmdOf(r).match(/--[a-z-]+/g) || []).map(f => ({ sid: r.sid, f }))), r => r.f);

  // C. candidates — errors, repeated commands, index-capped reads; inspect context before classifying failures
  out.errors = tally(calls.filter(r => r.is_error), r => (r.content || '').replace(/\s+/g, ' ').slice(0, 90));
  const seen = new Map();
  for (const r of calls) { const c = cmdOf(r); seen.set(c, (seen.get(c) || 0) + 1); }
  out.rerolls = [...seen].filter(([, n]) => n > 1).sort((a, b) => b[1] - a[1]).slice(0, 15).map(([c, n]) => ({ n, cmd: c.slice(0, 120) }));
  out.index_capped_reads = sql(`
    SELECT COUNT(*) n, COUNT(DISTINCT tc.session_id) sessions FROM tool_calls tc JOIN tool_results tr ON tr.tool_use_id = tc.id
    JOIN messages m ON m.uuid = tc.message_uuid
    WHERE tc.name IN ('Read','read_file') AND tc.file_path LIKE '%${outdir}%' AND length(tr.content) >= 10000
      AND tc.session_id <> '${self}' AND m.timestamp > '${since}'`);

  // D. workarounds — ad-hoc processing of engine output, and the question behind it
  out.workarounds = sql(`
    SELECT tc.session_id sid, substr(tc.input_json,1,160) cmd,
      (SELECT substr(p.text,1,160) FROM messages p WHERE p.session_id=tc.session_id AND p.role='assistant' AND p.content_type='text'
         AND p.timestamp < m.timestamp ORDER BY p.timestamp DESC LIMIT 1) asked
    FROM tool_calls tc JOIN messages m ON m.uuid = tc.message_uuid
    WHERE ${shell} AND tc.session_id <> '${self}' AND m.timestamp > '${since}'
      AND (tc.input_json LIKE '%${outdir}%')
      AND (tc.input_json LIKE '%python%' OR tc.input_json LIKE '%jq %' OR tc.input_json LIKE '%sleep %' OR tc.input_json LIKE '%until %')
    ORDER BY m.timestamp DESC LIMIT 10`);
}

// E. Explicit friction tags
const used = [...new Set(events.map(r => r.sid))].map(s => `'${s}'`).join(',') || "''";
out.friction_markers = sql(`
  SELECT m.session_id sid, m.uuid, substr(m.text,1,300) text FROM messages m
  WHERE ${candidate} AND m.timestamp > '${since}'
    AND m.session_id NOT IN (SELECT id FROM sessions WHERE project LIKE '%-state-envoy-%')
    AND m.text LIKE '%friction:%' AND m.session_id IN (${used})
  ORDER BY m.timestamp DESC LIMIT 15`);

// F. Candidate replies. Verify who sent them.
const replies = (r, limit='LIMIT 1') => sql(`
  SELECT session_id sid, source, (SELECT project FROM sessions WHERE id=messages.session_id) project,
    uuid, timestamp ts, length(text) len, substr(text,1,160) t
  FROM messages WHERE session_id=:sid AND ${candidate} AND timestamp > :ts ORDER BY timestamp ${limit}`,
  { sid:r.sid, ts:r.ts }).map(n => ({...n,at:r.uuid,gapMin:Math.round((Date.parse(n.ts)-Date.parse(r.ts))/60000)}));
const seenNext = new Set(); out.after = [];
for (const r of events.sort((a,b)=>b.ts.localeCompare(a.ts))) {
  const [n] = replies(r);
  if (!n || seenNext.has(n.uuid)) continue;
  seenNext.add(n.uuid);
  out.after.push(n);
}
out.after_shape = tally(out.after, x => x.len <= 40 ? x.t.trim().toLowerCase() : 'long');
out.after = [...out.after.filter(x => x.len <= 40).slice(0, 6),
             ...out.after.filter(x => x.len > 40).slice(0, 6)];

return out;
```

The user tags some corrections `friction:`. A peer reply can precede an
untagged correction. For all later candidates after a confirmed event,
insert `return replies(events.find(r => r.uuid === '<uuid>'), '')` before
`seenNext` on its machine. Slice by task and read the preceding report via
`messages({ around: uuid })`. Use `raw(uuid, { offset, limit })` for clipped
results.

## Match writers to readers

For a handoff, spec or status page, match the reader to the exact version
the writer left. Check what the reader rebuilt and what needed rechecking.

- **the reader's window** — from the user message that carries the pointer
  (the brief's path, or `/<onboarding-skill>`) to the first user turn after
  it; `messages.input_tokens` on the window's last assistant row is the
  recorded input count; check provider and cache accounting before comparing it.
- **the writer** — verify the last write before pickup. The sketch finds
  `Write` and `Edit` candidates. Check shell writes and same-name files too.
- **overlap** — intersect both agents’ read paths, including shell reads,
  by stage (core doc, route, brief, gate, other doc, code). Check which
  facts actually overlapped.
- **claimed falsifications** — assistant text containing `falsif%` locates
  claims to inspect. Verify each against the cited source at the writer's
  anchor and the pickup revision. An empty `git log <anchor>..<pickup> --
  <cited paths>` establishes no committed change in those paths, not that
  the reader's accusation is true; runtime or external facts may also drift.

Run this as a separate Obelisk query. Replace the identifiers, date and
paths. Confirm the artifact and writer before counting a pair.

```js
const self = '<indexed session id per Obelisk>';
const since = '<start date>';
const out = {};
const briefDir = '.handoffs/<project>/';          // the writer's output, as a path fragment
const pointer  = '/<onboarding-skill>';           // what the reader's first message carries
const stage = f => /README\.md$|agent\.md$/.test(f) ? 'core' : /routes\//.test(f) ? 'route'
  : f.includes(briefDir) ? 'brief' : /pickup\//.test(f) ? 'gate' : /docs\//.test(f) ? 'doc' : 'code';
const pathsOf = tc => { const j = JSON.parse(tc.input_json);            // Read → file_path; Bash → paths before heredoc (<<)
  return tc.name === 'Read' ? [j.file_path] : (j.command || '').split('<<')[0].match(/\S+\.(md|ts|go|sh)\b/g) || []; };
// G. pairs — a reader window per pointer message; the writer is whoever wrote that brief's file
const readers = sql(`SELECT m.session_id sid, m.uuid, m.timestamp ts, m.text FROM messages m
  WHERE m.role='user' AND COALESCE(m.is_meta,0)=0 AND COALESCE(m.is_sidechain,0)=0
    AND m.session_id <> '${self}' AND m.text NOT LIKE 'This session is being continued%'
    AND m.text LIKE '%${briefDir}%' AND m.text LIKE '%${pointer}%' AND m.timestamp > '${since}'`);
out.pairs = readers.map(r => {
  const slug = (r.text.match(new RegExp(briefDir + '([\\w/-]+)\\.md')) || [])[1];
  if (!slug) return { reader: r.sid, uuid: r.uuid, unclassified: 'No artifact path extracted' };
  const writer = sql(`SELECT tc.session_id sid, m.timestamp ts FROM tool_calls tc
    JOIN messages m ON m.uuid=tc.message_uuid
    WHERE tc.name IN ('Write','Edit') AND tc.input_json LIKE :artifact AND m.timestamp < :pickup
    ORDER BY m.timestamp DESC LIMIT 1`, { artifact: `%${slug}.md%`, pickup: r.ts })[0];
  const next = sql(`SELECT timestamp ts FROM messages WHERE session_id=:sid AND role='user'
    AND content_type='text' AND COALESCE(is_meta,0)=0 AND COALESCE(is_sidechain,0)=0
    AND timestamp > :ts AND text NOT LIKE 'This session is being continued%'
    AND text NOT LIKE '<command-%' AND text NOT LIKE 'Base directory for this skill:%'
    ORDER BY timestamp LIMIT 1`, { sid: r.sid, ts: r.ts })[0];
  const end = next?.ts || '9999'; // no follow-up: end of available evidence, outcome unknown
  const reads = (sid, start, end) => new Set(sql(`SELECT tc.name, tc.input_json
    FROM tool_calls tc JOIN messages m ON m.uuid = tc.message_uuid
    WHERE tc.session_id=:sid AND tc.name IN ('Read','Bash')
      AND m.timestamp >= :start AND m.timestamp < :end`, { sid, start, end }).flatMap(pathsOf));
  const rd = reads(r.sid, r.ts, end), wr = writer ? reads(writer.sid, '', writer.ts) : new Set();
  const overlap = {}; for (const f of rd) if (wr.has(f)) overlap[stage(f)] = (overlap[stage(f)] || 0) + 1;
  const mentions = sql(`SELECT uuid, timestamp, substr(text,1,240) text FROM messages
    WHERE session_id=:sid AND role='assistant' AND content_type='text' AND COALESCE(is_meta,0)=0
      AND timestamp >= :start AND timestamp < :end AND text LIKE '%falsif%' LIMIT 10`,
    { sid: r.sid, start: r.ts, end });
  return { slug, reader: r.sid, uuid: r.uuid, writer: writer?.sid, overlap,
           followup_observed: !!next, falsification_candidates: mentions };
});
return out;
```

The sketch searches only the reader’s machine. If the writer is missing,
look up the same slug and cutoff with `obq --on <machine>` on each other
machine. Strip home prefixes before intersecting read paths.

Report confirmed pairs with reader tokens, overlap by stage, verified
falsifications (changed source / wrong at anchor), and unresolved claims.
Deduplicate claims before counting. Only a verified error at the anchor is
attributed to the writer; keep unknowns out of that failure count.
