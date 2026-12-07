# Multi-Agent Workflow Artifacts (`.ai`)

Persistent schemas and lifecycle documentation for Level 3–4 engineering work: requirements, plans, implementation records, QA reports, and architectural decision records (ADRs).

## Artifact Storage & Structure

- **Configured artifact store**: {{ARTIFACT_STORAGE_SUMMARY}}
- **Active features**: `{{ACTIVE_FEATURE_PATH}}` (`requirements.md`, `plan.md`, `implementation.md`, `qa-report.md`)
- **Completed features**: `{{COMPLETED_FEATURE_PATH}}`
- **Decision records (ADRs)**: `{{DECISIONS_PATH}}`
- **Repository schemas & setup**:
  - `.ai/setup/stack.md` — selected stack conventions and verification commands
  - `.ai/templates/` — `requirements.md`, `plan.md`, `implementation.md`, `qa-report.md`

## Lifecycle of a Feature

1. **Initiation**: The planner/orchestrator classifies a Level 3–4 request and sets the active feature path `{{ACTIVE_FEATURE_PATH}}` (using a kebab-case `<feature>` slug).
2. **Analysis & Planning**: The Planner / System Analyst produces `requirements.md`, `plan.md`, and any `{{DECISIONS_PATH}}<decision-name>.md` records, then waits for explicit user approval before locking the plan. Read-only specialists return artifacts preceded by `<!-- path: ... -->` for the orchestrator to persist.
3. **Implementation**: The Executor / Senior Developer implements approved tasks in order, runs scoped checks from `.ai/setup/stack.md`, and records progress in `implementation.md`.
4. **Verification**: A distinct QA pass reviews the changes against `requirements.md` and `plan.md`, executes the scoped verification commands from `.ai/setup/stack.md`, and produces `qa-report.md`.
5. **Feedback Loop**:
   - **PASS** (zero open `Critical` or `High` issues): Complete Level 4 final Planner review if applicable, move feature artifacts from `{{ACTIVE_FEATURE_PATH}}` to `{{COMPLETED_FEATURE_PATH}}`, and run or offer the full test suite from `.ai/setup/stack.md`.
   - **MINOR / MODERATE**: Executor fixes the listed issue IDs within the approved design → QA re-tests.
   - **MAJOR**: Halt implementation → Planner updates `plan.md` (with Revision Log and user re-approval if scope/architecture changed).
   - **Circuit breaker**: Any defect surviving **3 fix attempts** halts implementation and escalates to the Planner for root-cause analysis.

## Active Workflow Files

- **Shared workflow**: `AGENTS.md` (`<multi-agent-workflow>`)
- **Stack guidance**: `.ai/setup/stack.md`
- **Active environment adapters**: {{INSTALLED_ADAPTERS_SUMMARY}}
