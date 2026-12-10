// The prompt jump list holds only the person's prompts, filters by every word, and its keys walk, narrow and close it.
// covers: claude/.claude/mods/jump/*
import { describe, expect, test } from 'claude-code/testing'

import { label, matching, opened, press, promptsFrom, readAttachments, refreshed, windowStart } from '../hooks/prompts'

const user = (uuid: string, text: string, extra: object = {}) => ({ role: 'user', text, uuid, ...extra })

describe('prompts', () => {
  test("the list holds the person's prompts, oldest first, and nothing the engine wrote as a user message", () => {
    const messages = [
      user('a', 'first question'),
      { role: 'assistant', text: 'an answer', uuid: 'b' },
      user('c', '', { toolResults: [{}] }),
      user('d', '<task-notification>\n<task-id>x</task-id>'),
      user('e', '<command-name>/copy</command-name>'),
      user('f', '<local-command-stdout>Copied</local-command-stdout>'),
      user('g', '\n\n<pasted_content id="1">\nPush the PR\n</pasted_content id="1">'),
      user('h', 'a peer said hi'),
      user('k', '[Request interrupted by user for tool use]'),
      user('i', 'second question\nwith more lines'),
    ]
    const origins = new Map([['h', 'peer'], ['i', 'composer']])
    expect(promptsFrom(messages, origins)).toEqual([
      { id: 'a', label: 'first question' },
      { id: 'g', label: '[paste] Push the PR' },
      { id: 'i', label: 'second question' },
    ])
  })

  test('a prompt sent mid-turn lands after the row its attachment chain reaches; a notification or an unreached one does not', () => {
    const row = (uuid: string, parent: string, attachment: object, extra: object = {}) =>
      JSON.stringify({ parentUuid: parent, attachment, type: 'attachment', uuid, ...extra })
    const lines = [
      row('r1', 't1', { type: 'deferred_tools_record' }),
      row('q1', 'r1', { type: 'queued_command', prompt: 'be aggressive', commandMode: 'prompt', origin: { kind: 'human' } }),
      row('q2', 't1', { type: 'queued_command', prompt: '<task-notification>x', commandMode: 'task-notification', origin: { kind: 'task-notification' } }),
      row('q3', 'gone', { type: 'queued_command', prompt: 'before a compaction', commandMode: 'prompt', origin: { kind: 'human' } }),
      row('q4', 't1', { type: 'queued_command', prompt: 'a subagent\'s', commandMode: 'prompt' }, { isSidechain: true }),
      JSON.stringify({ type: 'user', uuid: 'u9', message: { content: 'says "type":"attachment"' } }),
      '{"type":"attachment", cut',
    ].join('\n')
    const attachments = { parents: new Map<string, string>(), queued: [] }
    readAttachments(lines, attachments)
    const messages = [
      user('a', 'first question'),
      { role: 'assistant', text: '', uuid: 'b' },
      user('t1', '', { toolResults: [{}] }),
      { role: 'assistant', text: 'done', uuid: 'c' },
      user('d', 'next question'),
    ]
    expect(promptsFrom(messages, new Map(), attachments)).toEqual([
      { id: 'a', label: 'first question' },
      { id: 'q1', label: 'be aggressive' },
      { id: 'd', label: 'next question' },
    ])
  })

  test('a prompt reads as its own first line; a paste alone, as the paste', () => {
    expect(label('stop lane 1 now\n\n<pasted_content id="1">\nlong text\n</pasted_content id="1">')).toBe('stop lane 1 now')
    expect(label('<pasted_content id="1">\n\n  First   questions:\n1. who\n</pasted_content id="1">')).toBe('[paste] First questions:')
  })

  test('a query keeps the prompts holding every word, in any order and case', () => {
    const prompts = [
      { id: '1', label: 'Fix the lane timeout' },
      { id: '2', label: 'lane colors' },
      { id: '3', label: 'unrelated' },
    ]
    expect(matching(prompts, 'TIMEOUT lane').map(p => p.id)).toEqual(['1'])
    expect(matching(prompts, '  ').map(p => p.id)).toEqual(['1', '2', '3'])
  })

  test('the window keeps the cursor in view and never runs past either end', () => {
    expect(windowStart(11, 12, 8)).toBe(4)
    expect(windowStart(0, 12, 8)).toBe(0)
    expect(windowStart(6, 12, 8)).toBe(2)
    expect(windowStart(2, 3, 8)).toBe(0)
  })
})

describe('the keys of an open list', () => {
  const prompts = [
    { id: 'a', label: 'lane one' },
    { id: 'b', label: 'colors' },
    { id: 'c', label: 'lane two' },
    { id: 'd', label: 'last' },
  ]

  test('it opens on the newest prompt; ↑ and ↓ walk and stop at the ends', () => {
    const start = opened(prompts)
    expect(start.reveal).toBe('d')
    const up = press(start.list!, 'up')
    expect([up.list?.cursor, up.reveal]).toEqual([2, 'c'])
    const down = press(start.list!, 'down')
    expect([down.list?.cursor, down.reveal]).toEqual([3, 'd'])
    expect(press({ prompts, query: '', cursor: 0 }, 'up').reveal).toBe('a')
  })

  test('typing narrows to the newest match, backspace widens again', () => {
    let list = opened(prompts).list!
    for (const key of ['l', 'a', 'n', 'e', 'space', 't']) list = press(list, key).list!
    expect([list.query, list.cursor]).toEqual(['lane t', 0])
    const wider = press(list, 'backspace')
    expect([wider.list?.query, wider.list?.cursor, wider.reveal]).toEqual(['lane ', 1, 'c'])
    const none = press({ prompts, query: 'lane', cursor: 1 }, 'x')
    expect([none.list?.query, none.reveal]).toEqual(['lanex', undefined])
  })

  test('enter closes where it is, escape closes to the bottom, anything else is the composer\'s', () => {
    const list = opened(prompts).list!
    expect(press(list, 'return')).toEqual({})
    expect(press(list, 'escape')).toEqual({ isBottom: true })
    expect(press(list, 'tab').isPassed).toBe(true)
    expect(press(list, 'v', { ctrl: true }).isPassed).toBe(true)
  })
})

test('a fresh read keeps the cursor on its prompt, or puts it on the newest when that prompt is gone', () => {
  const before = { prompts: [{ id: 'a', label: 'lane one' }, { id: 'b', label: 'lane two' }], query: 'lane', cursor: 0 }
  const after = [{ id: 'a', label: 'lane one' }, { id: 'x', label: 'other' }, { id: 'b', label: 'lane two' }, { id: 'c', label: 'lane three' }]
  expect(refreshed(before, after)).toEqual({ prompts: after, query: 'lane', cursor: 0 })
  expect(refreshed({ ...before, cursor: 1 }, after.slice(2)).cursor).toBe(0)
  expect(refreshed(before, after.slice(1)).cursor).toBe(1)
})

test('closed, the band is left to the rest', async ($, on) => {
  on('ui.render', (_, e) => ({ type: 'Text', props: {}, children: [`engine ${e.component}`] }) as never)
  const ui = await $.ui.mount({
    plugin: 'jump',
    surface: 'terminal',
    component: 'AbovePrompt',
    props: { hasSurvey: false, isCollapsed: false, isWorking: false, maxRows: 10, bodyColumns: 80, scroll: { offset: 0, bodyRows: 10 } },
  } as never)
  expect(await ui.find({ type: 'Text', text: /prompts/ })).toBeUndefined()
  await ui.unmount()
})
