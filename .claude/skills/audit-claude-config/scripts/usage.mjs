// Obelisk projection: what Claude sessions on this machine actually used since __SINCE__.
// usage.sh fills __SELF__ (the auditing session, left out) and __SINCE__.
const self = '__SELF__';
const since = '__SINCE__';
const p = { self, since };
const base = `FROM tool_calls tc JOIN messages m ON m.uuid = tc.message_uuid
  WHERE m.timestamp >= :since AND tc.session_id <> :self AND m.source = 'claude'`;
// Tools: MCP servers collapse to one row each, so a 40-tool server reads as one line.
const tools = sql(`SELECT CASE WHEN tc.name LIKE 'mcp__%' THEN substr(tc.name, 1, instr(substr(tc.name, 6), '__') + 6) || '*' ELSE tc.name END AS tool,
  COUNT(*) AS calls, COUNT(DISTINCT tc.session_id) AS sessions, substr(MAX(m.timestamp), 1, 10) AS last
  ${base} GROUP BY tool ORDER BY calls DESC LIMIT 80`, p);
const agents = sql(`SELECT COALESCE(json_extract(tc.input_json, '$.subagent_type'), '(default)') AS agent,
  COUNT(*) AS calls, substr(MAX(m.timestamp), 1, 10) AS last
  ${base} AND tc.name IN ('Agent', 'Task') GROUP BY agent ORDER BY calls DESC LIMIT 30`, p);
// Skills: obelisk tags every message a skill drives with its name, so sessions per skill counts
// typed and model invocations alike.
const skills = sql(`SELECT skill, COUNT(DISTINCT session_id) AS sessions, substr(MAX(timestamp), 1, 10) AS last
  FROM messages WHERE timestamp >= :since AND session_id <> :self AND source = 'claude'
    AND skill IS NOT NULL AND skill <> '' GROUP BY skill ORDER BY sessions DESC LIMIT 200`, p);
// Other skills and briefs reach a skill by its file, which leaves no skill tag. Any command that
// names the file counts, a search or an edit included.
const paths = {};
for (const r of sql(`SELECT session_id, COALESCE(file_path, '') || ' ' || COALESCE(command, '') AS text FROM calls
  WHERE timestamp >= :since AND session_id <> :self AND source = 'claude'
    AND (file_path LIKE '%/skills/%/SKILL.md' OR command LIKE '%/skills/%/SKILL.md%')`, p)) {
  for (const m of r.text.matchAll(/skills\/([a-z0-9-]+)\/SKILL\.md/g)) (paths[m[1]] ??= new Set()).add(r.session_id);
}
for (const s of skills) s.by_path = paths[s.skill]?.size ?? 0;
const tagged = new Set(skills.map((s) => s.skill));
for (const [skill, ids] of Object.entries(paths)) if (!tagged.has(skill)) skills.push({ skill, sessions: 0, last: null, by_path: ids.size });
const sessions = sql(`SELECT COUNT(*) AS n FROM sessions WHERE started_at >= :since AND id <> :self AND source = 'claude'`, p)[0].n;
return { since, sessions, tools, agents, skills };
