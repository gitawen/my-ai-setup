<img src="assets/icon.svg" width="64" height="64" alt="">

# MyAISetup

MyAISetup installs a language-neutral engineering workflow into a project, then adds stack and AI-environment guidance selected by the user.

## Quick start

From this repository, run:

```bash
bash scripts/setup.sh
```

The wizard asks for:

1. The target project directory.
2. A stack preset: Laravel or a custom stack.
3. An AI environment: Antigravity Orchestrator or a custom planner/executor role mapping.
4. A review of proposed files before applying changes.

Run it again to update the workflow or select another stack/environment. Existing files are previewed and require confirmation before replacement.

## Generated files

| File | Purpose |
|---|---|
| `AGENTS.md` | Shared, language-neutral workflow and MDVault guidance |
| `GEMINI.md` | Antigravity-specific Orchestrator guidance, when selected |
| `.ai/setup/stack.md` | Stack-specific commands and conventions |
| `.ai/setup/ai-environment.md` | Custom AI role mapping, when selected |

The wizard does not configure MCP servers, account-level models, or store credentials. MDVault guidance is active when the user's environment provides the `mdvault` MCP server. A custom AI choice records the planner and executor names and role mapping; provider-specific setup requires an adapter.

## Antigravity setup

Select **Orchestrator** in Antigravity's model picker. In Settings → Models → Orchestrator Settings, use **Gemini 4 Neon** as the planner and **Gemini 4 Hydrogen** as the executor when the account supports those choices. The generated `GEMINI.md` describes the division of work; it does not set account-level model preferences.

Antigravity's Orchestrator is one conversation model option that plans, hands implementation to the executor, and reviews progress. MyAISetup therefore does not create a second system-analyst subagent. The executor implements and performs a distinct verification pass; the planner reviews progress.

Model availability and account controls can change. See Google's [Antigravity model guide](https://antigravity.google/docs/models/) and [custom subagent guide](https://antigravity.google/docs/subagents/).

## Reruns and edited files

For each proposed file, the wizard compares the current content with the generated content. Identical files are left alone. New files are created. Different existing files are summarized and shown as a diff, then the wizard asks before replacing them. Declining preserves the file and records the skipped update in the final summary.

## Adding presets

- Add a stack template under `templates/stacks/` and a matching generation case in `scripts/setup.sh`.
- Add an AI environment template under `templates/adapters/` and a matching selection/generation case.
- Keep shared workflow policy in `templates/core/AGENTS.md`; adapters should contain only tool-specific behavior.
