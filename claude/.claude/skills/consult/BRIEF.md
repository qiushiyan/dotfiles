# Brief a colleague in the same checkout

Your colleague can inspect the project and normally starts with its local
instructions. They lack your conversation. Give them what they need to
notice something you missed. Skip the project introduction and repeated
rules. Point to any indispensable guidance they might lack, especially
when work spans checkouts.

Open with two things, in the user's language.

- **Goal.** Put someone in the situation that prompted the work. What
  should they be able to do, and how would they know it worked?
- **Question.** Which decision should this answer improve? When the user
  proposes a mechanism, recover what prompted it. Leave the reader room to
  find a better problem, measure or solution.

Choose the rest for this task. A small change may need only the range and
a concrete example. A diagnosis may need a reproduction, timeline and
several conflicting measurements.

Carry over facts the code can't establish. Distinguish outside requirements
and their sources from preferences and your own conclusions. Keep the
consequence you are unsure of even when withholding your explanation.
Include who else might pay, what is unknown and any check already run
that bears on the decision. Give paths to useful evidence and say what
the reader may run. When your case relies on a measurement you made, use
[DATA-BLOCK.md](DATA-BLOCK.md).

For an independent answer, withhold proposed causes, discarded options
and anyone's preferred implementation, including the owner's when still
open. Leave the implementation report out even when someone else wrote
it. Check the title and reading list too.
Keep the observations and real commitments behind them. A proposal sent
later in the same message is already visible.

For criticism of a proposal, identify it as such. A pointer and the
decision it makes usually suffice. State the doubt that matters without
suggesting its answer.

Ask only for work this decision needs. [VOICE.md](VOICE.md) carries the
reader's standing instructions.

## Delivery

Collect the absolute job path Envoy printed. A refusal before launch leaves
no new job to collect by name. For a partial result, use the completed
answers and follow Envoy's recovery instructions for the missing members.

If Envoy refuses new or changed standing instructions on resume, omit
`--instructions-file` and start each brief with “Read
`~/.agents/skills/consult/VOICE.md` first.” A resumed reader keeps its
original instructions. Use a fresh reader if those conflict with the work.
