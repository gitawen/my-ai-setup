# QA Report: [Feature Name]

## Metadata
- **Feature Name**: [...]
- **Feature ID**: [e.g. feat-001]
- **Author**: Senior QA
- **QA Round**: [1, 2, 3 ...]
- **Date**: [YYYY-MM-DD]
- **Verdict**: [PASS | FAIL]

> **PASS** requires zero open `Critical` or `High` issues. `Medium` and `Low` issues may remain as documented follow-ups.

---

## 1. Requirements Coverage
| Requirement | Implemented | Tested / Verified By | Result |
|---|---|---|---|
| FR-01 | [yes / partial / no] | `path/to/test` | [PASS / FAIL] |

---

## 2. Test & Check Execution
*Use exact verification commands from the plan's test scope and `.ai/setup/stack.md`.*

| Command | Result |
|---|---|
| `[scoped test command]` | [N passed, M failed] |
| `[static analysis command]` | [pass / N errors / not applicable] |
| `[lint / type-check command]` | [pass / N errors / not applicable] |

*Paste failure output verbatim.*

---

## 3. Issues
| ID | Severity | Classification | Location | Description | Expected | Fix Attempts |
|---|---|---|---|---|---|---|
| QA-01 | [Critical / High / Medium / Low] | [MINOR / MODERATE / MAJOR] | `path/to/file:line` | [what is wrong] | [expected behavior] | [0–3] |

**Severity**
- **Critical**: security vulnerability, data loss/corruption, crash, or core requirement missing.
- **High**: requirement unmet, broken primary path, missing authorization or validation.
- **Medium**: edge case defect, missing test coverage, convention violation with real impact.
- **Low**: naming, clarity, or minor cleanup.

**Classification (routing)**
- **MINOR** → Executor fixes directly (localized, obvious fix).
- **MODERATE** → Executor fixes within the existing design (non-trivial, plan still holds).
- **MAJOR** → Planner replans (requirement, architecture, or data model is wrong or incomplete).

**Circuit breaker**: any defect reaching **3 fix attempts** escalates to the Planner regardless of classification.

---

## 4. Code Review Notes
- **Security & Authorization**: [...]
- **Validation & Data Integrity**: [...]
- **Performance & Scalability**: [...]
- **Conventions (`AGENTS.md`, `.ai/setup/stack.md`)**: [...]

---

## 5. Routing Recommendation
- [ ] **PASS** → complete Level 4 Planner review if applicable, then move feature artifacts to `{{COMPLETED_FEATURE_PATH}}`
- [ ] **FAIL — MINOR/MODERATE** → Executor / Senior Developer: [issue IDs]
- [ ] **FAIL — MAJOR / ESCALATED** → Planner / System Analyst: [issue IDs and why the plan must change]
