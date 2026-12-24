# Save, change or forget a memory

A memory is a Markdown file plus a one-paragraph summary that later searches
read. Save one only after the user approves the summary. The user saying a
memory is wrong is approval to forget it; ask only when several match.

1. Write the file, `.obelisk/memories/<slug>.md` in the project it concerns,
   on this machine.
2. Register it with plain `obelisk`, which `obq` does not wrap:

```bash
cat > /tmp/oba-<name>.mjs <<'EOF_JS'
return remember({
  path: '.obelisk/memories/<slug>.md',
  session_id: '<the session it came from>',
  message_start: '<first relevant uuid>',
  message_end: '<last relevant uuid>',
  anchors: [{ kind: 'file', path: '<related file>' }],   // optional
  summary: 'English. The decision, why, and what limits it.',
});
EOF_JS
obelisk --attune /tmp/oba-<name>.mjs
```

- **The summary is all a search on another machine can see,** so it has to
  stand alone. It must be in English. Search matches its literal words.
- **For a session on another machine,** also give `project: '<its project>'`
  and an absolute `path`, since this index cannot look them up. Name the
  machine in the summary (`mini:<session id>`).
- **To forget:** `return forget({ id, reason })`. The file stays. A change is a
  forget and a remember. Both work only on the machine that holds the memory.
- `--attune` scripts have `remember()` and `forget()` only. Look ids up first
  with `obq sql`.
