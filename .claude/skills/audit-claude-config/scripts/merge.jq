# Adds the machines' counts together: {machines, sessions, tools, agents, skills}, each row with
# a per-machine breakdown. A machine that answered with an error or was not reached is listed.
def mx: to_entries | map(select(.value | type == "object" and has("tools")));
(mx) as $ok
| {
  machines: (to_entries | map({(.key): (if (.value | type == "object" and has("tools")) then "ok" else .value end)}) | add),
  since: ($ok[0].value.since),
  sessions: ($ok | map(.value.sessions) | add),
  tools: ([$ok[] | .key as $m | .value.tools[] | {k: .tool, m: $m, n: .calls, last}]
    | group_by(.k) | map({tool: .[0].k, calls: (map(.n) | add), last: (map(.last) | max), by: (map({(.m): .n}) | add)})
    | sort_by(-.calls)),
  agents: ([$ok[] | .key as $m | .value.agents[] | {k: .agent, m: $m, n: .calls, last}]
    | group_by(.k) | map({agent: .[0].k, calls: (map(.n) | add), last: (map(.last) | max), by: (map({(.m): .n}) | add)})
    | sort_by(-.calls)),
  skills: ([$ok[] | .key as $m | .value.skills[] | {k: .skill, m: $m, n: .sessions, p: .by_path, last}]
    | group_by(.k) | map({skill: .[0].k, sessions: (map(.n) | add), by_path: (map(.p) | add), last: (map(.last) | max), by: (map({(.m): .n}) | add)})
    | sort_by(-.sessions, -.by_path))
}
