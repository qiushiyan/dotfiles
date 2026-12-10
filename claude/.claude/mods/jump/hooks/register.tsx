// jump: a list of the person's own prompts above the composer, opened with
// ctrl+x j, or alt+j (Rex's cmd+j sends that). ↑↓ walk the prompts and the conversation
// follows, each prompt brought to the top of the view; typing narrows the
// list; Enter stays there, Esc goes back to the bottom.
//
// The prompts are `$.session.messages`' user rows, and those sent while a turn
// ran, which the engine keeps as attachment rows that no read lists: those
// come from the transcript file, read on from where the last read stopped.
//
// Claude Code's band takes no keyboard a plugin can give it, so the list is
// drawn in the band and driven by the composer's keys, which `ui.key` takes
// while the list is open. A scroll made while answering a key counts as the
// person's own input, the one case where a plugin may move the conversation.
//
// A key hook has 50 ms to answer before the key goes on to the composer (an
// ↑ there recalls an old prompt), and a scroll counts as the person's only
// when it is called before the hook answers. So the hook works from prompts
// read ahead (at load, and as each turn starts and ends), calls the scroll and answers at
// once, and a fresh read lands in the open list behind it.

import type { EngineInterface, Register } from 'claude-code'

import { matching, opened, press, promptsFrom, readAttachments, refreshed, windowStart } from './prompts'
import type { Attachments, List, Prompt, Step } from './prompts'

// What opens and closes the list: the chord to type, and the one key Rex's
// cmd+j sends. A key hook hears no keys that reach the terminal in one read,
// so a sent chord can vanish where one key does not.
const isToggle = (e: { key: string; meta?: true; ctrl?: true }) =>
  e.key === 'ctrl+x j' || (e.key === 'j' && e.meta === true && e.ctrl === undefined)
// The most prompts the list shows at once; fewer where the band has less room.
const ROWS = 8

// The list while it is open: none while the prompts are still being read.
type Open = { list?: List; note?: string }

// The origin of each prompt row drawn so far, by message uuid: what tells a
// notification from the person's words once the row is on screen. Module
// state, so a reload starts it over and the rows drawn next fill it again.
const origins = new Map<string, string>()
// The prompts as last read, oldest first.
let prompts: Prompt[] = []
let open: Open | undefined

/** Brings a prompt to the top of the conversation; says so when it cannot. */
async function reveal($: EngineInterface, state: Open, id: string) {
  const moved = await $.ui.scroll({ to: { requestId: id }, block: 'start' })
  const note = 'deny' in moved ? 'not in view (before a compaction?)' : undefined
  if (open === state && state.note !== note) {
    state.note = note
    $.ui.invalidate('ui.render')
  }
}

/** Applies a step to the open list. */
function apply($: EngineInterface, state: Open, step: Step) {
  if (step.list === undefined) open = undefined
  else state.list = step.list
  if (step.reveal !== undefined) void reveal($, state, step.reveal)
  $.ui.invalidate('ui.render')
}

// The transcript file as read so far, for the attachment rows the messages
// leave out: up to `offset` bytes, `isSkipping` while inside a line longer
// than one read (never an attachment of ours).
type Transcript = { path: string; offset: number; isSkipping: boolean; attachments: Attachments }
let transcript: Transcript | undefined
// One read of the file at a time, each going on from where the last stopped.
let reading = Promise.resolve()
// The most one `$.fs.read` answers.
const CHUNK = 4 * 1024 * 1024

