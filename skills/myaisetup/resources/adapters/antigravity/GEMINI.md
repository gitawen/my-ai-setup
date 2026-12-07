# Antigravity Adapter

Follow the shared engineering workflow in `AGENTS.md`, stack guidance in `.ai/setup/stack.md`, and artifact lifecycle in `.ai/README.md`.

---

## Default Model Setup

Use Antigravity's **Orchestrator** model option for development work. In Antigravity **Settings → Models → Orchestrator Settings**, configure:

- **Planner**: **Gemini 4 Neon**
- **Executor**: **Gemini 4 Hydrogen**

These project instructions document the workflow preference; account-level model choices are set in Antigravity settings.

---

## Role Mapping inside Orchestrator

Antigravity Orchestrator coordinates planning and execution within one conversation while retaining the full persistent artifact lifecycle (defined in **Memory & Artifact Rules** below):

- **Planner / System Analyst (Neon)**: Triage requests (Level 1–4), inspect the codebase, resolve open questions, write and persist `requirements.md`, `plan.md`, and ADRs in the configured persistent memory store for Level 3–4 work, and wait for explicit user approval before locking the plan for implementation. Review executor progress, handle `MAJOR` replans and 3-attempt circuit-breaker escalations, perform the Level 4 final review, and move active feature artifacts to completed on `PASS`.
- **Executor / Senior Developer (Hydrogen)**: Implement Level 1–2 tasks and approved Level 3–4 plans in task order, persist and keep `implementation.md` current in the configured memory store, and run scoped checks from `.ai/setup/stack.md`. If a requirement or design flaw surfaces, stop and hand back to Neon rather than improvising architecture.
- **QA Pass (Hydrogen — Separate Verification Pass)**: After implementation, perform a distinct, skeptical verification pass against `requirements.md` and `plan.md` without modifying application code or tests during the review. Run scoped verification commands, classify findings (`MINOR` / `MODERATE` / `MAJOR`, tracking `Fix Attempts`), persist `qa-report.md` in the configured memory store, and report exact command results back to Neon.

---

## No Competing Subagents

Do **not** create `.agents/agents/system-analyst.md`, `.agents/agents/senior-developer.md`, or `.agents/agents/senior-qa.md`, and do **not** recreate those roles with `define_subagent`. Antigravity Orchestrator already manages the Neon → Hydrogen handoff natively; competing specialist definitions conflict with Orchestrator and waste tokens.

Use custom subagents (`invoke_subagent`) only for genuinely independent, parallel read-only research or isolated secondary review. Keep dependent work sequential.

---

## Memory & Artifact Rules

{{MEMORY_ADAPTER_RULES}}

---

## Fallback

If Orchestrator is unavailable on the current account, follow `<multi-agent-workflow>` in `AGENTS.md` directly with the active model. Do not claim the Neon/Hydrogen handoff is active unless Orchestrator and those model selections are enabled.
