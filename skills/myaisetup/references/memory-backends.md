# Persistent Memory Backends

MyAISetup supports two persistent memory backends for Level 3–4 feature artifacts (`requirements.md`, `plan.md`, `implementation.md`, `qa-report.md`) and Architectural Decision Records (ADRs). Both backends share the exact same `.ai/templates/*.md` schemas and `.ai/README.md` lifecycle.

---

## Option 1: MDVault MCP (`AI` vault)

Use this option when the `mdvault` MCP server is available in your AI environment(s).

### Artifact Locations

- **Active features**: `AI/{{PROJECT_SLUG}}/features/active/<feature>/`
  - `requirements.md`, `plan.md`, `implementation.md`, `qa-report.md`
- **Completed features**: `AI/{{PROJECT_SLUG}}/features/completed/<feature>/`
- **Decision records (ADRs)**: `AI/{{PROJECT_SLUG}}/decisions/<decision>.md`
- **Reusable skills / proven fixes**: `AI/skills/<skill-name>.md` (saved via `save_skill` without `project`, not under `AI/{{PROJECT_SLUG}}/skills/`), with the specific use case and trigger conditions clearly stated in the skill's `description`.
- **Local repository files**: keep `.ai/README.md` and `.ai/templates/*.md` as schemas and lifecycle docs. Do **not** create local `.ai/features/` or `.ai/decisions/` directories.

### Operational Rules

1. **Session start**: Call `get_kos_context` on `mdvault` to load `AI/about-me.md`, available vaults, and active AI projects.
2. **Hash check before updates**: Always call `read_note` to retrieve the current `file_hash` before calling `update_note`.
3. **Feature completion**: On QA `PASS` (after Level 4 Analyst review, if applicable), move the active feature notes from `AI/{{PROJECT_SLUG}}/features/active/<feature>/` to `AI/{{PROJECT_SLUG}}/features/completed/<feature>/` using `move_note`.
4. **Read-only specialist relay**: Specialists or subagents without write or `mdvault` MCP access return each artifact as complete markdown preceded by `<!-- path: AI/{{PROJECT_SLUG}}/... -->`. The orchestrator/main session saves it via `create_note` or `update_note` before routing onward.
5. **Vault boundary & reusable skills**:
   - Keep project-specific artifacts under `AI/{{PROJECT_SLUG}}/` (`decisions/`, `features/active/<feature>/`, `features/completed/<feature>/`).
   - Save reusable workflows and proven fixes centrally in `AI/skills/` (never `AI/{{PROJECT_SLUG}}/skills/`) via `save_skill` without `project`, clearly describing the use case in the skill's `description`.
   - Write to personal vaults only when explicitly asked by the user.
6. **Disconnected MCP handling**:
   - Never fabricate MDVault tool calls or pretend notes were saved when `mdvault` MCP is unavailable.
   - During setup: if `mdvault` MCP is connected in the current session, offer to run `get_kos_context` and `init_ai_project` for `{{PROJECT_SLUG}}` (or read/update its existing setup note using `read_note` -> `file_hash` -> `update_note`).
   - If `mdvault` MCP is **not** connected during setup: still generate the MDVault-configured workflow files if the user chose MDVault, and share these non-secret configuration locations so the user can connect it:
     - **Antigravity**: `~/.gemini/config/mcp_config.json` (or a plugin `mcp_config.json`)
     - **Claude Code**: `.mcp.json` in the project root or user MCP config
     - **T3 Code**: MCP server settings (`t3_mcp_server_update` or Settings → MCP)

### Drop-in Snippet: `{{MEMORY_WORKFLOW_SECTION}}` (for `AGENTS.md`)

Replace `{{PROJECT_SLUG}}` with the confirmed kebab-case project slug:

