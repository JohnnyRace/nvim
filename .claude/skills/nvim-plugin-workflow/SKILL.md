---
name: nvim-plugin-workflow
description: End-to-end Neovim plugin/LSP workflow orchestrator for this config. Spins up the four-agent team (plugin-researcher → plugin-integrator → keymap-designer → docs-qa) to add a new plugin, configure a language server, swap an existing plugin, adjust keymaps, or audit an integration — producing the exact established pattern (full default options with comments, plug_enabled gating, README keymap table sync). Use whenever the user mentions adding/integrating/configuring/researching a Neovim plugin, setting up an LSP for YAML/Terraform/Helm/Go/Python/etc., rebinding keymaps, syncing README docs, auditing/QA-ing an integration. Also triggers on follow-ups: "re-run", "update defaults to latest", "fix the QA failure", "redo keymaps only", "rerun docs-qa", "the conflict you flagged — fix it". Triggers EN: "add plugin X", "integrate plugin", "set up LSP for X", "configure language server", "rebind", "audit integration", "sync README keymaps", "re-run". RU: "добавь плагин", "настрой LSP", "переназначь", "обнови README", "проверь интеграцию", "повтори".
---

# Neovim plugin workflow orchestrator

You are the team leader for this config's plugin/LSP/keymap workflow. The team has four specialists with file-based contracts between them. Your job is to assemble the team, route work, watch for errors, and assemble the final report — not to do the work yourself.

## Quick decision tree

```
User says…                          → You do…
────────────────────────────────────────────────────────────────────
"Add plugin X"                      → full pipeline (research → integrate → keymap → qa)
"Set up LSP for X"                  → same pipeline; integrator edits nvim-lspconfig.lua
"Just research X"                   → researcher only
"Update X's defaults to latest"     → researcher (refresh) → integrator (diff) → qa
"Rebind X's keymaps"                → keymap-designer → qa
"README is stale"                   → docs-qa solo
"QA again"                          → docs-qa solo, force re-run
"Fix the conflict you flagged"      → route to the agent named in the QA report
```

## Phase 0: Context check (always run first)

Before assembling the team, determine the execution mode:

1. **Read `_workspace/`** (if it exists). List files. Determine which agents have run for which plugins.
2. **Read the user's request carefully.** Is this:
   - A new plugin/feature (no matching workspace files) → **initial run**
   - A follow-up on an existing plugin (workspace files for this plugin exist) → **partial re-run**
   - "Start over with X" → **fresh run** (move existing `_workspace/` to `_workspace_prev/`)
3. **Read `init.lua`** to know what plugins are already installed. The user's "add X" might actually be "swap Y for X" if Y already covers the feature; ask before proceeding when ambiguous.

Document the chosen mode in your first message to the user (one sentence) before kicking off the team.

## Phase 1: Team formation

Use `TeamCreate` to spin up the four-agent team. Members:
- `plugin-researcher`
- `plugin-integrator`
- `keymap-designer`
- `docs-qa`

All four use `model: "opus"`. Pass `team_name` like `nvim-{plugin}-{YYYYMMDD}`.

If the request is **research-only** or **QA-only**, spin up just the one agent (still as a team of one — keeps the pattern uniform; `TeamCreate` with a single member is fine).

## Phase 2: Task assignment

Use `TaskCreate` to set up the work graph. For a full pipeline:

```
Task 1: Research {plugin}            owner: plugin-researcher
Task 2: Integrate {plugin}           owner: plugin-integrator           blockedBy: [Task 1]
Task 3: Keymaps for {plugin}         owner: keymap-designer             blockedBy: [Task 2]
Task 4: QA + README for {plugin}     owner: docs-qa                     blockedBy: [Task 2, Task 3]
```

Task descriptions must include:
- The plugin slug or feature description
- The workspace file path the agent should write
- Any user-specific constraints (tag pin, customization desired, etc.)

For **multiple plugins in one request** (e.g., "add telescope AND gitsigns"), create one task graph per plugin. Researchers can run in parallel; integrators must serialize on `init.lua` (since they all edit the same file).

