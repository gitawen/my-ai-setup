# Plan: [Feature Name]

## Metadata
- **Feature Name**: [...]
- **Feature ID**: [e.g. feat-001]
- **Author**: Planner / System Analyst
- **Created Date**: [YYYY-MM-DD]
- **Task Complexity**: [Level 3 — Complex | Level 4 — Architectural]
- **Requirements**: `requirements.md`
- **Status**: [DRAFT | APPROVED | IN PROGRESS | BLOCKED | COMPLETE]

---

## 1. Summary
*Two to four sentences explaining what will be built and the chosen technical approach.*

---

## 2. Architecture & Design
- **Approach**: [Chosen design and rationale]
- **Alternatives Considered**: [Option — reason rejected]
- **Decision Records**: [`{{DECISIONS_PATH}}<decision-name>.md`, or "None"]

### Data / Storage Changes
| Store / Schema / Table | Change | Details / Indexes / Constraints |
|---|---|---|
| [entity or file] | [create / alter / none] | [details] |

### Components / Modules
| Role / Layer | Path | Responsibility |
|---|---|---|
| [module / service / handler / UI] | `path/to/file` | [what it does] |

### Interfaces / Endpoints / Commands
| Method / Interface | Identifier / Route | Handler | Auth / Validation |
|---|---|---|---|
| [interface] | [route / command / API] | [symbol] | [rules] |

---

## 3. Implementation Tasks
*Ordered incrementally so each step leaves the project in a working state. Name exact files and any stack commands from `.ai/setup/stack.md`.*

- [ ] **T1 — [Title]**
  - Files: `path/to/file`
  - Command (if any): `[generator or setup command]`
  - Details: [exact behavior to implement]
  - Covers: [FR-01]

---

## 4. Test Plan
*Verification commands and scripts come from `.ai/setup/stack.md`.*

| Test File / Check | Scenario | Covers |
|---|---|---|
| `path/to/test` | [happy path / validation error / boundary / auth failure] | [FR-01] |

**Test scope for QA**: [exact test files/directories to run, plus static analysis / lint / type-check commands from `.ai/setup/stack.md` when applicable]

---

## 5. Risks & Mitigations
- **Risk**: [...] — **Mitigation**: [...]

---

## 6. Open Questions
- [ ] [Question requiring user input — plan status remains `BLOCKED` until answered]

---

## 7. Revision Log
| Revision | Date | Reason | Changes |
|---|---|---|---|
| 1 | [YYYY-MM-DD] | Initial plan | — |
