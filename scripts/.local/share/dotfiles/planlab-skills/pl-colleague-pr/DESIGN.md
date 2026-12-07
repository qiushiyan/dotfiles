# pl-colleague-pr: what it is for and why it is shaped so

## What it is for

Colleagues who cannot merge, mostly the customer delivery team (Thomas above all), send me small
PRs over Slack: "can you review and merge this?". None of them needs my attention. I want an agent
to review each for correctness and codebase design, push its fixes and improvements to the
colleague's branch, approve it as me, merge it, release it (Taodesk or the app), and reply in the
thread or DM that the change is live. The one exception is rare: a PR that settles something for
customers the colleague may not have meant. Then the agent asks me, in words I can forward, and I
decide whether it needs a real discussion or just "hey, is this intentional?" to the colleague.

## Why it is shaped so

- **A skill, not a snippet.** My request comes in many shapes: a PR link, a Slack link, "check
  Thomas's latest DM and code review his PR", or the arguments of an onboarding skill. A
  model-invoked description catches all of them; a snippet fires only when I type its key.
- **Mine, not the team's.** Approving and replying in my name is my rule. It sits beside
  `pl-closeout` and the overlay links it into my sessions only.
- **The request is the approval.** Before this skill, every stop came from a rule that is right
  elsewhere: `pl-land` merges only on my word, approving in my name is a sign-off, a reply to a
  person is a draft I send, and docs waited for my own pass (the docs rule of the time; it now asks
  for the pass before a merge). One statement at the top carries my approval past all of them for
  this job; `pl-land` and `pl-pr-pickup` already accept an engineer's standing rules as approval.
- **Findings are changes, not comments.** The colleague works through an agent of their own and
  cannot act on code review, so the agent makes every change itself.
- **Design choices are defaults.** I took the agent's recommendation on every design question my
  sessions asked about these PRs.
- **The stop is about customers.** I judged that none of the recorded PRs needed me, including one
  where the agent reversed a choice the author's spec made (an agent's assignment sending the new
  staff owner no push). So a choice that reaches only staff, or is easy to change after it ships, is
  a default the reply tells the colleague about. What stops is a change customers would feel or one
  to their existing data, that nothing shows the colleague chose.
- **Questions come to me only.** I decide whether to forward one; in one session the agent
  proposed sending its question straight to another engineer, and I had it recorded instead.
- **Release belongs to `pl-closeout`.** This skill adds only that the reply is sent, not held.

## Its neighbours

The team's own route for the same hand-off is `pl-pr-handoff` (the colleague's agent) and
`pl-pr-pickup` (the engineer's agent). Its pickup list does not name me, so its fallback tells the
colleague to DM me, and most of these PRs arrive without its label. Should labelled hand-offs
become the norm, this skill's steps are my standard for `pl-pr-pickup`, and joining the pickup list
means running a watcher that picks them up.
