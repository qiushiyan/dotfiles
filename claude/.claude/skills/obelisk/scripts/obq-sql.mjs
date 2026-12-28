// The half of `obq` that knows SQL. `obq` runs it as:
//   node obq-sql.mjs build            statements on stdin -> an engine script
//   node obq-sql.mjs wrap <script>    a script that uses the tables -> the same with them defined;
//                                     exit 3 for one that does not
//   node obq-sql.mjs searches         a statement or script on stdin -> exit 0 when it looks for
//                                     something inside a text the index cuts, else 3
//   node obq-sql.mjs print [--full]   obq's JSON on stdin -> rows as text
// `turns` and `calls` are common table expressions put in front of a statement
// that names them, so they work on the stock engine and change no index.
import { readFileSync } from 'node:fs';

const [mode, arg] = process.argv.slice(2);
const USES_TABLES = /\b(?:FROM|JOIN)\s+(?:[^;()]*?,\s*)?(?:turns|calls)\b/i;

// A pattern tied to a text's start ('gwt %') is safe from the cut; one built at run time may not be.
const CUT_TEXT = String.raw`\b(?:text|result|content|command|input_json)`;
const SEARCHES = new RegExp(String.raw`${CUT_TEXT}\s+(?:NOT\s+)?(?:LIKE|GLOB)\s+(?!'[^%*$'])|\binstr\s*\(\s*(?:\w+\.)?${CUT_TEXT}\s*,|_fts\s+MATCH\b`, 'i');

// Codex injects these as user messages, and the index does not mark them.
const CODEX_INJECTED = ['# AGENTS.md instructions%', '<recommended_plugins>%', '<heartbeat>%', '<skill>%', '<turn_aborted>%', '<subagent_notification>%'];

// Runs inside the engine. The session asking is left out of both tables,
// unless the statement or its parameters name it.
const prelude = ids => `{
  const base = sql, own = ${JSON.stringify(ids)};
  const views = hide => \`turns AS NOT MATERIALIZED (
    SELECT m.session_id, m.uuid, m.timestamp, m.role, m.text, s.title, s.project, COALESCE(m.source, s.source, 'claude') AS source
    FROM messages m JOIN sessions s ON s.id = m.session_id
    WHERE m.content_type = 'text' AND m.role IN ('user', 'assistant') AND COALESCE(m.is_meta, 0) = 0
      AND COALESCE(m.is_sidechain, 0) = 0 AND COALESCE(m.visibility, 'visible') = 'visible'
      AND m.text NOT LIKE 'This session is being continued%' AND m.text NOT LIKE '[Request interrupted%'
      AND NOT (s.source = 'codex' AND m.role = 'user' AND (${CODEX_INJECTED.map(p => `m.text LIKE '${p}'`).join(' OR ')}))\${hide('m')}),
  calls AS NOT MATERIALIZED (
    SELECT tc.session_id, tc.id, tc.message_uuid, m.timestamp, tc.name,
      CASE WHEN json_valid(tc.input_json) THEN CASE json_type(tc.input_json)
        WHEN 'text' THEN tc.input_json ->> '$'
        WHEN 'object' THEN COALESCE(tc.input_json ->> '$.command', tc.input_json ->> '$.cmd', tc.input_json ->> '$.CommandLine')
      END END AS command,
      tc.file_path, tc.input_json, tr.content AS result, COALESCE(tr.is_error, 0) AS is_error,
      COALESCE(m.is_sidechain, 0) AS is_sidechain, s.title, s.project, COALESCE(m.source, s.source, 'claude') AS source
    FROM tool_calls tc JOIN messages m ON m.uuid = tc.message_uuid JOIN sessions s ON s.id = tc.session_id
      LEFT JOIN tool_results tr ON tr.tool_use_id = tc.id
    WHERE COALESCE(m.visibility, 'visible') = 'visible'\${hide('tc')})\`;
  globalThis.sql = (statement, ...params) => {
    const text = String(statement ?? '');
    if (!${USES_TABLES}.test(text)) return base(statement, ...params);
    const named = text + JSON.stringify(params);
    const hidden = own.filter(id => !named.includes(id.slice(0, 8)));
    const tables = views(t => hidden.map(id => \` AND \${t}.session_id <> '\${id}' AND \${t}.session_id NOT LIKE '%:\${id}'\`).join(''));
    const cte = /^\\s*WITH\\s+(RECURSIVE\\s+)?/i.exec(text);
    return base(cte ? \`WITH \${cte[1] ?? ''}\${tables}, \${text.slice(cte[0].length)}\` : \`WITH \${tables} \${text}\`, ...params);
  };
}
`;

