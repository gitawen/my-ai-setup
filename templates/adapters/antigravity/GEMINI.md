# Antigravity Adapter

Follow the shared engineering workflow in `AGENTS.md` and the selected stack guidance in `.ai/setup/stack.md`.

## Default model setup

Use Antigravity's **Orchestrator** model option for development tasks. In Orchestrator Settings, set **Gemini 4 Neon** as the planner and **Gemini 4 Hydrogen** as the executor when those models are available to the account. The project instructions describe this preference; choose the account-level models in Antigravity settings.

## Role mapping

- **Planner / System Analyst:** Neon explores the project, clarifies uncertainty, prepares plans for complex work, and reviews executor progress. Ask the user to approve Level 3 and 4 plans before implementation.
- **Executor / Senior Developer:** Hydrogen implements the approved plan, makes changes, and runs the project checks from `.ai/setup/stack.md`.
- **QA pass:** After implementation, have Hydrogen perform a separate verification pass against the request or approved plan. Report findings and exact check results to the planner. The planner reviews the result and returns to implementation or planning as needed.

Orchestrator coordinates these responsibilities in one conversation and hands work between planner and executor automatically. Treat the role names above as responsibilities within Orchestrator, not as a request to create duplicate `system-analyst`, `senior-developer`, or `senior-qa` subagents. Use custom subagents only for genuinely independent research or review that benefits from a separate session.

## Delegation and token use

Let Orchestrator handle its normal plan-to-execution handoff. Keep work sequential when tasks depend on each other. Use parallel subagents only for independent work whose results can be combined, such as separate read-only research questions.

If Orchestrator is unavailable on the current account, use the available model directly and follow `AGENTS.md` manually. Do not claim the Neon/Hydrogen handoff is active unless Orchestrator is selected and those model choices are available.