/** Reads the transcript file on from where the last read stopped, whole lines only. */
async function readTranscript($: EngineInterface) {
  const { transcriptPath: path } = await $.session.info()
  if (path === '') return
  const { size } = await $.fs.stat(path)
  if (transcript?.path !== path || size < transcript.offset) {
    transcript = { path, offset: 0, isSkipping: false, attachments: { parents: new Map(), queued: [] } }
  }
  const t = transcript
  while (t.offset < size) {
    const length = Math.min(CHUNK, size - t.offset)
    const text = await $.fs.read(path, { offset: t.offset, length })
    const end = text.lastIndexOf('\n')
    if (end === -1) {
      // A row still being written waits for the next read; one longer than
      // a read is skipped to its end.
      if (length < CHUNK) return
      t.offset += length
      t.isSkipping = true
      continue
    }
    const whole = text.slice(0, end + 1)
    readAttachments(t.isSkipping ? whole.slice(whole.indexOf('\n') + 1) : whole, t.attachments)
    t.isSkipping = false
    t.offset += new TextEncoder().encode(whole).length
  }
}

/** Reads the prompts again; an open list takes them in, its cursor kept. */
async function refresh($: EngineInterface) {
  const read = await $.session.messages({ last: 4096 })
  if ('deny' in read) return
  reading = reading.then(() => readTranscript($)).catch(() => {})
  await reading
  prompts = promptsFrom(read, origins, transcript?.attachments)
  if (open === undefined) return
  if (prompts.length === 0) {
    open = undefined
    $.ui.toast('No prompts to jump to yet')
  } else {
    open.list = open.list === undefined ? opened(prompts).list : refreshed(open.list, prompts)
  }
  $.ui.invalidate('ui.render')
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    void refresh($)
    return next(e)
  })

  // A turn starts on the prompt just sent and may end on one queued in it.
  on('turn.start', async ($, e, next) => {
    if (e.agentId === undefined) void refresh($)
    return next(e)
  })

  on('turn.complete', async ($, e, next) => {
    if (e.agentId === undefined) void refresh($)
    return next(e)
  })

  on('ui.render', { component: 'UserMessage' }, ($, e, next) => {
    origins.set(e.requestId, e.props.origin.kind)
    return next(e)
  })

  on('ui.key', { component: 'Prompt' }, ($, e, next) => {
    if (isToggle(e)) {
      if (open === undefined) {
        // Read ahead, the newest prompt comes into view now; read only now
        // (the first open after a reload), it waits for ↑ or ↓.
        open = {}
        if (prompts.length > 0) apply($, open, opened(prompts))
        void refresh($)
      } else {
        open = undefined
      }
      $.ui.invalidate('ui.render')
      return {}
    }
    if (open === undefined) return next(e)
    // Still reading: the list's keys wait for nothing, so they do nothing.
    if (open.list === undefined) return e.key === 'escape' ? next(e) : {}

    const step = press(open.list, e.key, e)
    if (step.isPassed) return next(e)
    apply($, open, step)
    return step.isBottom ? next({ ...e, action: 'scroll:bottom' }) : {}
  })

  on('ui.render', { component: 'AbovePrompt' }, ($, e, next) => {
    if (open === undefined) return next(e)
    const { Box, Text } = $.ui.resolve(e)
    if (open.list === undefined) return <Text dimColor>  reading the prompts…</Text>

    const { cursor, query } = open.list
    const shown = matching(open.list.prompts, query)
    const rows = Math.max(1, Math.min(ROWS, e.props.maxRows - 1))
    const first = windowStart(cursor, shown.length, rows)
    const count = shown.length === 0 ? 'no match' : `${cursor + 1}/${shown.length}`
    const filter = query === '' ? '' : `  filter: ${query}`
    const note = open.note === undefined ? '' : `  · ${open.note}`
    return (
      <Box flexDirection="column">
        {shown.slice(first, first + rows).map((prompt, i) => {
          const isAt = first + i === cursor
          return (
            <Text inverse={isAt} dimColor={!isAt} wrap="truncate-end">
              {`${isAt ? '❯' : ' '} ${String(first + i + 1).padStart(3)}  ${prompt.label}`}
            </Text>
          )
        })}
        <Text dimColor wrap="truncate-end">{`  ${count}${filter}${note}  · ↑↓ jump · type to filter · enter stay · esc bottom`}</Text>
      </Box>
    )
  })
}