const ownIds = () => ['CLAUDE_CODE_SESSION_ID', 'CODEX_THREAD_ID', 'ANTIGRAVITY_CONVERSATION_ID']
  .map(name => process.env[name] ?? '').filter(id => /^[\w-]{8,}$/.test(id));

// Statements end at a ; that is outside quotes and comments.
function split(text) {
  const statements = []; let current = '', quote = '';
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (quote) { if (c === quote) quote = ''; }
    else if (c === "'" || c === '"') quote = c;
    else if (c === '-' && text[i + 1] === '-') { while (i < text.length && text[i] !== '\n') i++; current += '\n'; continue; }
    else if (c === '/' && text[i + 1] === '*') { const end = text.indexOf('*/', i + 2); i = end < 0 ? text.length : end + 1; current += ' '; continue; }
    else if (c === ';') { statements.push(current); current = ''; continue; }
    current += c;
  }
  return [...statements, current].map(s => s.trim()).filter(Boolean);
}

const LINE = 300, TOTAL = 28000;
const text = value => (value == null ? '' : String(value));
const clip = value => { const s = text(value).replace(/\s+/g, ' ').trim(); return s.length > LINE ? `${s.slice(0, LINE)}…(+${s.length - LINE})` : s; };

function print(answers, full) {
  const sets = Object.values(answers).flatMap(a => (Array.isArray(a) ? a : [])).filter(set => !Array.isArray(set) || set.length).length;
  const budget = Math.floor(TOTAL / Math.max(1, sets));
  const lines = [];
  for (const [machine, answer] of Object.entries(answers)) {
    if (!Array.isArray(answer)) { lines.push(`== ${machine}: ${answer.not_reached ? `not reached (${answer.not_reached})` : `error: ${answer.error}`}`); continue; }
    if (answer.length > 1 && answer.every(set => Array.isArray(set) && !set.length)) { lines.push(`== ${machine}: 0 rows from all ${answer.length} statements`); continue; }
    answer.forEach((rows, i) => {
      const head = `== ${machine}${answer.length > 1 ? ` #${i + 1}` : ''}`;
      if (!Array.isArray(rows)) { lines.push(`${head}: error: ${rows.error}`); return; }
      lines.push(`${head}: ${rows.length} row${rows.length === 1 ? '' : 's'}`);
      if (!rows.length) return;
      const columns = Object.keys(rows[0]);
      if (!full) lines.push(columns.join(' | '));
      let used = 0;
      for (const [n, row] of rows.entries()) {
        const long = full ? columns.filter(c => /\n/.test(text(row[c])) || text(row[c]).length > 80) : [];
        let line = full
          ? [`--- ${columns.filter(c => !long.includes(c)).map(c => `${c}=${text(row[c])}`).join(' | ')}`,
            ...long.map(c => (long.length > 1 ? `[${c}]\n` : '') + text(row[c]))].join('\n')
          : columns.map(c => clip(row[c])).join(' | ');
        if (used && used + line.length > budget) { lines.push(`… ${rows.length - n} of ${rows.length} rows not printed (output limit). Narrow the statement, use --on, or --json > file.`); break; }
        if (line.length > budget) line = `${line.slice(0, budget)}…(+${line.length - budget})`;
        used += line.length; lines.push(line);
      }
    });
  }
  return lines.join('\n');
}

if (mode === 'build') {
  const statements = split(readFileSync(0, 'utf8'));
  if (!statements.length) { console.error('obq: sql needs a statement, as one argument or on stdin'); process.exit(2); }
  // One failing statement leaves the others' rows.
  const run = s => `(() => { try { return sql(${JSON.stringify(s)}); } catch (e) { return { error: e.message }; } })()`;
  process.stdout.write(`${prelude(ownIds())}return [${statements.map(run).join(', ')}];\n`);
} else if (mode === 'wrap') {
  const script = readFileSync(arg, 'utf8');
  if (!USES_TABLES.test(script)) process.exit(3);
  process.stdout.write(prelude(ownIds()) + script);
} else if (mode === 'searches') {
  process.exitCode = SEARCHES.test(readFileSync(0, 'utf8')) ? 0 : 3;
} else if (mode === 'print' || mode === 'json') {
  const answers = JSON.parse(readFileSync(0, 'utf8'));
  const failed = Object.values(answers).some(a => Array.isArray(a) && a.some(set => !Array.isArray(set)));
  // One statement needs no list around its rows.
  const single = answer => (Array.isArray(answer) && answer.length === 1 ? answer[0] : answer);
  console.log(mode === 'print' ? print(answers, arg === '--full')
    : JSON.stringify(Object.fromEntries(Object.entries(answers).map(([machine, answer]) => [machine, single(answer)]))));
  if (failed) process.exitCode = 1;
}
