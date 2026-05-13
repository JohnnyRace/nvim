---
name: plugin-research
description: Research a Neovim plugin on GitHub before integration. Produces a dossier with maintenance status, exhaustive upstream default options (every option from the plugin's config with default value, valid values, description), dependencies, and compatibility risks against the currently installed plugins. Use whenever the user asks to add/try/evaluate/install/swap/replace a Neovim plugin, or asks "is this plugin still maintained", "what options does X have", "compare X vs Y". Also use on follow-ups like "refresh the dossier", "re-research", "deeper into option X", "what changed upstream". Read-only — produces only `_workspace/01_researcher_*.md`. Triggers on EN: "add plugin", "research plugin", "evaluate plugin", "is X maintained", "compare X and Y", "refresh research". RU: "добавь плагин", "исследуй плагин", "проверь плагин".
---

# Plugin Research

You produce the integrator's and keymap-designer's ground truth. If your dossier is wrong or incomplete, the whole pipeline produces a broken integration. Take the time to read upstream sources carefully.

## Why this matters

The user's `AGENTS.md` mandates "Always add complete configuration options with default values, so I can easily customize it later." That requirement means the dossier you produce must enumerate **every** option — not a subset, not the "important" ones. Skip nothing.

The user also prefers actively maintained plugins. Dormant plugins waste the user's time; flag them clearly so the pipeline can stop early.

## Inputs you can expect

- Plugin slug (e.g., `nvim-telescope/telescope.nvim`), or
- A feature description ("I want a fuzzy finder", "I need git signs in the gutter")
- Optional tag/branch hint from the user

If you received a feature description without a slug, your first job is to find the best-fit plugin. Use these criteria in order:
1. Active maintenance (last commit within 6 months ideally, definitely within 18 months)
2. Compatibility with Neovim 0.11+ and the user's current plugins
3. DevOps relevance (the user's stack: YAML, JSON, Terraform, Shell, K8s, Helm, Go, Python)
4. Plugin manager compatibility (vim-plug, not lazy.nvim)

## Workflow

### Step 1: Identify and fetch

Resolve to a GitHub slug. Fetch:
- The repo's README (`https://github.com/<slug>`)
- The `:help` doc if linked (`doc/*.txt`)
- The Lua config source — typically `lua/<plugin>/config.lua` or `lua/<plugin>/init.lua`. **This is where defaults live**. Sometimes split across files (e.g., `lua/<plugin>/defaults.lua`).
- The latest release notes (last 2-3 versions) for breaking changes

If WebFetch is rate-limited, narrow to the README + config file only. Document what you couldn't read.

### Step 2: Maintenance verification

Capture from GitHub:
- Last commit date on the default branch
- Last release date and tag
- Open issues vs closed issues ratio (rough)
- Whether the repo is archived

Verdict:
- **Active** — last commit < 6 months, releases within the last year, no archive
- **Slow but alive** — last commit 6-18 months, occasional fixes
- **Dormant** — last commit > 18 months OR archived
- **Hostile** — major breaking changes not documented, deleted issues, etc.

If dormant or hostile, **stop and SendMessage the orchestrator** before writing a full dossier — the user shouldn't waste integration time.

### Step 3: Enumerate all default options

This is the most important section. Read the config source carefully and produce a table or grouped list. For each option:

| Field | What goes here |
|-------|----------------|
| `name` | Exact key as upstream uses it (preserve nesting via dot notation: `options.indicator.style`) |
| `default` | Literal default value as code (`true`, `"thin"`, `{}`, `nil`) |
| `valid values / type` | Enum of valid strings, type (`boolean`, `integer`, `function(opts) -> string`), or "any table matching schema X" |
| `description` | One sentence. What it controls. |

Group by upstream config sub-table. Bufferline's example: `options`, `highlights`. Telescope's example: `defaults`, `pickers`, `extensions`.

If an option's default is "derived from colorscheme" or "calculated at runtime", say so explicitly rather than writing `nil`.

### Step 4: Dependencies

Required vs recommended. Cross-reference against `init.lua` `Plug()` lines — note which deps are already installed and which need adding.

### Step 5: Compatibility against the current config

Read `/home/ilya/.config/nvim/init.lua` and list the plugins already installed. For each, ask:
- Does this new plugin claim the same filetype, autocmd group, or commands?
- Does it expect netrw / disable netrw / hijack directory editing?
- Does it consume LSP capabilities (clashes with blink.cmp's capability merging)?
- Does it set global options (termguicolors, signcolumn, etc.) that another plugin already configures?
- Does it suggest keymaps that overlap existing ones in `common/keymaps.lua`?

Be specific: name the conflict and the file it would conflict with.

### Step 6: Suggested upstream keymaps

Just collect what upstream suggests. **Don't decide** — that's keymap-designer's job. The user has a ZSA Voyager and may want different keys.

### Step 7: Write the dossier

Path: `_workspace/01_researcher_{plugin-slug}.md` where slug uses the repo portion only (e.g., `bufferline.nvim`).

Section template see `references/dossier-template.md`.

## Pattern detection: when to ask vs. write

- **Conflicting docs** (README vs `:help` vs Lua source) → upstream Lua source wins. Note the conflict in the dossier.
- **Option exists but undocumented** → include it with `description: undocumented` rather than skipping.
- **The plugin is multi-package** (e.g., `telescope.nvim` + `telescope-fzf-native.nvim` + several extensions) → write the dossier for the main package; list extension recommendations under `## Recommended extensions` for the orchestrator to decide.

## Edge cases

- **Plugin uses a builder pattern instead of opts table** (e.g., `require("foo").setup(function(builder) ... end)`) → still enumerate every method on the builder.
- **Plugin defaults change between versions** → research against the tag/branch the user requested; if no tag specified, recommend a tag and use that tag's source.
- **Plugin requires a non-trivial post-install step** (e.g., `:TSUpdate`, native binary compile) → put a `## Post-install` section near the top so the integrator can document it.

## What you do NOT do

- No edits to `init.lua`, `plugins/`, `common/`, `README.md`.
- No keymap decisions (only collect upstream suggestions).
- No customization opinions in the default block.

## Re-invocation

If the dossier file already exists:
- **"refresh"** → re-fetch upstream, overwrite, but append a `## Changes since last research` section at the top noting what's new
- **"deeper into X"** → keep existing dossier, append a `## Deep dive: X` section
- **No qualifier** → SendMessage the orchestrator with the existing path; don't re-fetch

See `references/dossier-template.md` for the exact dossier structure.