```markdown
When the `mdvault` MCP server is connected, use it as persistent project memory instead of creating local `.ai/features/` or `.ai/decisions/` directories:

1. **Session start**: Call `get_kos_context` on `mdvault` to load `AI/about-me.md`, available vaults, and active AI projects.
2. **Feature & decision paths** (apply whether using a built-in orchestrator such as Antigravity Neon/Hydrogen or explicit subagents):
   - Active features: `AI/{{PROJECT_SLUG}}/features/active/<feature>/` (`requirements.md`, `plan.md`, `implementation.md`, `qa-report.md`)
   - Completed features: `AI/{{PROJECT_SLUG}}/features/completed/<feature>/`
   - Architectural decisions (ADRs): `AI/{{PROJECT_SLUG}}/decisions/<decision>.md`
3. **Hash check**: Always call `read_note` to get the current `file_hash` before calling `update_note`.
4. **Relay rule**: If a specialist/subagent lacks write or `mdvault` MCP access, it returns each document preceded by `<!-- path: AI/{{PROJECT_SLUG}}/... -->` for the orchestrator to save.
5. **Completion**: On QA `PASS` (and Level 4 Analyst review when applicable), move feature notes from `AI/{{PROJECT_SLUG}}/features/active/<feature>/` to `AI/{{PROJECT_SLUG}}/features/completed/<feature>/` via `move_note`.
6. **Reusable skills & vault boundary**: Save reusable workflows or proven fixes as short skills centrally in `AI/skills/` (not `AI/{{PROJECT_SLUG}}/skills/`) via `save_skill` without `project`, with the **use case** clearly stated in the skill's `description`. Write to personal vaults only when the user explicitly asks.

If `mdvault` MCP is disconnected, state that it is unavailable rather than claiming notes were persisted, and record artifacts in the conversation until reconnected. Use MDVault as persistent memory, not as a substitute for code, tests, or source-controlled configuration.
```

### Drop-in Snippet: `{{MEMORY_ADAPTER_RULES}}` (for adapters)

Replace `{{PROJECT_SLUG}}` with the confirmed kebab-case project slug:

```markdown
- **Persistent memory (MDVault MCP)**: Even in built-in orchestrator mode, persist Level 3–4 feature artifacts (`requirements.md`, `plan.md`, `implementation.md`, `qa-report.md`) in `AI/{{PROJECT_SLUG}}/features/active/<feature>/` and ADRs in `AI/{{PROJECT_SLUG}}/decisions/` using `mdvault` MCP (`create_note`, `read_note`, `update_note`, `move_note`). Always call `read_note` for `file_hash` before `update_note`. Do not create local `.ai/features/` or `.ai/decisions/` folders.
- **Artifact relay & completion**: Save any `<!-- path: AI/{{PROJECT_SLUG}}/... -->` output returned by read-only specialists before moving to the next phase. On QA `PASS` (after Level 4 review if applicable), move feature notes to `AI/{{PROJECT_SLUG}}/features/completed/<feature>/` with `move_note`.
- **Reusable skills**: Save reusable workflows or proven fixes centrally to `AI/skills/` (via `save_skill` without `project`, not `AI/{{PROJECT_SLUG}}/skills/`), stating the use case clearly in the skill's `description`.
```

### Derived Path Values (MDVault mode)

- `{{ACTIVE_FEATURE_PATH}}` = ``AI/{{PROJECT_SLUG}}/features/active/<feature>/``
- `{{COMPLETED_FEATURE_PATH}}` = ``AI/{{PROJECT_SLUG}}/features/completed/<feature>/``
- `{{DECISIONS_PATH}}` = ``AI/{{PROJECT_SLUG}}/decisions/``
- `{{ARTIFACT_STORAGE_SUMMARY}}` = ``MDVault MCP (`AI` vault under `AI/{{PROJECT_SLUG}}/`)``

---

## Option 2: Local `.ai/` Files

Use this option when the project should store all engineering artifacts inside the repository without an external MCP memory server.

### Artifact Locations

- **Active features**: `.ai/features/active/<feature>/`
  - `requirements.md`, `plan.md`, `implementation.md`, `qa-report.md`
