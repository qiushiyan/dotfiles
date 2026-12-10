// What the jump list holds and how it reads: the person's own prompts, in the
// order they were sent, each as one line, including those sent while a turn
// ran. Pure, so the tests hold it.

/** One prompt the list offers: its row's id (the message uuid) and its line. */
export type Prompt = { id: string; label: string }

/** A user message as `$.session.messages({ last })` gives it. */
export type Message = { role: string; text: string; uuid?: string; toolResults?: readonly unknown[] }

// Origins the transcript row names (UserMessage props) that are the person's
// own words. A row not drawn yet has no origin known, and the text decides.
const OWN = new Set(['composer', 'bridge', 'sdk', 'unclassified'])

// What the engine stores as a user message without the person typing it, or
// typed but not a prompt: task notifications, slash commands and their output,
// hook and system text, each opening with a tag (a paste does too, and is
// kept), and the marker an interrupt leaves.
const isFramed = (text: string) =>
  (text.startsWith('<') && !text.startsWith('<pasted_content')) || text.startsWith('[Request interrupted')

/**
 * What the transcript file holds that the messages leave out. A prompt sent
 * while a turn runs is delivered into it as an attachment row, which
 * `$.session.messages` does not list, though the view draws it as a prompt
 * and scrolls to its uuid. Attachment rows chain by parent to the user row
 * they follow: `parents` holds each one's, `queued` the prompts among them.
 */
export type Attachments = { parents: Map<string, string>; queued: { id: string; text: string }[] }

/** Takes in the attachment rows among whole transcript lines. */
export function readAttachments(lines: string, into: Attachments) {
  for (const line of lines.split('\n')) {
    if (!line.includes('"type":"attachment"')) continue
    let row: { type?: string; uuid?: string; parentUuid?: string | null; isSidechain?: boolean; attachment?: Record<string, unknown> }
    try {
      row = JSON.parse(line)
    } catch {
      continue
    }
    if (row.type !== 'attachment' || row.isSidechain === true || typeof row.uuid !== 'string') continue
    if (typeof row.parentUuid === 'string') into.parents.set(row.uuid, row.parentUuid)
    const { type, commandMode, prompt, origin } = row.attachment ?? {}
    const kind = (origin as { kind?: string } | undefined)?.kind
    if (type !== 'queued_command' || commandMode !== 'prompt' || typeof prompt !== 'string') continue
    if (kind === undefined || kind === 'human' || OWN.has(kind)) into.queued.push({ id: row.uuid, text: prompt })
  }
}

/** The person's prompts among messages and the ones delivered between them, oldest first. */
export function promptsFrom(
  messages: readonly Message[],
  origins: ReadonlyMap<string, string>,
  attachments: Attachments = { parents: new Map(), queued: [] },
): Prompt[] {
  // Each delivered prompt goes after the message row it chains to; one that
  // chains to none here (compacted, rewound, read ahead of its row) waits.
  const rows = new Set(messages.map(m => m.uuid))
  const delivered = new Map<string, { id: string; text: string }[]>()
  for (const q of attachments.queued) {
    let at = attachments.parents.get(q.id)
    for (let hops = 0; at !== undefined && !rows.has(at) && hops < 64; hops++) at = attachments.parents.get(at)
    if (at !== undefined && rows.has(at)) delivered.set(at, [...(delivered.get(at) ?? []), q])
  }

  const prompts: Prompt[] = []
  const add = (id: string, raw: string) => {
    const text = raw.trim()
    const origin = origins.get(id)
    if (text === '' || isFramed(text) || (origin !== undefined && !OWN.has(origin))) return
    prompts.push({ id, label: label(text) })
  }
  for (const m of messages) {
    if (m.uuid === undefined) continue
    if (m.role === 'user' && (m.toolResults?.length ?? 0) === 0) add(m.uuid, m.text)
    for (const q of delivered.get(m.uuid) ?? []) add(q.id, q.text)
  }
  return prompts
}

/**
 * A prompt as one line: its first line of the person's own words. A paste
 * with nothing typed before it reads as the paste's first line, marked.
 */
export function label(text: string): string {
  const at = text.indexOf('<pasted_content')
  const own = (at === -1 ? text : text.slice(0, at)).trim()
  if (own !== '') return firstLine(own)
  const pasted = text.slice(at).replace(/^<pasted_content[^>]*>/, '').replace(/<\/pasted_content[^>]*>[\s\S]*$/, '')
  return `[paste] ${firstLine(pasted)}`
}

function firstLine(text: string): string {
  return (text.split('\n').find(line => line.trim() !== '') ?? '').trim().replace(/\s+/g, ' ')
}

/** The prompts whose line holds every word of the query, in any order and case. */
export function matching(prompts: readonly Prompt[], query: string): Prompt[] {
  const words = query.toLowerCase().split(/\s+/).filter(word => word !== '')
  return prompts.filter(p => words.every(word => p.label.toLowerCase().includes(word)))
}

/** The first index of a window of `size` rows over `length` that keeps `cursor` in view. */
export function windowStart(cursor: number, length: number, size: number): number {
  return Math.max(0, Math.min(cursor - Math.floor(size / 2), length - size))
}

/** An open list: every prompt, what is typed to narrow it, the row under the cursor. */
export type List = { prompts: readonly Prompt[]; query: string; cursor: number }

/**
 * What a key does to an open list: the list after it (none: closed), the
 * prompt to bring into view, whether the view goes back to the bottom, and
 * whether the key is not the list's and goes on to the composer.
 */
export type Step = { list?: List; reveal?: string; isBottom?: boolean; isPassed?: boolean }

/** A list opened on these prompts: the cursor on the newest. */
export function opened(prompts: readonly Prompt[]): Step {
  const list = { prompts, query: '', cursor: prompts.length - 1 }
  return { list, reveal: prompts.at(-1)?.id }
}

/** One key pressed while the list is open, as `ui.key` spells it. */
export function press(list: List, key: string, mods: { ctrl?: boolean; meta?: boolean } = {}): Step {
  const shown = matching(list.prompts, list.query)
  const at = (next: List): Step => ({ list: next, reveal: matching(next.prompts, next.query)[next.cursor]?.id })
  const narrowed = (query: string): Step => at({ ...list, query, cursor: matching(list.prompts, query).length - 1 })
  switch (key) {
    case 'up':
    case 'down': {
      const cursor = Math.max(0, Math.min(shown.length - 1, list.cursor + (key === 'up' ? -1 : 1)))
      return at({ ...list, cursor })
    }
    case 'return':
      return {}
    case 'escape':
      return { isBottom: true }
    case 'backspace':
      return narrowed(list.query.slice(0, -1))
  }
  // A named key (tab, left, pageup) or a chord stays the composer's; the list
  // reads characters alone.
  const char = key === 'space' ? ' ' : key
  if ([...char].length !== 1 || mods.ctrl || mods.meta) return { list, isPassed: true }
  return narrowed(list.query + char)
}

/** An open list over a fresh read of the prompts: the cursor stays on its prompt. */
export function refreshed(list: List, prompts: readonly Prompt[]): List {
  const id = matching(list.prompts, list.query)[list.cursor]?.id
  const shown = matching(prompts, list.query)
  const at = shown.findIndex(p => p.id === id)
  return { prompts, query: list.query, cursor: at === -1 ? shown.length - 1 : at }
}
