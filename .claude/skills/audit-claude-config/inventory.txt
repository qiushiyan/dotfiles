## Probe diff (CLI 2.1.341)

- **tools**: ours 55, stock 74
  - removed by our settings: CronCreate, CronDelete, CronList, DesignSync, EnterWorktree, ListAgents, NotebookEdit, PushNotification, RemoteTrigger, ReportFindings, SendMessage, Workflow, mcp__claude_ai_Claude_Docs__batch, mcp__claude_ai_Claude_Docs__create, mcp__claude_ai_Claude_Docs__delete, mcp__claude_ai_Claude_Docs__export, mcp__claude_ai_Claude_Docs__guide, mcp__claude_ai_Claude_Docs__query, mcp__claude_ai_Claude_Docs__read, mcp__claude_ai_Claude_Docs__update
  - added by our setup: LSP
- **mcp_servers**: ours 1, stock 2
  - removed by our settings: claudeai
- **plugins**: ours 11, stock 5
  - added by our setup: cc-plugin-easel@builtin, jump@inline, quota@inline, swift-lsp@claude-plugins-official, themes@inline, worktree@inline
- **agents**: ours 6, stock 6
- **skills**: ours 50, stock 22
  - removed by our settings: batch, claude-api, claude-approvals, code-review, debug, deep-research, design, design-sync, fewer-permission-prompts, loop, run, run-skill-generator, schedule, simplify, slides, update-config, verify, whiteboard, workflow-authoring
  - added by our setup: agent-browser, check-memory, claude-accounts, clean-worktrees, codebase-design, consult, delegate, distill-docs, distill-handoffs, domain-modeling, drive-session, emil-design, exa, find-docs, free-disk-space, gh, go-cli, grill-with-docs, grilling, handoff, improve-codebase-architecture, improve-tool, obelisk, prompt-engineering, prototype, read-email, refactoring, resolving-merge-conflicts, review, revise-prompt, rex, show-me, slack, socratic-tutor, spike, strategic-review, tailwind-best-practices, teach, test-audit, thermo-nuclear-code-quality-review, update-docs, vitest, wiki, write-email, write-prompt, write-spec, writing-for-agents
- **slash_commands**: ours 89, stock 60
  - removed by our settings: artifact-capabilities, batch, claude-api, claude-approvals, code-review, debug, deep-research, design, design-sync, fewer-permission-prompts, loop, run, run-skill-generator, schedule, simplify, slides, update-config, verify, whiteboard, workflow-authoring
  - added by our setup: agent-browser, check-memory, claude-accounts, clean-worktrees, codebase-design, consult, delegate, distill-docs, distill-handoffs, domain-modeling, drive-session, emil-design, exa, find-docs, free-disk-space, gh, go-cli, grill-with-docs, grilling, handoff, improve-codebase-architecture, improve-tool, obelisk, prompt-engineering, prototype, quota, read-email, refactoring, resolving-merge-conflicts, review, revise-prompt, rex, show-me, slack, socratic-tutor, spike, strategic-review, tailwind-best-practices, teach, test-audit, thermo-nuclear-code-quality-review, update-docs, vitest, wiki, write-email, write-prompt, write-spec, writing-for-agents, wt

## Interactive session 34a9b229-d5fe-47c0-a52a-7326977677b8

- **Tool definitions sent every request:** 11 tools, 60,012 chars
  - Artifact: 39,079
  - Agent: 4,939
  - ScheduleWakeup: 4,778
  - Bash: 3,784
  - Read: 2,006
  - Skill: 1,877
  - ToolSearch: 1,506
  - Edit: 1,037
  - Write: 694
  - DeferredToolPlaceholder: 214
  - advisor: 98
- **Deferred tools** (one name each until loaded): ArtifactComments, ArtifactData, ExitWorktree, LSP, McpTaskCheck, Monitor, TaskStop, WebSearch
- **Agent types:** claude-code-guide, Explore, general-purpose, statusline-setup, web-fetch (4,155 chars)
- **Skill listing:** 20 model-visible skills, 4,807 chars: agent-browser, codebase-design, consult, emil-design, exa, find-docs, gh, obelisk, read-email, resolving-merge-conflicts, review, revise-prompt, rex, slack, update-docs, wiki, write-prompt, artifact-design, artifact-diagramming, plugin-authoring
- **Instruction files:** context7.md 253, snippets.md 308, worktrees.md 175, docs.md 817, scoping.md 1,285, stops.md 382
