# AI Environment Adapters

MyAISetup separates the shared workflow (`AGENTS.md`) and stack conventions (`.ai/setup/stack.md`) from environment-specific orchestration files. Users may select one or more environments during setup, or re-run the skill later to add another environment.

---

## 1. Antigravity Orchestrator (`GEMINI.md`)

- **Target file**: `GEMINI.md` at the project root (source template: [GEMINI.md](../resources/adapters/antigravity/GEMINI.md)).
- **How Orchestrator works**:
  - Antigravity's **Orchestrator** model option runs planning, execution handoff, and progress review inside a single conversation.
  - Recommended account-level model pairing (configured by the user in Antigravity **Settings → Models → Orchestrator Settings**):
    - **Planner / System Analyst**: **Gemini 4 Neon**
    - **Executor / Senior Developer & QA pass**: **Gemini 4 Hydrogen**
  - Project files describe this role split; they never modify or store account-level model settings or credentials.
- **Critical anti-conflict rule**:
  - Do **not** generate `.agents/agents/system-analyst.md`, `.agents/agents/senior-developer.md`, or `.agents/agents/senior-qa.md`.
  - Creating duplicate subagent files conflicts with Orchestrator's built-in Neon → Hydrogen handoff and wastes tokens.
  - Subagents (`invoke_subagent`) in Antigravity Orchestrator should be reserved strictly for genuinely independent, parallel read-only research or isolated review.
- **Persistent artifact lifecycle preserved**: Adopting Neon/Hydrogen Orchestrator eliminates only competing `.agents/agents/*` subagents—it preserves the full persistent artifact lifecycle (`AI/<project>/decisions/`, `AI/<project>/features/active/<feature>/`, `AI/<project>/features/completed/<feature>/` when MDVault is selected, or `.ai/...` when Local memory is selected).
- **Context budget**:
  - Antigravity loads `AGENTS.md` and `GEMINI.md` as always-on directory rules with limits of **24 KB per file** and **20,000 tokens** combined across all always-on rules.
  - Keep both `AGENTS.md` and `GEMINI.md` compact so they fit comfortably alongside any existing tool-generated blocks in `AGENTS.md` (such as framework guideline blocks).
- **Fallback**:
  - If Orchestrator is unavailable on the user's account, the active model follows `AGENTS.md` manually without claiming the Neon/Hydrogen handoff is active.

---

## 2. Claude Code (`.claude/`)

- **Target files**:
  - `.claude/CLAUDE.md` (source: [CLAUDE.md](../resources/adapters/claude/CLAUDE.md))
  - `.claude/agents/system-analyst.md` (source: [system-analyst.md](../resources/adapters/claude/agents/system-analyst.md))
  - `.claude/agents/senior-developer.md` (source: [senior-developer.md](../resources/adapters/claude/agents/senior-developer.md))
  - `.claude/agents/senior-qa.md` (source: [senior-qa.md](../resources/adapters/claude/agents/senior-qa.md))
- **Why `.claude/CLAUDE.md` imports `@../AGENTS.md`**:
  - Claude Code loads `CLAUDE.md` files automatically, not `AGENTS.md`. Importing `@../AGENTS.md` ensures the main session loads the shared workflow and any tool-specific blocks stored in `AGENTS.md`.
- **Mandatory delegation & role split**:
  - Level 2+: the main session acts strictly as orchestrator and delegates via `Agent(subagent_type=...)` without passing a `model` override.
  - `system-analyst` (`model: opus`): read-only tools (`Read, Grep, Glob, WebFetch, WebSearch, Skill` plus optional detected MCP tools). Produces `requirements.md`, `plan.md`, and ADRs via `<!-- path: ... -->`.
  - `senior-developer` (`model: sonnet`): omits `tools:` in frontmatter so it inherits full tool access. Implements approved plans and records `implementation.md`.
  - `senior-qa` (`model: sonnet`): read-only + shell (`Read, Grep, Glob, Bash, Skill` plus optional detected MCP tools). Runs scoped verification and returns `qa-report.md` via `<!-- path: ... -->`.
- **Optional stack MCP tools**:
  - `{{OPTIONAL_ANALYST_MCP_TOOLS}}` and `{{OPTIONAL_QA_MCP_TOOLS}}` default to empty string `""`.
  - Only append verified MCP tool names (for example, `, mcp__laravel-boost__search-docs, ...` if `.mcp.json` or the stack actually configures `laravel-boost`) when detected and confirmed for the target project. Never guess MCP tool names.
- **Root `CLAUDE.md` preservation**:
  - Never overwrite or delete an existing root `CLAUDE.md`; it remains available for project-specific product/architecture notes.

---

## 3. Custom / Other AI Environment (`.ai/setup/ai-environment.md`)

- **Target file**: `.ai/setup/ai-environment.md` (source: [ai-environment.md](../resources/adapters/custom/ai-environment.md)).
- **Captured settings**:
  - Environment name (`{{AI_ENV_NAME}}`)
  - Planner / System Analyst model or role (`{{PLANNER_ROLE}}`)
  - Executor / Senior Developer & QA model or role (`{{EXECUTOR_ROLE}}`)
  - Selected memory adapter rules (`{{MEMORY_ADAPTER_RULES}}`)
- **Preservation rule**:
  - Do not delete existing `GEMINI.md` or `.claude/` files if the user selects Custom mode; preserve them and note in the final summary that the user should review them manually if switching away from those environments.

---

## 4. Multi-Environment Projects

- Projects frequently use more than one AI tool (for example, **Antigravity Orchestrator** AND **Claude Code** together).
- Both adapters read from the shared `AGENTS.md`, `.ai/setup/stack.md`, `.ai/README.md`, and `.ai/templates/`.
- When both are installed, list both in `.ai/README.md` (`{{INSTALLED_ADAPTERS_SUMMARY}}`) and maintain consistency across reruns.
