# AI Environment Guidance: {{AI_ENV_NAME}}

Follow the shared engineering workflow in `AGENTS.md`, stack guidance in `.ai/setup/stack.md`, and artifact lifecycle in `.ai/README.md`.

## Role Mapping

- **Planner / System Analyst:** {{PLANNER_ROLE}} — triages tasks (Level 1–4), resolves ambiguity, produces `requirements.md`, `plan.md`, and ADRs for Level 3–4 work, waits for explicit user approval before implementation, and reviews progress.
- **Executor / Senior Developer:** {{EXECUTOR_ROLE}} — implements Level 1–2 tasks and approved Level 3–4 plans in task order, updates `implementation.md`, and runs verification commands from `.ai/setup/stack.md`.
- **QA pass:** Run a distinct verification pass against `requirements.md` and `plan.md` without editing application code during review, classify findings (`MINOR` / `MODERATE` / `MAJOR` and `Fix Attempts`), and report exact command output to the planner.

## Memory & Artifact Rules

{{MEMORY_ADAPTER_RULES}}

## Notes

This file records the selected role mapping for {{AI_ENV_NAME}}. Add a dedicated environment adapter if native subagent files or tool-specific delegation rules are needed later.