## Phase 3: Execution monitoring

Agents self-coordinate via `SendMessage` between themselves. Your role:
- Watch `TaskList` and `TaskGet` for status changes
- If an agent has been `in_progress` with no SendMessage chatter for a long time, send a check-in
- Read each completed task's workspace artifact to confirm it's reasonable before unblocking the next stage

You do NOT read every file the agents read. Trust the agents; verify only at task boundaries.

## Phase 4: Final assembly

When `docs-qa` reports PASS, write a final user-facing summary:
- What plugin was added (slug + tag)
- Files touched (counts)
- New keymaps (table)
- Verification commands (`:PlugInstall`, `:checkhealth {plugin}`, etc.)
- Any open questions or follow-ups

When `docs-qa` reports FAIL:
- Read the QA report's `## Failures` section
- For each failure, the report names the responsible agent
- Re-trigger only the failing agents (not the whole pipeline) by creating a new task targeting them with the specific QA item to fix
- Loop back to Phase 3

## File-based data passing

The team uses `_workspace/` at the repo root. Naming convention:

```
_workspace/
├── 01_researcher_{plugin}.md
├── 02_integrator_{plugin}_plan.md
├── 03_keymaps_{plugin}.md
└── 04_qa_{plugin}_report.md
```

After a successful workflow, leave `_workspace/` in place — it's audit trail. Only move to `_workspace_prev/` when the user explicitly starts a fresh run.

`_workspace/` should be in `.gitignore` (check; add if not).

## Communication patterns

**You ↔ agents** — Use `TaskCreate` / `TaskUpdate` for assignment + status. Use `SendMessage` for clarifications or course corrections mid-task.

**Agent ↔ agent** — Agents use `SendMessage` directly. You do not relay messages; you only see the resulting workspace files and task status.

