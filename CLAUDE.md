# Claude Code instructions

> Project-specific Claude Code config. See also `AGENTS.md` for shared agent instructions (used by both Codex and Claude Code as project context).

## Harness: Neovim plugin / LSP / keymap workflow

**Goal:** keep this Neovim DevOps config maintainable by enforcing the user's strict integration pattern — exhaustive default options with comments, `plug_enabled()` gating, README keymap-table sync — through a four-agent team.

**Trigger:** any task that touches `init.lua`, `plugins/`, `common/keymaps.lua`, LSP setup, or README's keymap section → use the `nvim-plugin-workflow` skill (it spins up the team). Simple read-only questions (what does this config do? which plugins are installed?) → answer directly without invoking the team.

**Team members:** `plugin-researcher` → `plugin-integrator` → `keymap-designer` → `docs-qa`. Defined in `.claude/agents/`. Skills in `.claude/skills/`.

**Workspace:** intermediate artifacts in `_workspace/` (gitignored). Preserved across runs for audit; cleared only on explicit user request.

**Change history**

| Date | Change | Target | Reason |
|------|--------|--------|--------|
| 2026-05-12 | Initial harness build | full team + orchestrator | New build for personal Neovim/DevOps config |

## Project conventions (canonical references)

- Plugin pattern: `plugins/bufferline.lua`, `plugins/dropbar.lua`, `plugins/blink-cmp.lua` are the canonical examples. Every plugin module: pcall guard, upstream docs comment, exhaustive default options with `-- **name** (default: …)` comments, "Local customization" divider, final `setup(opts)`.
- Keymap pattern: all keymaps live in `common/keymaps.lua` (LSP per-buffer maps in `plugins/nvim-lspconfig.lua` on_attach). Always gated under `plug_enabled("…")`. Always include `desc`.
- README pattern: keymap table under `## Keymaps`, one section per plugin with three-column `Mode | Key | Action` table; Action column is the `desc` field verbatim.
- Plugin manager: vim-plug only.
- Neovim LSP API: 0.11+ (`vim.lsp.config` / `vim.lsp.enable`). No `require("lspconfig")`.

## When NOT to use the harness

- Pure config questions ("what does init.lua do?") — answer directly.
- Trivial typo fixes in a comment or README outside the keymap table — direct edit is fine.
- Reading layout.pdf or other reference material — no team needed.
