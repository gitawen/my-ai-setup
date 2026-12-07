<img src="assets/icon.svg" width="64" height="64" alt="">

# MyAISetup

MyAISetup is a portable, language-agnostic Agent Skill ([`skills/myaisetup/SKILL.md`](skills/myaisetup/SKILL.md)) that interactively initializes or updates a project's multi-agent engineering workflow, stack guidance, AI environment adapters, and persistent memory backend.

---

## Installation

### Quick install (recommended)

Run the installer script from this repository to link (default) or copy `skills/myaisetup` into your AI tools' skill directories.

**Windows (PowerShell)** — [scripts/install.ps1](scripts/install.ps1):

```powershell
# Global install for all tools (Antigravity, Claude Code, and .agents) via junction
.\scripts\install.ps1

# Install for specific tool(s) only
.\scripts\install.ps1 -Targets antigravity,claude

# Install into a single project instead of globally
.\scripts\install.ps1 -Project C:\path\to\project -Targets antigravity

# Copy instead of linking, replace existing, uninstall, or preview (-DryRun)
.\scripts\install.ps1 -Copy -Force
.\scripts\install.ps1 -Uninstall
.\scripts\install.ps1 -DryRun
```

**macOS / Linux / Git Bash** — [scripts/install.sh](scripts/install.sh):

```bash
# Global install for all tools (Antigravity, Claude Code, and .agents) via symlink
bash scripts/install.sh

# Install for specific tool(s) only
bash scripts/install.sh --target antigravity,claude

# Install into a single project instead of globally
bash scripts/install.sh --project /path/to/project --target antigravity

# Copy instead of symlinking, replace existing, uninstall, or preview (--dry-run)
bash scripts/install.sh --copy --force
bash scripts/install.sh --uninstall
bash scripts/install.sh --dry-run
```

### Manual paths

If you prefer installing manually, copy or link `skills/myaisetup` to the destination for your tool:

| Tool | Project-local path | Global path |
|---|---|---|
| **Antigravity** | `.agents/skills/myaisetup` | `~/.gemini/config/skills/myaisetup` |
| **Claude Code** | `.claude/skills/myaisetup` | `~/.claude/skills/myaisetup` |
| **Codex / Agent Skills standard** | `.agents/skills/myaisetup` | `~/.agents/skills/myaisetup` |

For Antigravity, you can alternatively register the `skills/` directory in `~/.gemini/config/skills.json` under `"entries": [{ "path": "<repo>/skills" }]`.

---

## Usage

Open any project repository and ask your agent to run the **`myaisetup`** skill (for example: *"Run the myaisetup skill to configure this repository"*).

During setup, the skill:

1. **Inspects the repository** for manifests (`composer.json`, `package.json`, `pyproject.toml`, `Cargo.toml`, `go.mod`, etc.), existing AI files, and whether the `mdvault` MCP server is connected.
2. **Collects choices in one pass** (with detected defaults pre-filled):
   - **Stack**: `Laravel / PHP` or `Custom`
   - **AI environment(s)**: `Antigravity Orchestrator`, `Claude Code`, and/or `Custom`
   - **Persistent memory**: `MDVault MCP (AI vault)` or `Local .ai/ files`
3. **Previews proposed files and diffs** before applying changes.

Re-run the skill any time to add an environment, change stacks, or switch persistent memory backends.

---

## What the Skill Configures

| Target path | Purpose |
|---|---|
| `AGENTS.md` | Shared, language-neutral workflow wrapped in `<multi-agent-workflow>` (Level 1–4 triage, QA loop, 3-attempt circuit breaker, and selected memory rules) |
| `GEMINI.md` | Antigravity Orchestrator adapter (Neon planner + Hydrogen executor), when selected |
| `.claude/CLAUDE.md` | Claude Code orchestrator instructions importing `@../AGENTS.md`, when selected |
| `.claude/agents/*.md` | Claude Code subagent definitions (`system-analyst`, `senior-developer`, `senior-qa`), when selected |
| `.ai/setup/stack.md` | Stack-specific conventions and verification commands |
| `.ai/setup/ai-environment.md` | Custom planner/executor role mapping, when Custom AI environment is selected |
| `.ai/README.md` & `.ai/templates/*.md` | Feature lifecycle docs and schemas (`requirements.md`, `plan.md`, `implementation.md`, `qa-report.md`) |
| `.ai/features/` & `.ai/decisions/` | Local artifact and ADR directories (created only when **Local `.ai/` files** memory is chosen) |

### Persistent Memory Backends

You choose how Level 3–4 feature artifacts and Architectural Decision Records (ADRs) are stored:

- **MDVault MCP (`AI` vault)**: Stores active/completed features at `AI/<project>/features/{active,completed}/<feature>/` and ADRs at `AI/<project>/decisions/` using `mdvault` MCP (`get_kos_context`, `read_note` + `file_hash`, `create_note`, `update_note`, `move_note`), and saves reusable workflows and proven fixes centrally to `AI/skills/` (not `AI/<project>/skills/`) with the use case described in the skill's `description`. No secrets are written; if `mdvault` is disconnected, the skill reminds you where to configure MCP (`~/.gemini/config/mcp_config.json`, `.mcp.json`, or T3 Code MCP settings). See [memory-backends.md](skills/myaisetup/references/memory-backends.md).
- **Local `.ai/` files**: Stores active/completed features at `.ai/features/{active,completed}/<feature>/` and ADRs at `.ai/decisions/` inside the repository—no external MCP server required.

### Antigravity Orchestrator Setup

Select **Orchestrator** in Antigravity's model picker. In **Settings → Models → Orchestrator Settings**, set **Gemini 4 Neon** as the planner and **Gemini 4 Hydrogen** as the executor when your account supports those options.

Antigravity's Orchestrator runs planning, execution handoff, and progress review in one conversation. MyAISetup intentionally does **not** create duplicate `.agents/agents/{system-analyst,senior-developer,senior-qa}.md` files that would conflict with Orchestrator or waste tokens. Model availability and account controls are managed in Antigravity settings; see Google's [Antigravity model guide](https://antigravity.google/docs/models/) and [custom subagent guide](https://antigravity.google/docs/subagents/).

---

## Safe Reruns & Preservation

- In `AGENTS.md`, only the `<multi-agent-workflow>...</multi-agent-workflow>` block is managed. Content outside it (such as `<laravel-boost-guidelines>` or project-specific specs) is preserved intact.
- Existing root `CLAUDE.md` files, existing `.ai/features/` or `.ai/decisions/` artifacts, and unselected adapters are never overwritten or deleted.
- Any modified target file is shown as a diff and requires explicit confirmation before replacement.

---

## Adding Presets

- **New stack**: Add a template under `skills/myaisetup/resources/stacks/` (alongside [laravel.md](skills/myaisetup/resources/stacks/laravel.md) and [custom.md](skills/myaisetup/resources/stacks/custom.md)) and list it in [SKILL.md](skills/myaisetup/SKILL.md).
- **New AI environment adapter**: Add adapter templates under `skills/myaisetup/resources/adapters/`, document discovery and rules in [adapters.md](skills/myaisetup/references/adapters.md), and register the choice and placeholders in [SKILL.md](skills/myaisetup/SKILL.md).
- **Shared workflow policy**: Keep language-neutral workflow policy in [AGENTS.md](skills/myaisetup/resources/core/AGENTS.md); adapters and stacks should contain only environment- or stack-specific rules.
