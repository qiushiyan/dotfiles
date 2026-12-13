# Peer consultation in a neighbouring Rex pane

Lightweight consultation or holistic review with a coding agent already running
in another pane of your current Rex tab. You are the lead; the neighbour is a
**peer, not an authority**. Assume the neighbour pane already exists and has
finished its own pass — do not spawn one.

## Mechanics

1. **Find the neighbour pane** in your current Rex tab:

   ```sh
   ME=$(rex whoami --json)
   WIN=$(jq -r .window_id <<<"$ME")
   SELF=$(jq -r .block_id <<<"$ME")
   rex block ls --json | jq -r --arg w "$WIN" --arg s "$SELF" \
     '.blocks[] | select(.window_id == $w and .block_id != $s and .placement == "placed") | "\(.block_id)\t\(.label)"'
   ```

   If more than one neighbour pane appears, check labels and the tail of
   `rex capture -b <id> --trim` to pick the coding agent (ask the user if still
   ambiguous).

2. **Glance at its screen once:** `rex capture -b "$PEER" --trim --unwrap | tail -n 80`.
   Fullscreen TUIs and long scrollback routinely truncate earlier replies. Do
   not hunt JSONL transcripts or query Obelisk to recover what scrolled off —
   ask the neighbour to lead its Round 1 reply with a concise summary of its
   position instead.

3. **Exchange through files, never multi-line terminal pastes.** Create a
   scratch directory `/tmp/peer-<short-id>/` and number turns sequentially
   (`01-lead.md`, `02-peer.md`, `03-lead.md`, …). Send a single-line pointer via
   `rex send --submit`:

   ```sh
   rex send --submit -b "$PEER" "From your neighbour pane: read $DIR/01-lead.md and write your blunt reply to $DIR/02-peer.md, then run \`touch $DIR/02-peer.md.done\`. Stay read-only on the repo and do not rex-send back to my pane."
   ```

   Every message keeps those three ground rules: the neighbour stays read-only
   on tracked files, writes a `.done` marker last, and does not `rex send` back.

4. **Wait in one background command** — never chain repeated sleep timers or
   scrape TUI footer text:

   ```sh
   REPLY="$DIR/02-peer.md"
   for _ in $(seq 1 180); do
     [ -f "$REPLY.done" ] && break
     if [ -s "$REPLY" ]; then
       s1=$(wc -c < "$REPLY"); sleep 10; s2=$(wc -c < "$REPLY")
       [ "$s1" = "$s2" ] && break
     fi
     sleep 5
   done
   [ -s "$REPLY" ] && echo "ready: $REPLY" || echo "timeout: inspect rex capture -b $PEER --trim | tail -n 25"
   ```

## Discuss route (design convergence)

- **Take your own position first.** Write `$DIR/01-lead.md` with your current
  proposal, the key tradeoffs or doubts, what you saw on the neighbour's screen
  (or ask it to state its own findings first), and specific questions or
  tensions to debate.
- **Judge every point against code and data.** Adopt what holds up and rebut
  what does not with evidence — neither defer silently nor override silently.
- **Bound the loop to 1–3 rounds.** If Round 1 agrees on everything, run one
  short blind-spot round asking the neighbour to attack your shared assumptions
  and hunt what both sides missed rather than agreeing. Stop once converged or
  after 3 rounds.
- **Stop:** leave repository files unchanged. Present one converged hybrid
  proposal, what moved from your starting position and why, and only genuine
  unresolved forks for the user (both positions plus your recommendation).

## Review route (holistic post-build evaluation)

- **Brief the warm neighbour.** Write `$DIR/review-brief.md` naming the settled
  goal, what changed since convergence (diff range, changed files, or key
  decisions and doubts), and ask for a blunt holistic evaluation — bugs, missed
  consequences, simpler shapes, weak verification, or drift from what was
  agreed. Keep the neighbour read-only.
- **Verify before acting.** Check each finding against the actual code, diff,
  and tests. Fold confirmed fixes locally (no push, PR, or external sync) and
  re-run checks. Run a brief follow-up check only if fixes materially changed
  the design.
- **Stop:** report what changed (with file or commit refs), what you rejected
  and why, and any judgment call that waits on the user.
