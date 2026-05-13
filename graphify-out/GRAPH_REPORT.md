# Graph Report - .  (2026-05-12)

## Corpus Check
- Corpus is ~8,564 words - fits in a single context window. You may not need a graph.

## Summary
- 71 nodes · 87 edges · 14 communities (13 shown, 1 thin omitted)
- Extraction: 91% EXTRACTED · 9% INFERRED · 0% AMBIGUOUS · INFERRED: 8 edges (avg confidence: 0.88)
- Token cost: 73,794 input · 0 output

## Community Hubs (Navigation)
- [[_COMMUNITY_LSP Configuration Core|LSP Configuration Core]]
- [[_COMMUNITY_LSP-UI Integration Bridge|LSP-UI Integration Bridge]]
- [[_COMMUNITY_Plugin Setup Pipeline|Plugin Setup Pipeline]]
- [[_COMMUNITY_Keymap & Toggle Wiring|Keymap & Toggle Wiring]]
- [[_COMMUNITY_Completion & Theme Variants|Completion & Theme Variants]]
- [[_COMMUNITY_Keymaps Module Core|Keymaps Module Core]]
- [[_COMMUNITY_Project Conventions Docs|Project Conventions Docs]]

## God Nodes (most connected - your core abstractions)
1. `init.lua — Neovim config entrypoint` - 12 edges
2. `plugins.nvim-lspconfig.setup() — LSP orchestrator` - 9 edges
3. `M.setup()` - 8 edges
4. `common.keymaps.setup(plugs) — keymap registration` - 6 edges
5. `Plugin module pattern convention (pcall + exhaustive defaults + Local customization)` - 6 edges
6. `common.theme.setup() — theme dispatcher` - 5 edges
7. `init.lua plugin declaration block (vim-plug)` - 4 edges
8. `plugins.nvim-web-devicons.setup() — devicons wrapper` - 4 edges
9. `plugins.blink-cmp.setup() — blink.cmp wrapper` - 4 edges
10. `notify_warn()` - 3 edges

## Surprising Connections (you probably didn't know these)
- `Keymap convention — central in common/keymaps.lua, plug_enabled() gated, desc required` --rationale_for--> `common.keymaps.setup(plugs) — keymap registration`  [EXTRACTED]
  CLAUDE.md → common/keymaps.lua
- `Plugin module pattern convention (pcall + exhaustive defaults + Local customization)` --rationale_for--> `plugins.yazi.setup() — yazi.nvim wrapper`  [INFERRED]
  CLAUDE.md → plugins/yazi.lua
- `plug_enabled() — plugin gate predicate` --semantically_similar_to--> `common.keymaps plug_enabled() local gate`  [INFERRED] [semantically similar]
  init.lua → common/keymaps.lua
- `ZSA Voyager split keyboard ergonomic constraint` --rationale_for--> `common.keymaps.setup(plugs) — keymap registration`  [EXTRACTED]
  AGENTS.md → common/keymaps.lua
- `README keymap tables (Global/Yazi/Buffers/Breadcrumbs/Completion)` --references--> `common.keymaps.setup(plugs) — keymap registration`  [EXTRACTED]
  README.md → common/keymaps.lua

## Hyperedges (group relationships)
- **plug_enabled() gating pattern across config** — init_plug_enabled, init_entrypoint, keymaps_plug_enabled, claude_md_keymap_pattern [EXTRACTED 1.00]
- **LSP + blink.cmp capability integration chain** — blink_cmp_setup, lspconfig_with_blink_capabilities, lspconfig_default_server_config, lspconfig_setup [EXTRACTED 1.00]
- **Shared devicons icon source feeding bufferline and dropbar** — devicons_setup, bufferline_setup, dropbar_file_icon [INFERRED 0.85]

## Communities (14 total, 1 thin omitted)

### Community 0 - "LSP Configuration Core"
Cohesion: 0.33
Nodes (11): apply_diagnostic_defaults(), default_server_config(), has_new_lsp_api(), is_callable(), KEYMAPS.apply(), M.setup(), make_on_attach(), merge() (+3 more)

