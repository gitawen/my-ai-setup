---
name: myaisetup
description: >-
  Use this skill when the user wants to initialize, migrate, or update a
  language-agnostic multi-agent engineering workflow in a project—configuring
  stack guidance, AI environment adapters (Antigravity Orchestrator with Neon
  and Hydrogen, Claude Code, or custom), and persistent memory (MDVault MCP or
  local .ai/ files).
---

# MyAISetup

Interactively configure or update a project's language-neutral multi-agent engineering workflow, stack guidance, AI environment adapters, and persistent memory backend.

---

## Guardrails

- **Progressive disclosure**: Read only the `./references/` and `./resources/` files needed for the user's selected stack, AI environment(s), and persistent memory backend.
- **No secrets or account settings**: Never write credentials, API keys, tokens, or account-level model config into project files.
- **No Antigravity specialist conflicts**: When configuring Antigravity Orchestrator, **never** generate `.agents/agents/system-analyst.md`, `.agents/agents/senior-developer.md`, or `.agents/agents/senior-qa.md`.
- **Safe reruns**: Always display a proposed file plan and diffs for any modified existing files, and obtain explicit confirmation before overwriting. Preserve content outside `<multi-agent-workflow>...</multi-agent-workflow>` in `AGENTS.md` (such as framework guideline blocks), preserve any existing root `CLAUDE.md`, and never delete or overwrite existing feature artifacts or ADRs.

---

## Procedure

### Step 1: Inspect Target Project

1. Confirm the target project directory (default: the current workspace root).
2. Inspect the target repository (read-only) for:
   - **Project manifests & tooling**: `composer.json`, `package.json`, `pyproject.toml`, `Cargo.toml`, `go.mod`, `Makefile`, `phpunit.xml`, `phpstan.neon*`, etc.
   - **Existing AI setup**: `AGENTS.md`, `GEMINI.md`, `CLAUDE.md`, `.claude/`, `.agents/`, `.ai/`, `.mcp.json`, `.gitignore`.
   - **Session MCP availability**: Check whether `mdvault` MCP tools (`get_kos_context`, `init_ai_project`, etc.) are available in the current session.

### Step 2: Collect Setup Choices in One Concise Round

Present pre-filled defaults discovered in Step 1 and ask the user to confirm or adjust in one pass:

1. **Stack preset**:
   - `Laravel / PHP` (uses [laravel.md](./resources/stacks/laravel.md))
   - `Custom stack` (uses [custom.md](./resources/stacks/custom.md); pre-fill and confirm stack name, language/runtime, frameworks/tools, conventions, scoped test command, full test command, lint/format command, type-check/static analysis command, and optional MCP notes)
2. **AI environment(s)** (one or multiple):
   - `Antigravity Orchestrator` — Gemini 4 Neon (planner) + Gemini 4 Hydrogen (executor & distinct QA pass) via `GEMINI.md`
   - `Claude Code` — `.claude/CLAUDE.md` + `.claude/agents/{system-analyst,senior-developer,senior-qa}.md`
   - `Custom / other AI environment` — `.ai/setup/ai-environment.md` (ask environment name, planner role/model, executor role/model)
3. **Persistent memory backend**:
   - `MDVault MCP (AI vault)` — confirm `<project>` slug (default: kebab-case target directory name)
   - `Local .ai/ files` — `.ai/features/` and `.ai/decisions/` inside the repository
4. **Artifact lifecycle & templates**:
   - Install `.ai/README.md` and `.ai/templates/*.md` (default: `yes`).

### Step 3: Load References & Render Templates

Load only the references and template resources required for the user's choices:

- Memory snippets & path rules: [memory-backends.md](./references/memory-backends.md)
- Adapter rules & context limits: [adapters.md](./references/adapters.md)
- Core workflow: [AGENTS.md](./resources/core/AGENTS.md)
- Selected stack: [laravel.md](./resources/stacks/laravel.md) or [custom.md](./resources/stacks/custom.md)
- Selected adapter(s):
  - Antigravity: [GEMINI.md](./resources/adapters/antigravity/GEMINI.md)
  - Claude Code: [CLAUDE.md](./resources/adapters/claude/CLAUDE.md), [system-analyst.md](./resources/adapters/claude/agents/system-analyst.md), [senior-developer.md](./resources/adapters/claude/agents/senior-developer.md), [senior-qa.md](./resources/adapters/claude/agents/senior-qa.md)
  - Custom: [ai-environment.md](./resources/adapters/custom/ai-environment.md)
- Artifacts (when included): [README.md](./resources/artifacts/README.md), [requirements.md](./resources/artifacts/templates/requirements.md), [plan.md](./resources/artifacts/templates/plan.md), [implementation.md](./resources/artifacts/templates/implementation.md), [qa-report.md](./resources/artifacts/templates/qa-report.md)

#### Placeholder Reference Table

Replace every `{{UPPER_SNAKE_CASE}}` placeholder cleanly (resolve `{{PROJECT_SLUG}}` inside memory snippets first):