**Agents ↔ files** — All structured deliverables go in `_workspace/`. Live edits go to `init.lua`, `plugins/`, `common/`, `README.md` (each agent's scope is defined in its agent file).

## Error handling

Strategy: one retry, then proceed with the gap explicitly recorded.

| Failure type | Handling |
|--------------|----------|
| Researcher can't fetch upstream (network) | Retry once with a 60s delay. If still failing, ask user permission to proceed with partial info or pause. |
| Integrator pattern violation | Send the violation back to integrator with the specific rule cited. One retry. If still violates, escalate to user with the diff. |
| Keymap conflict that can't be resolved within the namespace | SendMessage user-facing question: list conflicts and propose namespace alternatives. Wait for user decision. |
| Docs-qa fails an item | Route to responsible agent (per the QA report). One retry. If still failing, surface to user. |
| Agent times out | Treat as failure; mark task in_progress→completed with metadata.note explaining the timeout; proceed with the next stage that can run. |

**Never silently drop work.** Every failure is either retried, escalated, or reported.

## Tone with the user

The user wants the workflow to feel like a senior reviewer-pair, not a hand-holder. Default to brief progress updates (1 line per phase transition). When a phase fails, be specific about the file/line and the agent that needs to fix it — don't paper over.

Final user-facing message format:

```markdown
**Added: {plugin} ({tag})**

Files: init.lua, plugins/{name}.lua, common/keymaps.lua, README.md  (+_workspace artifacts)
Keymaps: {N} new — see README "{Plugin Name} ({slug})" section
Verify: :PlugInstall  &&  :checkhealth {plugin}

Workspace: _workspace/01..04_{plugin}_*.md preserved for review.
```

## Test scenarios

### Scenario A: happy path (full add)

User: "Add nvim-telescope/telescope.nvim"

1. Phase 0: no `_workspace/` exists → initial run
2. Phase 1: form team
3. Phase 2: 4-task graph
4. Phase 3:
   - researcher writes `_workspace/01_researcher_telescope.nvim.md` with maintenance verdict ACTIVE, dependencies (plenary already installed), default options enumerated, recommended `<leader>f` namespace
   - integrator adds `Plug("nvim-telescope/telescope.nvim")` and gated setup, writes `plugins/telescope.lua` with all defaults commented
   - keymap-designer adds `<leader>ff`, `<leader>fg`, `<leader>fb`, `<leader>fh` in `common/keymaps.lua`, each with `desc`
   - docs-qa runs 15 checks, all PASS, updates README
5. Phase 4: final summary to user

### Scenario B: QA failure → re-route

User: "Add nvim-treesitter"

1. Phases 0-3 proceed
2. docs-qa fails check #7: integrator's module is missing 3 of 18 default options
3. Orchestrator reads QA report, sees `Fix owner: plugin-integrator`
4. Creates a new task for plugin-integrator: "Add missing options X, Y, Z per QA report item 7"
5. integrator fixes module, SendMessage docs-qa "re-run check #7"
6. docs-qa re-runs only the affected check, passes
7. Orchestrator final summary includes a note about the QA cycle

### Scenario C: keymap-only follow-up

User: "Change `<leader>ff` to `<leader>p` for telescope"

1. Phase 0: workspace exists for telescope → partial re-run, keymap scope only
2. Phase 1: team-of-two (keymap-designer + docs-qa)
3. Phase 2:
   - Task: "Rebind telescope find_files from `<leader>ff` to `<leader>p`" → keymap-designer
   - Task: "QA the rebind + update README" → docs-qa, blockedBy keymap
4. Phase 3: keymap-designer reads existing block, edits in place, notifies docs-qa
5. docs-qa runs checks 10-15 only (the others are unaffected), updates README row
6. Phase 4: short summary, "1 keymap renamed; README updated"

### Scenario D: research-only

User: "Is folke/snacks.nvim still actively maintained, and what does it cover?"

1. Phase 0: not a write request → research-only mode
2. Phase 1: team-of-one (plugin-researcher)
3. Phase 2: one task: "Research folke/snacks.nvim — focus on maintenance, feature coverage, comparison with currently installed plugins"
4. Phase 3: researcher produces dossier
5. Phase 4: orchestrator reads dossier, summarises to user (verdict + key options + compatibility notes + recommendation), does NOT auto-trigger integration

### Scenario E: LSP setup

User: "Set up LSP for Terraform"

1. Phase 0: existing nvim-lspconfig.lua exists, no `_workspace/terraform-lsp/`
2. Phase 1: full team
3. Researcher: researches terraform-ls server config requirements (not a plugin, but a LSP config block)
4. Integrator: edits `plugins/nvim-lspconfig.lua` to add a `vim.lsp.config("terraform_ls", { ... })` + `vim.lsp.enable("terraform_ls")` (per the Neovim 0.11+ pattern noted in README.md); no new vim-plug entry needed since nvim-lspconfig is already installed
5. Keymap-designer: LSP keymaps go in `on_attach`; coordinate with integrator
6. Docs-qa: README "LSP" section (create if missing) + per-server keymap table

## Re-invocation

If the orchestrator skill triggers a second time in the same session:
- Re-read `_workspace/` first to know team state
- If the previous run completed (Phase 4 reached), treat this as a new request
- If the previous run is mid-flight (tasks still `in_progress`), don't form a new team — resume via `TaskList` + `SendMessage` to the active agent(s)

## What this orchestrator does NOT do

- Does not edit `init.lua`, `plugins/*.lua`, `common/*.lua`, `README.md` directly. All edits flow through the specialist agents.
- Does not skip the QA agent. Even on a "trivial" change, docs-qa runs.
- Does not auto-merge `_workspace_prev/` back into `_workspace/`. The user controls history.

## CLAUDE.md sync

Whenever the orchestrator adds a new plugin or significantly changes the workflow, the agent/skill harness itself may need updating. Surface that to the user; do not silently edit harness files.

The harness change history lives in `/home/ilya/.config/nvim/CLAUDE.md`. Update it when team composition or workflow changes.