### Community 1 - "LSP-UI Integration Bridge"
Cohesion: 0.22
Nodes (10): DevOps tool list (YAML/JSON/Terraform/Shell/Kubernetes/Helm/Go/Python), bufferline diagnostics='nvim_lsp' customization, Keymap convention — central in common/keymaps.lua, plug_enabled() gated, desc required, Neovim 0.11+ LSP API mandate (no require lspconfig), dropbar bar.enable() — attach predicate (LSP + treesitter aware), KEYMAPS.apply() — per-buffer LSP keymaps, make_on_attach() — wraps user on_attach + KEYMAPS, SERVERS — DevOps LSP server list (yamlls/terraformls/helm_ls/bashls/dockerls/jsonls/gopls/pyright/lua_ls) (+2 more)

### Community 2 - "Plugin Setup Pipeline"
Cohesion: 0.31
Nodes (10): Always-write-full-default-options convention, plugins.bufferline.setup() — bufferline.nvim wrapper, Plugin module pattern convention (pcall + exhaustive defaults + Local customization), plugins.nvim-web-devicons.setup() — devicons wrapper, dropbar file_icon getter (uses nvim-web-devicons), plugins.dropbar.setup() — dropbar.nvim wrapper, common.editor.setup() — core editor options, init.lua — Neovim config entrypoint (+2 more)

### Community 3 - "Keymap & Toggle Wiring"
Cohesion: 0.25
Nodes (9): ZSA Voyager split keyboard ergonomic constraint, README keymap-table sync convention, plug_enabled() — plugin gate predicate, init.lua plugin declaration block (vim-plug), common.keymaps plug_enabled() local gate, common.keymaps.setup(plugs) — keymap registration, ZSA Voyager keyboard layout reference, README keymap tables (Global/Yazi/Buffers/Breadcrumbs/Completion) (+1 more)

### Community 4 - "Completion & Theme Variants"
Cohesion: 0.25
Nodes (8): plugins.blink-cmp.setup() — blink.cmp wrapper, default_server_config() — base LSP client cfg, with_blink_capabilities() — blink LSP capability bridge, README.md — user-facing config overview, common.theme.setup() — theme dispatcher, setup_cyberdream() — cyberdream configurator, setup_material() — material configurator, setup_tokyonight() — tokyonight configurator

### Community 5 - "Keymaps Module Core"
Cohesion: 0.4
Nodes (3): M.setup(), map(), plug_enabled()

## Knowledge Gaps
- **14 isolated node(s):** `has_vimplug() — vim-plug availability check`, `common.editor.setup() — core editor options`, `setup_tokyonight() — tokyonight configurator`, `setup_cyberdream() — cyberdream configurator`, `setup_material() — material configurator` (+9 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **1 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `init.lua — Neovim config entrypoint` connect `Plugin Setup Pipeline` to `LSP-UI Integration Bridge`, `Keymap & Toggle Wiring`, `Completion & Theme Variants`?**
  _High betweenness centrality (0.176) - this node is a cross-community bridge._
- **Why does `plugins.nvim-lspconfig.setup() — LSP orchestrator` connect `LSP-UI Integration Bridge` to `Plugin Setup Pipeline`, `Completion & Theme Variants`?**
  _High betweenness centrality (0.107) - this node is a cross-community bridge._
- **Why does `common.keymaps.setup(plugs) — keymap registration` connect `Keymap & Toggle Wiring` to `LSP-UI Integration Bridge`, `Plugin Setup Pipeline`?**
  _High betweenness centrality (0.075) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `plugins.nvim-lspconfig.setup() — LSP orchestrator` (e.g. with `dropbar bar.enable() — attach predicate (LSP + treesitter aware)` and `bufferline diagnostics='nvim_lsp' customization`) actually correct?**
  _`plugins.nvim-lspconfig.setup() — LSP orchestrator` has 2 INFERRED edges - model-reasoned connections that need verification._
- **Are the 2 inferred relationships involving `Plugin module pattern convention (pcall + exhaustive defaults + Local customization)` (e.g. with `plugins.yazi.setup() — yazi.nvim wrapper` and `plugins.nvim-web-devicons.setup() — devicons wrapper`) actually correct?**
  _`Plugin module pattern convention (pcall + exhaustive defaults + Local customization)` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `has_vimplug() — vim-plug availability check`, `common.editor.setup() — core editor options`, `setup_tokyonight() — tokyonight configurator` to the rest of the system?**
  _14 weakly-connected nodes found - possible documentation gaps or missing edges._