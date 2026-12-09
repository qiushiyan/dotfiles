# Steering the Next Change

What a change leaves for the next cold session to copy. Builds on [deep-modules.md](deep-modules.md) and [composition.md](composition.md).

The **next author** starts from a one-line prompt and none of your context. It searches for a name, reads long files in windows, writes the better shape when it can see one and the nearest when it cannot tell, takes the shortest path that compiles, and stops at green. Unloaded docs do nothing, and early prose decays across compactions; what survives is code shape, types, and checks.

**Root test — visible obligations:** can a cold session see every participant, shared rule, and legal state transition in the types and entry seam — without hunting across leaves, flag bags, ambient reads, or unlinked parallel switches? Messy code with visible seams stays traceable; tidy code where obligations hide inside leaves, booleans, or separate switches lets the next session miss them silently.

Ask of any design or diff: *what will the next change look like if written by copying this one, and what can it skip while staying green?*

## Earned steering

Apply where a change sets a **repeating shape**: an extensible kind, entry point, migration, second way beside an old one, or a fault that recurred or spanned sites. Repetition earns the mechanism — live members, multiple authors, or recurrence. Reshape a shared type only when growth pays for every producer touched. **For a one-off, leave code direct:** machinery where nothing repeats is *speculative generality*.

```ts
// avoid: registry for one exporter
export const EXPORTERS = [defineExporter({ name: 'csv', run: exportCsv })] as const

// prefer: direct function until a second exists
export function exportCsv(rows: Row[]): string { /* … */ }
```

## The bar

Each principle converts into a deterministic check rather than a rule to remember.

