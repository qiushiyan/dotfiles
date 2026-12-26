#!/usr/bin/env bash
# usage.sh <session-id> [days=90] — tool, agent-type and skill usage on every machine, via obelisk.
# Prints one merged object: {machines, since, sessions, tools, agents, skills}; counts are summed
# across machines, each row with its per-machine split. A skill's by_path counts the sessions that
# named its SKILL.md in a command. A machine whose entry in `machines` is not
# "ok" was not reached or rejected the query; the others' counts still stand.
set -uo pipefail
id=${1:?usage: usage.sh <session-id> [days]}; days=${2:-90}
since=$(date -u -v-"${days}"d +%F 2>/dev/null || date -u -d "-${days} days" +%F)
q=/tmp/obq-$id.mjs   # obelisk recognises the auditing session by this path
sed -e "s/__SELF__/$id/" -e "s/__SINCE__/$since/" "$(dirname "$0")/usage.mjs" > "$q"
out=$(~/.agents/skills/obelisk/scripts/obq "$q" 2>/dev/null)
[ -n "$out" ] || { echo "obq returned nothing; run it by hand to see why: obq $q" >&2; exit 1; }
jq -f "$(dirname "$0")/merge.jq" <<<"$out"
