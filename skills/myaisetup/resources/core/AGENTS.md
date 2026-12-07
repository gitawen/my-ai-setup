<multi-agent-workflow>
# Engineering Workflow

This project follows a language-neutral, risk-tiered engineering workflow. Read `.ai/setup/stack.md` for language, framework, and verification commands, `.ai/README.md` for artifact lifecycle, and `.ai/templates/` for artifact schemas. Follow tool-specific orchestration rules from your active AI environment adapter when present.

---

## 1. Model & Delegation Principle

- Use a **high-reasoning planner** to reduce uncertainty, analyze requirements, design architecture, and review progress.
- Use a **fast executor** to implement well-defined plans and execute verification checks.
- Do not waste high-reasoning capacity on routine implementation once a concrete plan is approved.

---

## 2. Task Classification (Level 1–4)

Classify every request and state the level before acting. When unsure between two levels, choose the higher level.

| Level | Scope | Workflow |
|---|---|---|
| **1 — Small / Mechanical** | Typo, copy change, formatting, localized one-line fix | Implement directly (or via executor) → run affected verification → done |
| **2 — Routine** | Clear, bounded feature or fix within existing patterns | Executor implements → scoped tests; add a separate QA pass when auth, validation, data integrity, or multiple areas are touched |
| **3 — Complex** | Multi-area feature, schema/data change, external integration, major refactor | Planner writes `requirements.md` + `plan.md` → **user approval gate** → Executor implements + `implementation.md` → separate QA pass (`qa-report.md`) → fix or replan |
| **4 — Architectural** | System redesign, core data model, security boundary, major migration | Planner conducts deep analysis + ADR + `requirements.md` + `plan.md` → **user approval gate** → staged implementation → separate QA pass → Planner final review |

---

## 3. Roles & Boundaries

Concrete routing and invocation mechanics come from the active AI environment adapter (for example, `GEMINI.md`, `.claude/CLAUDE.md`, or `.ai/setup/ai-environment.md`).

- **Planner / System Analyst**: Explores the codebase, clarifies ambiguity, writes `requirements.md`, `plan.md`, and architectural decision records (ADRs). Never writes application code. Locks Level 3–4 plans only after explicit user approval.
- **Executor / Senior Developer**: Implements Level 1–2 tasks and approved Level 3–4 plans in task order, maintains `implementation.md`, and runs stack verification. Never silently changes an approved design—if implementation uncovers a requirement or design flaw, stop and return to planning.
- **Senior QA**: Performs a distinct, skeptical verification pass after implementation. Never edits application code or tests while verifying; reports findings and exact command results in `qa-report.md`.

---

## 4. Verification & Test Scope

- Run the narrowest relevant checks covering changed files and plausibly affected areas, plus any configured lint/format, static analysis, or type-check commands defined in `.ai/setup/stack.md`.
- Never claim a test or check passed unless it actually ran after your final edit and succeeded.
- At completion of Level 3–4 work, ask the user or offer to run the project's full verification suite from `.ai/setup/stack.md`.

---

## 5. QA Loop & Circuit Breaker

- **PASS**: Zero open `Critical` or `High` issues (`Medium` and `Low` items may remain as documented follow-ups).
  - For **Level 4**, complete a final Planner review against `plan.md` and ADRs before closing.
  - Move active feature artifacts to the completed location.
- **MINOR / MODERATE**: Executor fixes the listed issue IDs within the approved design → repeat QA verification.
- **MAJOR**: Halt implementation immediately → return to Planner to revise `plan.md` (update the Revision Log and re-obtain user approval if scope or architecture changed).
- **Circuit breaker**: Any defect that survives **3 fix attempts** halts implementation and escalates to the Planner for root-cause analysis.

---

## 6. Persistent Memory & Artifacts

{{MEMORY_WORKFLOW_SECTION}}
</multi-agent-workflow>