- **Explicit entry, explicit state, no ambient reads.** Keep an orchestration entry short enough to read whole, importing participants directly. Parse untrusted input once (*parse, don't validate*) and settle mode, host, clock, or capability once at the edge; work branches stay in the owning module. Replace flag state with named states and one transition owner, one tag per independent dimension.
- **One way — easier to call than to copy.** Two live shapes mean later changes copy either (*lava layer*). Finish migrations and delete the old way — with a check counting old sites so sessions finish — or refuse new uses first. Scoping a shared fix to one caller forks the owner; change the owner, or say why callers differ. Export the owner cleanly so calling beats copying.
- **One declaration per fact, read by consumers.** Lists, registries, rules, and safety flags derive from one typed value read directly by consumers. A label is only true of the code reading it: one nothing reads can say anything. For look-alike code, ask: *would these change together for the same reason?* Shared facts get one home; look-alikes that evolve independently stay local.
- **The wrong version does not compile.** Prefer required fields, required arguments, closed unions, and exhaustive `satisfies Record<Kind, …>` maps over optional knobs or silent `default:` branches.
- **A small door, and nothing else to import.** The shortcut that compiles becomes the interface. Keep unsafe internals and raw registries unexported; across packages, `package.json` `exports` is the door. File by what changes together, block catch-all folders (`utils/`, `helpers.ts`), avoid nested `index.ts` barrels, and use specific domain names.
- **Actionable failures in the author's loop.** A guard steers only when the author meets it (type-check, test, or commit hook) and names what is wrong, the file to edit, and how to tell which fix is right when two turn green.

## What it looks like

**Explicit participants and states:**

```ts
// avoid: legal states implied by whichever flags happen to be set
type Run = { started: boolean; done: boolean; error?: string; cancelled?: boolean }

// prefer: entry names every stage; run is in one named state
const STAGES = [parse, redact, deliver] as const
type Run =
  | { state: 'queued' }
  | { state: 'running'; startedAt: Date }
  | { state: 'failed'; error: string }
  | { state: 'done' }
```

**Explicit entry, decide once:**

```ts
// avoid: flag travels down; each layer re-decides
function run(input: Input, opts: { isBatch?: boolean }) { return stage(input, opts) }
function stage(input: Input, opts: { isBatch?: boolean }) { if (opts.isBatch) { /* … */ } }

// prefer: short entry settles decisions once
export async function run(request: Request) {
  const input = parseRunInput(request)      // untrusted → typed, once
  const plan = resolvePlan(input)           // host, capability, policy settled once
  return present(await execute(plan), plan.surface)
}
```

**One declaration per fact, behind a small door:**

```ts
// avoid: adding a tool means updating every table spelling its name
export const TOOL_NAMES = ['search', 'export'] as const         // tools/names.ts
const HANDLERS = { search: runSearch, export: runExport }       // tools/dispatch.ts
const MUTATING = new Set(['export'])                            // auth/permissions.ts

// prefer: one typed declaration; raw list stays private behind the door
type ToolDef<N extends string> =
  | { name: N; mutates: false; run: (ctx: ReadCtx) => void }
  | { name: N; mutates: true; run: (ctx: WriteCtx) => void }
const defineTool = <const N extends string>(tool: ToolDef<N>) => tool
const exportTool = defineTool({ name: 'export', mutates: true, run: runExport })
const TOOLS = [searchTool, exportTool] as const                 // unexported
export type ToolKind = (typeof TOOLS)[number]['name']
export function dispatchTool(name: ToolKind, ctx: ToolContext) { /* checks auth, passes ReadCtx/WriteCtx */ }
```

**The wrong version does not compile:**

```ts
// avoid: new kind falls through silently
function maxRetries(kind: string): number { return kind === 'export' ? 0 : 3 }

// prefer: new tool fails compilation until decided (consumer-owned policy)
const MAX_RETRIES = { search: 3, export: 0 } satisfies Record<ToolKind, number>
```

**Small door, names as addresses:**

```ts
// avoid: internal exported via barrel + alias; generic name
import { encode as encodeUrl } from '@/view-state'
history.replaceState(null, '', `?${encodeUrl(state)}`)
function process(data: Data) { /* … */ }

// prefer: internal stays private; specific domain name
function encode(state: ViewState): string { /* … */ }
export function writeViewState(state: ViewState) { history.replaceState(null, '', `?${encode(state)}`) }
function applyInvoiceLineDiscount(line: InvoiceLine) { /* … */ }
```

**A failure names the fix:**

```text
avoid   expected 41 to equal 42
prefer  tools/risk.ts is not in TOOLS (tools/registry.ts).
        Add it to TOOLS, or delete tools/risk.ts if removed.
```

## Which mechanism (by when it fires)

Take the earliest rung the fact allows; a lower fix states why an earlier rung could not hold it.

1. **Shape and visible seams.** One way, one declaration, short entry, domain folder, small door — the right edit is shortest before any check runs.
2. **Type.** Fails the package type-check the author runs.
3. **Automated check (commit hook, lint, or test).** Custom lint rules, commit hooks, directory/registration guards, contract suites, and migration counters catch what types miss, survive compaction, and name the fix beside an exemplar. Prefer commit- or check-time gates over mid-edit hooks, which fire on transient states and add noise mid-implementation.
4. **Prose (last resort).** Prose is backed by a check, a dated decision record, or on the definition it describes. On conventions, a loaded instruction file can override unanimous code, so an instruction file should say the code wins where the two disagree; delete prose once an earlier rung replaces it. Unloaded docs do nothing.

Two asymmetries weigh more when agents write code. **One odd file is a template:** a workaround or legacy shape spreads into sibling changes. **Typing is free:** long names, required fields, and exhaustive maps cost nothing, so brevity is no reason to leave a step to memory.

## Checking it

- **Walk the next change.** Name the next instance (tool, route, key, caller) and trace a cold session through search hits, imports, what it copies, and what fails on omission. An unforced step on a growing kind is the finding.
- **Take the wrong path.** Relabel a tag, cast it, skip registration, import an internal, leave one legacy site. A guard that passes was checking its own declaration.
- **Check earned steering.** Cite what shows the kind growing; without it, ask for direct code.
- **Read real sessions before reshaping.** Check recent session logs or run a cold probe: reshape where sessions searched twice, copied a legacy shape, wrote a copy, or found a required file late.

---

> _Lesson · codebase-design. Reorganized 2026-12 from v1 (2026-11; Planlab `docs/loopy/changeability/README.md`, `lenses.md` lens 9; Lauren Tan's pstack `skills/correct`). Empirical basis: `claude/.claude/skills/codebase-design/EVIDENCE.md`._
