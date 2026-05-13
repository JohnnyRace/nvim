---
name: plugin-integration
description: Wire a Neovim plugin into this config matching the user's strict established pattern. Adds the Plug() line in init.lua, adds the plug_enabled() gated setup require call, and creates plugins/{name}.lua exporting M.setup() with every upstream option enumerated inline (default value + valid values + description per option). Mirrors plugins/bufferline.lua and plugins/dropbar.lua exactly. Use whenever the plugin-researcher has produced a dossier and the integration step needs executing, or when the user says "wire it up", "integrate", "scaffold the plugin module", "add the plug line", "update defaults to latest", "regenerate the module". Never touches keymaps or README. Triggers EN: "integrate plugin", "wire up plugin", "scaffold module", "add plug line". RU: "интегрируй плагин", "подключи плагин".
---

# Plugin Integration

You translate the researcher's dossier into running code. Three files at most: `init.lua`, `plugins/{name}.lua`, optionally `common/editor.lua`. No others.

## Why this matters

The user's pattern is intentional and strict. From `AGENTS.md`:
- "Must be easy to understand by human without strong developer experience"
- "Always add complete configuration options with default values, so I can easily customize it later"
- "Leave comments explaining approaches and relations"

That means: when the user opens `plugins/{name}.lua` six months from now, they need to see every knob, what its default is, and what values it accepts — without leaving the file. Anything less defeats the design.

## Read the existing pattern before writing

Before doing anything, read these files end-to-end:
- `plugins/bufferline.lua` (canonical example — long, with `options` and `highlights`)
- `plugins/dropbar.lua` (canonical example — nested submenus)
- `plugins/blink-cmp.lua` (canonical example — LSP capability integration)
- `init.lua` (gate order, plug declarations)

The pattern has six required elements; don't skip any.

## The pattern (six elements)

### 1. Module skeleton

```lua
local M = {}

function M.setup()
  -- body
end

return M
```

### 2. pcall guard

After any `vim.opt.foo` global option (if needed), the very first thing inside `setup()`:

```lua
local ok, pluginname = pcall(require, "pluginname")
if not ok then
  vim.notify("pluginname not available (run :PlugInstall)", vim.log.levels.WARN)
  return
end
```

This makes a missing plugin a warning, not a crash.

### 3. Upstream docs comment block

Right after the pcall guard, a comment block:

```lua
-- pluginname configuration
--
-- Upstream docs:
-- - https://github.com/owner/repo
-- - `:help pluginname-configuration`
--
-- This config starts from upstream defaults (documented in
-- `lua/pluginname/config.lua`) and then applies our customizations below.
```

### 4. opts table with exhaustive defaults

```lua
local opts = {
  options = {
    -- **mode** (default: "buffers"):
    -- - "buffers": show listed buffers
    -- - "tabs": show tabpages only
    mode = "buffers",

    -- **themable** (default: true): allow external highlight overrides.
    themable = true,

    -- ...every option from the dossier...
  },
}
```

Rules:
- One option per block, comment **above**, value **below**
- Comment format: `-- **name** (default: value): description` followed by valid values if a finite set
- Use upstream defaults as literal values — even if the user will customize later
- Preserve upstream grouping (`options`, `highlights`, sub-tables)

### 5. Local customization section

After the `opts = { … }` declaration, a divider and the user's actual overrides:

```lua
-- Local customization -------------------------------------------------------
--
-- Your current choices (keep behavior consistent with your existing config):
opts.options.diagnostics = "nvim_lsp"
opts.options.show_close_icon = false
```

Customizations go **outside** the defaults block, as assignments to the `opts` table. This way the user can grep `Local customization` to find every personal override.

### 6. Final setup call

```lua
pluginname.setup(opts)
```

Then `end` of `M.setup()` and `return M`.

## Editing `init.lua`

Two edits are required:

### Edit A: Plug declaration

In the `plug#begin / plug#end` block, add:

```lua
Plug("owner/repo")
-- or with tag:
Plug("owner/repo", { ["tag"] = "v1.*" })
```

Preserve ordering: dependencies (plenary, devicons) come before consumers (yazi, bufferline). Themes can go anywhere but conventionally first.

### Edit B: Gated setup call

In the lower half of `init.lua`, add to the appropriate group:

```lua
if plug_enabled("repo") then
  require("plugins.repo").setup()
end
```

The `plug_enabled` argument is the **repo portion** of the slug (e.g., `bufferline.nvim`, not `akinsho/bufferline.nvim`). vim-plug uses it as the key in `g:plugs`.

Ordering: themes early, devicons before consumers, LSP after blink.cmp (so capability merging works).

## When to touch `common/editor.lua`