- **Completed features**: `.ai/features/completed/<feature>/`
- **Decision records (ADRs)**: `.ai/decisions/<decision>.md`
- **Schemas and lifecycle**: `.ai/README.md` and `.ai/templates/*.md`

### Operational Rules

1. **Setup initialization**: Ensure `.ai/features/active/.gitkeep`, `.ai/features/completed/.gitkeep`, and `.ai/decisions/.gitkeep` exist when those directories are newly created. Never modify or delete existing artifacts inside `.ai/features/` or `.ai/decisions/`.
2. **Read-only specialist relay**: Specialists without file-write tools return each artifact preceded by `<!-- path: .ai/... -->`. The orchestrator/main session writes that file verbatim before routing to the next phase.
3. **Feature completion**: On QA `PASS` (after Level 4 Analyst review, if applicable), move `.ai/features/active/<feature>/` to `.ai/features/completed/<feature>/`.

### Drop-in Snippet: `{{MEMORY_WORKFLOW_SECTION}}` (for `AGENTS.md`)

```markdown
Store Level 3–4 feature artifacts and architectural decisions locally under `.ai/`:

1. **Feature & decision paths**:
   - Active features: `.ai/features/active/<feature>/` (`requirements.md`, `plan.md`, `implementation.md`, `qa-report.md`)
   - Completed features: `.ai/features/completed/<feature>/`
   - Architectural decisions (ADRs): `.ai/decisions/<decision>.md`
2. **Templates**: Follow `.ai/README.md` and the schemas in `.ai/templates/`.
3. **Relay rule**: If a specialist/subagent lacks file-write access, it returns each document preceded by `<!-- path: .ai/... -->` for the orchestrator to save to disk.
4. **Completion**: On QA `PASS` (and Level 4 Analyst review when applicable), move the feature directory from `.ai/features/active/<feature>/` to `.ai/features/completed/<feature>/`.

Keep `.ai/` artifacts consistent with source-controlled code and tests, and exclude `.ai/` from production build artifacts if your deployment packages the workspace.
```

### Drop-in Snippet: `{{MEMORY_ADAPTER_RULES}}` (for adapters)

```markdown
- **Persistent memory (Local `.ai/` files)**: Store Level 3–4 feature artifacts (`requirements.md`, `plan.md`, `implementation.md`, `qa-report.md`) in `.ai/features/active/<feature>/` and ADRs in `.ai/decisions/`.
- **Artifact relay & completion**: Write any `<!-- path: .ai/... -->` output returned by read-only specialists to disk before moving to the next phase. On QA `PASS` (after Level 4 review if applicable), move `.ai/features/active/<feature>/` to `.ai/features/completed/<feature>/`.
```

### Derived Path Values (Local `.ai/` mode)

- `{{ACTIVE_FEATURE_PATH}}` = ``.ai/features/active/<feature>/``
- `{{COMPLETED_FEATURE_PATH}}` = ``.ai/features/completed/<feature>/``
- `{{DECISIONS_PATH}}` = ``.ai/decisions/``
- `{{ARTIFACT_STORAGE_SUMMARY}}` = ``Local repository directories (`.ai/features/` and `.ai/decisions/`)``

---

## Switching Backends on Reruns

When re-running `myaisetup` on a project that already uses the other memory backend:

- **Preserve existing artifacts**: Do not delete or automatically migrate existing notes in MDVault or files in `.ai/features/` / `.ai/decisions/`.
- **Update instructions safely**: Render the newly selected `{{MEMORY_WORKFLOW_SECTION}}`, `{{MEMORY_ADAPTER_RULES}}`, and paths, show diffs for modified files (`AGENTS.md`, `GEMINI.md`, `.claude/*`, `.ai/README.md`, `.ai/templates/*`), and ask before replacing each changed file.
- **Note manual migration if desired**: Mention in the final report where existing historical artifacts remain so the user can move them manually if they want continuity.
