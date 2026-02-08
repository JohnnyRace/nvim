# AI Generated

## Overview

Personal Neovim configuration optimized for DevOps work with a simple, readable structure:

- `init.lua`: plugin loading + feature toggles
- `common/`: general editor config + keymaps + theme
- `plugins/`: per-plugin configuration modules

## Plugins (vim-plug)

Install/update plugins with:

- `:PlugInstall`
- `:PlugUpdate`

## Theme

Default colorscheme is [`tokyonight.nvim`](https://github.com/folke/tokyonight.nvim) (dark, `tokyonight-night`).

- **Change theme**: set `vim.g.colorscheme` in your config (see `common/theme.lua`).
- **Install**: after toggling theme plugins in `init.lua`, run `:PlugInstall`.

## Completion (blink.cmp)

This config uses [`saghen/blink.cmp`](https://github.com/saghen/blink.cmp) for completion.

- **Install notes**: `blink.cmp` downloads a prebuilt fuzzy-matcher binary automatically when installed from a release tag (this config pins `v1.*`). See [`https://cmp.saghen.dev/installation/`](https://cmp.saghen.dev/installation/).
- **LSP integration**: `plugins/nvim-lspconfig.lua` automatically merges `blink.cmp` LSP capabilities when the plugin is available.

## LSP (Neovim 0.11+)

This LSP setup uses the Neovim 0.11+ framework (`vim.lsp.config` / `vim.lsp.enable`) and does **not** use the deprecated `require("lspconfig")` API.

You still need to install the actual language servers on your system (outside of Neovim).

## Keymaps

### Global

| Mode | Key | Action |
| --- | --- | --- |
| n | `<leader>w` | Write file |
| n | `<leader>q` | Quit window |
| n | `<leader>Q` | Quit all (force) |
| n | `<leader>h` | Clear search highlight |
| v | `<` / `>` | Indent left/right (keep selection) |
| n | `<C-h/j/k/l>` | Window navigation |

### Explorer (yazi.nvim)

| Mode | Key | Action |
| --- | --- | --- |
| n/v | `<leader>e` | Explorer (yazi) |
| n | `<leader>o` | Reveal in explorer (yazi) |
| n | `<leader>O` | Explorer in cwd (yazi) |
| n | `<leader>et` | Resume last yazi session |

### Buffers (bufferline.nvim)

| Mode | Key | Action |
| --- | --- | --- |
| n | `<S-h>` | Prev buffer |
| n | `<S-l>` | Next buffer |
| n | `<leader>bp` | Pick buffer |
| n | `<leader>bd` | Delete buffer |

### Breadcrumbs (dropbar.nvim)

| Mode | Key | Action |
| --- | --- | --- |
| n | `<leader>;` | Pick symbol in breadcrumb |
| n | `[;` | Go to start of context |
| n | `];` | Select next context |

### Completion (blink.cmp)

Completion mappings are managed by `blink.cmp` (configured with `keymap.preset = "default"` in `plugins/blink-cmp.lua`).

| Mode | Key | Action |
| --- | --- | --- |
| i | `<leader>c` | Open completion menu / open docs (if menu open) |
| i | `<C-n>` / `<Down>` | Next item |
| i | `<C-p>` / `<Up>` | Prev item |
| i | `<C-e>` | Hide menu |
| i | `<C-y>` | Accept completion (preset-dependent) |
