# Dossier template

Use this exact section ordering when writing `_workspace/01_researcher_{plugin}.md`.

```markdown
# Plugin dossier: {slug}

> Generated: {YYYY-MM-DD}
> Researcher: plugin-researcher agent

## Plugin identity

- **Slug:** `owner/repo`
- **Recommended tag/branch:** `v1.*` (or `main`, or `commit-pin`)
- **What it does:** one sentence
- **Why this over alternatives:** (only if a feature description was provided, not a slug)

## Maintenance

- **Last commit:** YYYY-MM-DD ({N days/weeks ago})
- **Last release:** vX.Y.Z on YYYY-MM-DD
- **Open issues:** N (out of ~M total)
- **Archived:** no / yes
- **Verdict:** active / slow but alive / dormant / hostile
- **Notes:** anything else relevant (recent breaking changes, maintainer transitions, fork situation)

## Post-install (only if non-trivial)

E.g., "Run `:TSUpdate` after install", "Plugin compiles a native binary on first run, takes ~30 seconds."

## Dependencies

| Plugin | Required? | Already installed in this config? |
|--------|-----------|-----------------------------------|
| nvim-lua/plenary.nvim | required | yes |
| nvim-tree/nvim-web-devicons | recommended | yes |

## Default options

Group by upstream config sub-table. Example for `bufferline.nvim`:

### `options`

| Name | Default | Valid values / type | Description |
|------|---------|--------------------|-------------|
| `mode` | `"buffers"` | `"buffers" \| "tabs"` | Show listed buffers or tab pages |
| `themable` | `true` | boolean | Allow external highlight overrides |
| `numbers` | `"none"` | `"none" \| "ordinal" \| "buffer_id" \| "both" \| function(opts) -> string` | Numbering scheme |
| ... | ... | ... | ... |

### `highlights`

(Or: "Derived from colorscheme; see `:help bufferline-highlights`")

## Integration notes

- **vim-plug line:** `Plug("owner/repo", { ["tag"] = "v1.*" })`
- **`plug_enabled` name:** `repo` (the part after `/`)
- **Setup ordering:** before/after which other plugins
- **Filetype/netrw conflicts:** none / disables netrw / hijacks `*.foo`
- **Global options it sets:** `vim.opt.termguicolors = true` (if any)

## Compatibility against current config

Cross-check against plugins currently in `init.lua`:

| Existing plugin | Conflict? | Mitigation |
|-----------------|-----------|------------|
| yazi.nvim | none | — |
| bufferline.nvim | shares devicons | both consume; harmless |
| blink.cmp | LSP capabilities merge | call `blink.cmp` integration helper if present |

## Recommended keymaps (suggestions only, keymap-designer decides)

| Mode | Key (upstream suggestion) | Action |
|------|---------------------------|--------|
| n | `<leader>ff` | Find files |
| n | `<leader>fg` | Live grep |

## Open questions

- Anything you couldn't determine — list explicitly so the orchestrator can route a follow-up.

## References

- README: https://github.com/...
- `:help` doc: https://github.com/.../doc/<name>.txt
- Defaults source: https://github.com/.../lua/.../config.lua
- Releases: https://github.com/.../releases
```

## Why this structure

- **Identity → Maintenance → Defaults → Integration → Compatibility → Keymaps → Questions** mirrors how downstream agents consume the dossier in order:
  - **Integrator** reads identity + post-install + dependencies + default options + integration notes
  - **Keymap-designer** reads compatibility + recommended keymaps
  - **Docs-qa** reads everything for cross-checking
- Keeping the table format consistent lets agents grep specific rows reliably.
