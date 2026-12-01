---
name: prompt-engineering
description: House rules for model-facing text.
disable-model-invocation: true
requires:
  - user:writing-for-agents/SKILL-MECHANICS.md
  - lessons:agent-tooling/usage-lessons.md
---

# House rules for model-facing text

These rules govern text a model reads: prompts, skills, `CLAUDE.md`, briefs, snippets, and tool text. Reviewers judge here with `## The pass`. Without a procedure, follow [`write-prompt`](../write-prompt/SKILL.md) for new text or [`revise-prompt`](../revise-prompt/SKILL.md) to revise existing text (you have read these rules).

Also read what your surface needs:

- **Skill, `CLAUDE.md`, or multi-step agent:** [AGENT-DOCS.md](AGENT-DOCS.md).
- **Tool, or prompt around large material:** [TOOLS.md](TOOLS.md), and `~/.config/lessons/agent-tooling/usage-lessons.md` where it exists for CLI or tool instructions.
- **A product's house guide,** such as planlab's `docs/loopy/prompting-guide.md`: read it too, for its users' words and runtime facts. General lessons belong here; the guide keeps its instance.
- **When the current model's behavior is the question:** its vendor's guide under `~/dotfiles/references/` where saved, else the published one.

## Philosophy and rules

The reader is a capable model with none of your context. Brief it like a senior colleague: open on what the work is for and what done looks like, in its terms, and leave the method to it.

- **Pose the task in the reader's world.** Write `"the engineer who supervises this task reads your final message"`, not `"your reply is stored as a turn_reply row"`. Keep names the reader meets in input, code, or existing tools; replace names this session coined, in added tools as well as text. A stylised world works when the right answer survives; readers acting on real systems get simplified worlds, never invented ones, since invented facts cause wrong actions.
- **Every line earns its place.** Spend words on **authority** (what it may do alone, where it stops), **facts it cannot find** (conventions, traps, reasons), and **judgment it gets wrong by default** (growing scope, reading silence as approval, stopping early). Keep only lines naming a seen failure or wrong default; a line naming neither is a no-op, however sensible. Cut known definitions, copies of `--help` or configs, and hedges (*reasonably*, *where appropriate*, *try to*). Replace mechanism tours with the fact they imply.
- **Say what to do.** State the target behavior, since bans keep the forbidden behavior in front of the reader. Keep `never` for hard boundaries (irreversible actions, safety lines, user limits), paired with the alternative: *"get a go-ahead first"* beats *"never merge on your own"*. All-caps and `MUST` over-trigger; save strong words for hard boundaries.
- **Make done checkable, and ask for the whole job.** Done is verifiable and covers everything required: *"every command whose behavior changed has its help re-read"*, not *"review the help"*. Vague bounds invite stopping early. Parsed output gets an exact contract: path, shape, and allowed values.
- **Code before prose, and a better default before a mode.** Hooks, schemas, and scripts run every time; instructions work sometimes. Prose is for judgment, so branch prompt-assembly modes in code. Let text decide from observables (such as diff size) before adding a mode, since the runs that need a mode are the ones where nobody turns it on; add one only when observables cannot settle the choice.
- **Co-locate each meaning once, where the reader acts on it.** Keep a concept's definition, rules, and caveats under one heading, since copies drift and over-weight a rule.
- **Structure what matters.** Give a rule the reader must not miss its own heading, bullet, or bold lead, since mid-paragraph rules get skimmed past.
- **Write short.** One instruction per sentence, plain words. Add a reason in a clause where a rule would otherwise be misapplied: *"a timeout is not approval."* Cut words, never grammar. Skill bodies past 1,500 words stop being briefs; in dotfiles, `skill-sync --check` fails growth.
- **Show what you want back.** Models imitate examples more than rules, so every example is an instruction. Show one when output is style-bound or a rule loses to habit; omit examples that narrow fresh judgment.
- **Ask for conclusions with evidence, not written-out reasoning.** Asking for written thinking can trigger a refusal even when requested; evidence is what people debug from.
- **Ask a judge only what its input shows.** Code joins its answer with the rest. Omit what its verdict leads to, since stated stakes skew the verdict ([worked case](case-studies/classifier-judge-questions-jev-steward.md)).

## The pass

Read each surface whole and cold, with callers and examples; for partial scope, pass that part and read the rest for contradictions. First write its task in one plain sentence as its reader meets it; an unstatable task is the first defect. Then check:

1. Does it open on the task and what done looks like?
2. Is it in the reader's world without coined names, and for judges answerable from input with no stakes?
3. Does every line name what it prevents? Replace mechanism tours with the fact they imply:

<example type="avoid">
The way this works: each worker runs in its own background session spawned over RPC, and results arrive as follow-up messages on the event bus, so don't block waiting on them. (A worker turn can take several minutes.)
</example>

<example>
A worker turn takes several minutes, so send one complete request rather than a stream of small ones, and keep working elsewhere while it runs.
</example>

4. Is every claim true at its source (a mechanism, a convention, a path), and does every pointer resolve (grep renamed names)?
5. Holding only its input, would the reader know what to do and when it is done?
6. Is each meaning stated once, co-located where the reader acts on it?

Look across surfaces for one shared cause (files opening on mechanism, or one list copied across callers), fixing or reporting the cause rather than each sentence.

A reviewer reports in its brief's format. With none given, open with each task sentence and list defects (file, line, consequence, fix), or say nothing needs changing. Mark a suspected no-op you could not settle as a doubt, not a defect.
