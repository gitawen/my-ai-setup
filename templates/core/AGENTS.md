# Engineering Workflow

This file defines the shared engineering workflow for this project. Read `.ai/setup/stack.md` for the selected language, framework, and project commands. Follow tool-specific guidance supplied by the current AI environment when available.

## Task flow

Classify the request before acting:

| Level | Scope | Workflow |
|---|---|---|
| 1 — Small | Mechanical, localized change | Implement directly and verify the affected behavior |
| 2 — Routine | Clear, bounded feature or fix | Implement against the request and run relevant checks |
| 3 — Complex | Multi-area feature, significant data or integration change | Clarify requirements, write a plan, get user approval, implement, then verify in a separate QA pass |
| 4 — Architectural | Cross-cutting design, security boundary, core data model, or major migration | Analyze alternatives and risks, record decisions, get user approval of requirements and plan, implement in stages, then complete an independent QA pass |

Use the lightest workflow that controls the risk. If scope, acceptance criteria, or a consequential design choice is unclear, ask before proceeding.

## Planning and approval

For Level 3 and 4 work, identify the problem, goals and exclusions, acceptance criteria, constraints, data and interface changes, risks, implementation steps, and verification plan. Keep the plan in the conversation or project artifacts appropriate to the task.

Wait for the user's approval before implementing a Level 3 or 4 plan. If implementation reveals a requirement or design flaw, stop and return to planning. Do not silently change the approved design.

## Implementation and QA

Follow existing project conventions and the selected stack guidance. Keep changes within the approved scope. Run the narrowest relevant checks and report the exact commands and results.

After implementation, perform a distinct QA pass against the request or approved plan. Review changed files for correctness, edge cases, security, data integrity, and missing coverage. Run the relevant checks; never claim a check passed unless it ran successfully. Fix implementation defects and repeat QA. Replan when a defect exposes a requirement or design problem.

## Persistent project memory

When the `mdvault` MCP server is connected, use it as persistent AI memory:

1. At session start, call `get_kos_context` to load the AI memory, available vaults, and active projects.
2. Store durable project decisions and feature artifacts in the `AI` vault under the relevant project, for example `AI/<project>/features/active/<feature>/`.
3. Before updating an existing note, call `read_note` and pass its current `file_hash` to `update_note`.
4. Write durable agent workflow learnings to the `AI` vault. Write to personal vaults only when the user explicitly asks.

Use MDVault as project memory, not as a substitute for code, tests, or source-controlled configuration.
