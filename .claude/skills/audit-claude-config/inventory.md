## Probe diff (CLI 2.1.341)

- **tools**: ours 55, stock 74
  - removed by our settings: CronCreate, CronDelete, CronList, DesignSync, EnterWorktree, ListAgents, NotebookEdit, PushNotification, RemoteTrigger, ReportFindings, SendMessage, Workflow, mcp__claude_ai_Claude_Docs__batch, mcp__claude_ai_Claude_Docs__create, mcp__claude_ai_Claude_Docs__delete, mcp__claude_ai_Claude_Docs__export, mcp__claude_ai_Claude_Docs__guide, mcp__claude_ai_Claude_Docs__query, mcp__claude_ai_Claude_Docs__read, mcp__claude_ai_Claude_Docs__update
  - added by our setup: LSP
- **mcp_servers**: ours 1, stock 2
  - removed by our settings: claudeai
- **plugins**: ours 10, stock 5
  - added by our setup: jump@inline, quota@inline, swift-lsp@claude-plugins-official, themes@inline, worktree@inline
- **agents**: ours 6, stock 6
- **skills**: ours 50, stock 22
  - removed by our settings: batch, claude-api, claude-approvals, code-review, debug, deep-research, design, design-sync, fewer-permission-prompts, loop, run, run-skill-generator, schedule, simplify, slides, update-config, verify, whiteboard, workflow-authoring
  - added by our setup: agent-browser, check-memory, claude-accounts, clean-worktrees, codebase-design, consult, delegate, distill-docs, distill-handoffs, domain-modeling, drive-session, emil-design, exa, find-docs, free-disk-space, gh, go-cli, grill-with-docs, grilling, handoff, improve-codebase-architecture, improve-tool, obelisk, prompt-engineering, prototype, read-email, refactoring, resolving-merge-conflicts, review, revise-prompt, rex, show-me, slack, socratic-tutor, spike, strategic-review, tailwind-best-practices, teach, test-audit, thermo-nuclear-code-quality-review, update-docs, vitest, wiki, write-email, write-prompt, write-spec, writing-for-agents
- **slash_commands**: ours 89, stock 60
  - removed by our settings: artifact-capabilities, batch, claude-api, claude-approvals, code-review, debug, deep-research, design, design-sync, fewer-permission-prompts, loop, run, run-skill-generator, schedule, simplify, slides, update-config, verify, whiteboard, workflow-authoring
  - added by our setup: agent-browser, check-memory, claude-accounts, clean-worktrees, codebase-design, consult, delegate, distill-docs, distill-handoffs, domain-modeling, drive-session, emil-design, exa, find-docs, free-disk-space, gh, go-cli, grill-with-docs, grilling, handoff, improve-codebase-architecture, improve-tool, obelisk, prompt-engineering, prototype, quota, read-email, refactoring, resolving-merge-conflicts, review, revise-prompt, rex, show-me, slack, socratic-tutor, spike, strategic-review, tailwind-best-practices, teach, test-audit, thermo-nuclear-code-quality-review, update-docs, vitest, wiki, write-email, write-prompt, write-spec, writing-for-agents, wt

## Interactive session 8ac18888-c434-4794-ae1a-2d02164b7f44

- **Tool definitions sent every request:** 17 tools, 39,790 chars
  - mcp__claude-artifacts__publish_files: 5,291
  - Agent: 4,939
  - ScheduleWakeup: 4,778
  - mcp__claude-artifacts__publish_version: 4,046
  - Bash: 3,784
  - mcp__claude-artifacts__edit_version: 3,553
  - mcp__claude-artifacts__read_artifact: 2,042
  - Read: 2,006
  - mcp__claude-artifacts__list_artifacts: 1,887
  - Skill: 1,877
  - ToolSearch: 1,506
  - mcp__claude-artifacts__guide: 1,320
  - Edit: 1,037
  - mcp__claude-artifacts__get_artifact: 718
  - Write: 694
  - DeferredToolPlaceholder: 214
  - advisor: 98
- **Deferred tools** (one name each until loaded): EndConversation, ExitWorktree, LSP, McpTaskCheck, Monitor, SendToProject, SendToProjectContext, TaskStop, WebSearch, mcp__claude-artifacts__copy_asset, mcp__claude-artifacts__copy_file, mcp__claude-artifacts__create_from_type, mcp__claude-artifacts__db_get, mcp__claude-artifacts__db_list, mcp__claude-artifacts__db_profiles, mcp__claude-artifacts__db_query, mcp__claude-artifacts__db_rules_get, mcp__claude-artifacts__db_str_replace, mcp__claude-artifacts__db_usage, mcp__claude-artifacts__db_whoami, mcp__claude-artifacts__db_write, mcp__claude-artifacts__declare_capabilities, mcp__claude-artifacts__delete_artifact, mcp__claude-artifacts__delete_asset, mcp__claude-artifacts__describe_capabilities, mcp__claude-artifacts__describe_type, mcp__claude-artifacts__list_assets, mcp__claude-artifacts__list_files, mcp__claude-artifacts__list_types, mcp__claude-artifacts__pin_artifact, mcp__claude-artifacts__read_all_comments, mcp__claude-artifacts__read_asset, mcp__claude-artifacts__read_comments, mcp__claude-artifacts__read_declaration, mcp__claude-artifacts__read_file, mcp__claude-artifacts__read_shared_artifact, mcp__claude-artifacts__reply_comment, mcp__claude-artifacts__reply_shared_comment, mcp__claude-artifacts__resolve_comment, mcp__claude-artifacts__unpin_artifact, mcp__claude-artifacts__unwatch, mcp__claude-artifacts__upload_asset, mcp__claude-artifacts__watch, mcp__easel__chart, mcp__plugin_claude-platform_docs__get_api_endpoint, mcp__plugin_claude-platform_docs__get_doc, mcp__plugin_claude-platform_docs__get_navigation, mcp__plugin_claude-platform_docs__search_docs
- **MCP server instructions:** claude-artifacts 3,392, easel 80, plugin:claude-platform:docs 796
- **Agent types:** claude, claude-code-guide, Explore, general-purpose, statusline-setup, web-fetch (4,291 chars)
- **Skill listing:** 18 model-visible skills, 4,403 chars: agent-browser, codebase-design, consult, emil-design, exa, find-docs, gh, obelisk, read-email, resolving-merge-conflicts, review, revise-prompt, rex, slack, update-docs, wiki, write-prompt, plugin-authoring
- **Instruction files:** context7.md 253, snippets.md 308, worktrees.md 175, docs.md 817, scoping.md 1,285, stops.md 382, CLAUDE.md 5,137