| Placeholder | Value / Source |
|---|---|
| `{{PROJECT_SLUG}}` | Confirmed kebab-case project slug (MDVault mode only) |
| `{{MEMORY_WORKFLOW_SECTION}}` | Drop-in workflow snippet for selected backend from [memory-backends.md](./references/memory-backends.md) |
| `{{MEMORY_ADAPTER_RULES}}` | Drop-in adapter snippet for selected backend from [memory-backends.md](./references/memory-backends.md) |
| `{{ACTIVE_FEATURE_PATH}}` | `AI/<project>/features/active/<feature>/` (MDVault) or `.ai/features/active/<feature>/` (Local) |
| `{{COMPLETED_FEATURE_PATH}}` | `AI/<project>/features/completed/<feature>/` (MDVault) or `.ai/features/completed/<feature>/` (Local) |
| `{{DECISIONS_PATH}}` | `AI/<project>/decisions/` (MDVault) or `.ai/decisions/` (Local) |
| `{{ARTIFACT_STORAGE_SUMMARY}}` | Derived storage summary from [memory-backends.md](./references/memory-backends.md) |
| `{{INSTALLED_ADAPTERS_SUMMARY}}` | Comma-separated list of generated adapter files (e.g., `` `GEMINI.md`, `.claude/CLAUDE.md`, `.claude/agents/*.md` ``) |
| `{{OPTIONAL_ANALYST_MCP_TOOLS}}` | Empty `""` unless a verified stack MCP (e.g., `laravel-boost`) is detected and confirmed; format as `, mcp__<server>__<tool>...` |
| `{{OPTIONAL_QA_MCP_TOOLS}}` | Empty `""` unless a verified stack MCP is detected and confirmed; format as `, mcp__<server>__<tool>...` |
| `{{AI_ENV_NAME}}` | Custom AI environment name |
| `{{PLANNER_ROLE}}` | Custom planner / system analyst model or role label |
| `{{EXECUTOR_ROLE}}` | Custom executor / developer & QA model or role label |
| `{{STACK_NAME}}` | Custom stack display name |
| `{{LANGUAGE_RUNTIME}}` | Confirmed language and runtime details |
| `{{FRAMEWORKS_TOOLS}}` | Confirmed frameworks, build tools, or libraries (or `"None / standard library"`) |
| `{{CONVENTIONS_NOTES}}` | Bullet list of repository conventions to follow |
| `{{TEST_SCOPED_CMD}}` | Scoped test command (or `"Inspect repository scripts before running"`) |
| `{{TEST_FULL_CMD}}` | Full test suite command (or `"Inspect repository scripts before running"`) |
| `{{LINT_FORMAT_CMD}}` | Lint / formatter command (or `"Not configured"`) |
| `{{TYPECHECK_CMD}}` | Type-check / static analysis command (or `"Not configured"`) |
| `{{OPTIONAL_MCP_NOTES}}` | Configured stack MCP notes (or `"None configured."`) |

#### `AGENTS.md` Smart-Merge Rule

- **No existing `AGENTS.md`**: write the rendered [AGENTS.md](./resources/core/AGENTS.md) directly.
- **Existing `AGENTS.md` contains `<multi-agent-workflow>...</multi-agent-workflow>`**: replace **only** the `<multi-agent-workflow>...</multi-agent-workflow>` block in place, leaving all content outside that block untouched.
- **Existing `AGENTS.md` has no `<multi-agent-workflow>` tag**: prepend the rendered `<multi-agent-workflow>...</multi-agent-workflow>` block at the top above existing content (preserving existing framework or project guidelines below).

### Step 4: Preview, Confirm, and Apply

1. Show a file-by-file change table with status: `create`, `update` (include a concise diff against the current file), `unchanged`, or `preserve` (for root `CLAUDE.md`, untouched `AGENTS.md` sections, existing artifacts, or unselected adapters).
2. If any existing file will be updated, **wait for user confirmation** before overwriting it.
3. Write the approved files cleanly (UTF-8, LF line endings).
4. Execute post-write memory setup:
   - **If `MDVault MCP` was selected**:
     - If `mdvault` MCP tools are connected in the current session, offer to call `get_kos_context` and `init_ai_project` for `{{PROJECT_SLUG}}` (or call `read_note` + `update_note` with `file_hash` if the project note already exists).
     - If `mdvault` MCP is not connected, include the non-secret MCP config paths from [memory-backends.md](./references/memory-backends.md) in the report.
   - **If `Local .ai/` was selected**:
     - Create `.ai/features/active/.gitkeep`, `.ai/features/completed/.gitkeep`, and `.ai/decisions/.gitkeep` only if those directories do not yet exist; never touch existing files inside them.

### Step 5: Verify and Report

Run final checks on the target project after writing:

1. Scan all generated/updated files to verify **zero unresolved `{{...}}` placeholders** remain.
2. If Antigravity (`GEMINI.md`) was selected, verify both `AGENTS.md` and `GEMINI.md` are under Antigravity's **24 KB** per-file limit and note total size against the 20,000-token combined rules budget.
3. Inspect `.gitignore` (if present) and report if any generated paths (`AGENTS.md`, `GEMINI.md`, `.claude/`, `.ai/`) are currently ignored—do **not** edit `.gitignore` unless the user asks.
4. Print a concise summary of created/updated/unchanged/preserved files and environment-specific next steps:
   - **Antigravity**: select **Orchestrator** in the model picker and configure **Gemini 4 Neon** (planner) + **Gemini 4 Hydrogen** (executor) in Settings → Models → Orchestrator Settings.
   - **Claude Code**: start a fresh session and verify `/memory` (loads `.claude/CLAUDE.md` + `AGENTS.md`) and `/agents` (lists `system-analyst`, `senior-developer`, `senior-qa`).
   - **MDVault**: verify `mdvault` MCP is connected (or share config path reminder if disconnected).