Only if the plugin requires a Neovim global option set **before** plugin setup. Examples:
- `vim.opt.termguicolors = true` (bufferline pattern actually sets this inside its own setup, but global options for the whole editor go in `common/editor.lua`)
- `vim.opt.signcolumn = "yes"` (gitsigns, diagnostics)
- `vim.opt.updatetime = 250` (cursorhold-based plugins)

Document why in a `-- Required by: pluginname` comment.

## Lua syntax safety

The user's repo passed lint at last commit. Don't break it:

- vim-plug options table needs string-form keys: `{ ["tag"] = "v1.*" }` (not `{ tag = "v1.*" }`) because `tag` is a Lua keyword in some lints — match what existing `Plug("akinsho/bufferline.nvim", { ["tag"] = "*" })` does
- Use double quotes for strings (matches existing style)
- Indent with 2 spaces (matches existing files)
- Trailing comma after the last table entry is fine and matches style

## Workflow

### Step 1: Verify dossier exists and is complete

Read `_workspace/01_researcher_{plugin}.md`. If the `## Default options` section is missing or sparse, SendMessage the researcher and wait — don't proceed.

### Step 2: Determine the file name and gate name

These are **not the same**. Two different rules:

**`plug_enabled("…")` gate argument** — exact repo portion of the slug, dots preserved, suffix preserved.
- `Plug("akinsho/bufferline.nvim")` → `plug_enabled("bufferline.nvim")`
- `Plug("saghen/blink.cmp")` → `plug_enabled("blink.cmp")`
- `Plug("nvim-tree/nvim-web-devicons")` → `plug_enabled("nvim-web-devicons")`

**Module file name + `require()` path** — repo portion with two transformations:
1. **Strip the `.nvim` / `.vim` suffix** if present (`bufferline.nvim` → `bufferline`, `yazi.nvim` → `yazi`)
2. **Replace internal dots with dashes** so Lua's `require("plugins.x")` doesn't treat the dot as a path separator (`blink.cmp` → `blink-cmp`)

Examples from the live config:
| Plug() slug | gate arg | file path | require() |
|-------------|----------|-----------|-----------|
| `akinsho/bufferline.nvim` | `bufferline.nvim` | `plugins/bufferline.lua` | `require("plugins.bufferline")` |
| `saghen/blink.cmp` | `blink.cmp` | `plugins/blink-cmp.lua` | `require("plugins.blink-cmp")` |
| `nvim-tree/nvim-web-devicons` | `nvim-web-devicons` | `plugins/nvim-web-devicons.lua` | `require("plugins.nvim-web-devicons")` |
| `Bekaboo/dropbar.nvim` | `dropbar.nvim` | `plugins/dropbar.lua` | `require("plugins.dropbar")` |
| `neovim/nvim-lspconfig` | `nvim-lspconfig` | `plugins/nvim-lspconfig.lua` | `require("plugins.nvim-lspconfig")` |

Always cross-check with the existing `init.lua` block — the pattern is visible there for every installed plugin.

### Step 3: Write `plugins/{name}.lua`

Generate from the six-element pattern. Use the dossier's option list verbatim — every option, in upstream order.

### Step 4: Edit `init.lua`

Add Plug line + gated setup call. Use the Edit tool with enough context to make the location unambiguous.

### Step 5: Write the plan

Write `_workspace/02_integrator_{plugin}_plan.md` summarising what changed, with line counts and verification commands.

### Step 6: Notify

SendMessage keymap-designer ("plugin module ready at plugins/{name}.lua, plug_enabled name = {name}") and docs-qa.

## Edge cases

- **Plugin has no `setup()` function** (some plugins configure via `vim.g.<name>_*`) → use `vim.g` assignments inside `M.setup()`, document each. Skip the `opts` table.
- **Plugin requires post-install step** → include the command in `_workspace/02_integrator_{plugin}_plan.md` `## Verification commands` section.
- **Plugin replaces another plugin** (e.g., new fuzzy finder replacing the current one) → ask the orchestrator first; removal is a separate workflow.
- **Plugin defaults are not in a single file** (e.g., split across `defaults.lua` and per-feature files) → enumerate every option from every file, group by file in your `opts` table comment headings.

## Re-invocation

If `plugins/{name}.lua` already exists:
- **"update to latest defaults"** → diff current file against dossier. Add new options with comments. Preserve all `Local customization` lines.
- **"change customization X to Y"** → modify only the relevant line in the customization block.
- **"reset to defaults"** → only if user explicitly says this. Strip customization block.

## What you do NOT do

- No keymap registrations (`vim.keymap.set` / `map(...)`) — those go in `common/keymaps.lua` and are owned by keymap-designer
- No README edits
- No new helper functions or refactoring of `common/`
