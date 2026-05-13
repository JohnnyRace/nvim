# AI Generated

## Overview

Personal Neovim configuration optimized for DevOps work with a simple, readable structure:

- `init.lua`: plugin loading + feature toggles
- `common/`: general editor config + keymaps + theme
- `plugins/`: per-plugin configuration modules
- `USAGE.md`: feature-by-feature deep-dive on workflows and chord chains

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

### Installing language servers on Arch Linux

Official `extra` repo (one command):

```bash
sudo pacman -S --needed \
  bash-language-server \
  lua-language-server \
  pyright \
  yaml-language-server \
  dockerfile-language-server \
  gopls \
  vscode-json-languageserver
```

AUR (`helm_ls` and `terraform-ls` aren't in `extra`):

```bash
paru -S helm-ls-bin terraform-ls   # or: paru -S helm-ls (source build)
```

| LSP key in `plugins/nvim-lspconfig.lua` | Binary | Package |
| --- | --- | --- |
| `bashls` | `bash-language-server` | `bash-language-server` |
| `lua_ls` | `lua-language-server` | `lua-language-server` |
| `pyright` | `pyright-langserver` | `pyright` |
| `terraformls` | `terraform-ls` | `terraform-ls` (AUR) |
| `yamlls` | `yaml-language-server` | `yaml-language-server` |
| `dockerls` | `docker-langserver` | `dockerfile-language-server` |
| `gopls` | `gopls` | `gopls` |
| `jsonls` | `vscode-json-language-server` | `vscode-json-languageserver` |
| `helm_ls` | `helm_ls` | `helm-ls-bin` (AUR) |

Verify with `:checkhealth vim.lsp` after install — each server should appear under "Enabled Configurations" without a "not executable" warning.

No buffer-local LSP keymaps are wired up by default. Hover (`K`) works because Neovim auto-maps it once an LSP attaches; everything else you call explicitly (e.g. `:lua vim.lsp.buf.rename()`). Format goes through conform.nvim with LSP fallback (see below).

## Treesitter (nvim-treesitter)

Syntax highlighting, folds, and indentation via [`nvim-treesitter`](https://github.com/nvim-treesitter/nvim-treesitter) on the **`main` branch** (the actively developed rewrite; legacy `master` is frozen at the `0.11`-era release line and kept only for backward compatibility). Parsers are listed in `plugins/nvim-treesitter.lua` as the argument to `require("nvim-treesitter").install({...})` — this replaces the legacy `ensure_installed` config field. The Plug line's `do = ":TSUpdate"` hook compiles/updates parsers on `:PlugInstall` / `:PlugUpdate`.

A `FileType` autocmd in `plugins/nvim-treesitter.lua` attaches treesitter highlight + folds + indent to any buffer whose filetype has an installed parser. The `main` branch does **not** auto-attach the way `master` did — this autocmd is the wiring.

### Commands

- **Update / (re)install all parsers in the list**: `:TSUpdate`
- **Install a single parser**: `:TSInstall <lang>`
- **Remove a parser**: `:TSUninstall <lang>`
- **Inspect installer log**: `:TSLog`
- **Health check**: `:checkhealth nvim-treesitter` (replaces the removed `:TSInstallInfo`)

### System prerequisites (Arch)

The `main` branch compiles parsers locally using the upstream `tree-sitter` CLI (binary, **not** the npm package). Without it, every `:TSUpdate` will fail with `ENOENT: 'tree-sitter'`.

```bash
sudo pacman -S tree-sitter-cli
```

Also note: `main` requires Neovim 0.12+ (the branch dropped `0.11` support on 2026-04-01).

### Upstream caveat

The GitHub repo metadata reports `archived: true` despite ongoing commits on `main` (most recent: 2026-04-03). The project is functionally active — PRs still merge and bug fixes still land — but watch upstream activity over the coming months. If the project goes quiet, reconsider this choice (no actively-maintained fork identified at migration time).

## Formatter (conform.nvim)

Buffer formatting via [`conform.nvim`](https://github.com/stevearc/conform.nvim). It dispatches to external CLI formatters by filetype (see `plugins/conform.lua` — `formatters_by_ft`) and falls back to LSP formatting when none is configured.

- **Format buffer**: `<leader>f` (works in normal & visual mode)
- **Inspect available formatters for current buffer**: `:ConformInfo`

### Installing formatters on Arch Linux

All required formatter binaries are in the official `extra` repo:

```bash
sudo pacman -S --needed \
  stylua \
  shfmt \
  terraform \
  yamlfmt \
  jq \
  prettier \
  gofumpt \
  go-tools \
  ruff
```

| Formatter (conform key) | Binary | Arch package |
| --- | --- | --- |
| `stylua` | `stylua` | `stylua` |
| `shfmt` | `shfmt` | `shfmt` |
| `terraform_fmt` | `terraform` | `terraform` |
| `yamlfmt` | `yamlfmt` | `yamlfmt` |
| `jq` | `jq` | `jq` |
| `prettier` | `prettier` | `prettier` |
| `gofumpt` | `gofumpt` | `gofumpt` |
| `goimports` | `goimports` | `go-tools` |
| `ruff_format` | `ruff` | `ruff` |

Verify with `:checkhealth conform` after install.

## Fuzzy finder (fzf-lua)

Project-wide pickers backed by the system `fzf` binary via [`ibhagwan/fzf-lua`](https://github.com/ibhagwan/fzf-lua). Covers file finding, live grep, buffer list, LSP references/symbols, git status, command history, help tags, and more.

- **System deps**: `fzf` (required) plus `rg` (ripgrep) for live grep, `bat` for previews, `fd` for fast file walking.
- **Install (Arch)**: `sudo pacman -S fzf ripgrep bat fd`.
- **Master command**: `:FzfLua` lists every available picker.
- **Verify**: `:checkhealth fzf-lua`.

## Inline git (gitsigns.nvim)

[`lewis6991/gitsigns.nvim`](https://github.com/lewis6991/gitsigns.nvim) draws hunk indicators in the sign column, navigates between hunks, and stages/resets at hunk granularity. Auto-attaches to any buffer inside a git repo.

- **Master command**: `:Gitsigns` (e.g. `:Gitsigns toggle_current_line_blame`).
- **Verify**: `:checkhealth gitsigns`.

## Statusline (lualine.nvim)

[`nvim-lualine/lualine.nvim`](https://github.com/nvim-lualine/lualine.nvim) renders the statusline. Single global statusline (`globalstatus = true`) with mode / branch / diff / diagnostics on the left, attached-LSP-servers / filetype on the right.

- **No keymaps** — purely visual.
- **Theme** auto-follows the active colorscheme.

## Keymap discovery (which-key.nvim)

[`folke/which-key.nvim`](https://github.com/folke/which-key.nvim) shows a floating popup of available bindings as you type a prefix. Press `<leader>` and wait 300ms (`timeoutlen`) — the popup lists every `<leader>*` binding.

- **No keymaps** — auto-watches `<leader>`, `[`, `]`, `g`, `z`, etc.
- **Manual trigger**: `:WhichKey`.

## Diagnostic / LSP list (trouble.nvim)

[`folke/trouble.nvim`](https://github.com/folke/trouble.nvim) v3 — a single panel for diagnostics, LSP references/defs/impls, document symbols, location list, and quickfix.

- **Master command**: `:Trouble` (e.g. `:Trouble diagnostics`, `:Trouble symbols`).
- **Inside panel**: `?` for help, `<CR>` jump, `<C-s>`/`<C-v>` split jump, `q` close.

## JSON / YAML schemas (schemastore.nvim)

[`b0o/schemastore.nvim`](https://github.com/b0o/schemastore.nvim) is consumed by `jsonls` and `yamlls` (see `plugins/nvim-lspconfig.lua`) — gives both servers access to the [SchemaStore](https://www.schemastore.org/) catalog (Kubernetes, GitHub Actions, Compose, tsconfig, Helm chart.yaml, …). The schema is auto-selected based on filename + content.

- **No keymaps** — pure LSP enrichment.
- **Verify**: open a `*.k8s.yaml` or a `.github/workflows/*.yaml` — completion suggests valid keys, hover shows schema docs.

## Surround (nvim-surround)

[`kylechui/nvim-surround`](https://github.com/kylechui/nvim-surround) adds the classic surround operators (vim-surround compatible). v4+ doesn't expose keymaps through `setup()` — defaults are auto-registered.

| Key | Action |
| --- | --- |
| `ysiw"` | wrap inner word with `"…"` |
| `yss(` | wrap whole line with `(…)` |
| `cs"'` | change `"…"` to `'…'` |
| `ds"` | delete surrounding `"…"` |
| `S"` (visual) | wrap selection with `"…"` |

## Autopairs (nvim-autopairs)

[`windwp/nvim-autopairs`](https://github.com/windwp/nvim-autopairs) auto-closes brackets/quotes with treesitter awareness (`check_ts = true`). No explicit keymaps — listens on insert mode.

## Indent guides (indent-blankline)

[`lukas-reineke/indent-blankline.nvim`](https://github.com/lukas-reineke/indent-blankline.nvim) v3 — vertical guides at every indent level + a bolder "active scope" guide for the block under the cursor. Crucial for YAML / HCL / Helm where nesting carries meaning.

- **Toggle**: `:IBLToggle`.

## Jump motion (flash.nvim)

[`folke/flash.nvim`](https://github.com/folke/flash.nvim) replaces `s` with a labeled jump — type `s` + 1-2 chars, then the single-key label appearing next to your target.

## Markdown preview (markdown-preview.nvim)

Browser-based live preview via [`selimacerbas/markdown-preview.nvim`](https://github.com/selimacerbas/markdown-preview.nvim) — opens the current markdown buffer in a browser tab, live-reloads via Server-Sent Events on every save / insert-leave / text change, and renders ```` ```mermaid ```` fenced code blocks as interactive SVGs via mermaid.js loaded from CDN (no system `mermaid` CLI required).

**Not a fork trap (future-me, read this):** `selimacerbas/markdown-preview.nvim` is **NOT** a fork of `iamcco/markdown-preview.nvim`. It is a completely independent pure-Lua rewrite (originally named `mermaid-playground.nvim`) that happens to reuse the plugin name and most Ex-command names. It shares no git ancestry, no `vim.g.mkdp_*` globals, and no Node.js `app/` directory. Config surface is `require("markdown_preview").setup({...})` — the Lua module name uses an **underscore** (`markdown_preview`), not a hyphen.

- **Pin**: `{ ['tag'] = 'v1.7.0' }` (latest stable, 2026-04-19).
- **Runtime dependency**: [`selimacerbas/live-server.nvim`](https://github.com/selimacerbas/live-server.nvim) — pure-Lua HTTP server. Declared as a separate `Plug()` line before the main plugin in `init.lua`; consumed as a library (no separate `setup()` call).
- **No build step**: pure Lua. The `Plug()` line is plain — no `{ ['do'] = '...' }` postinstall.
- **System dep**: a web browser (uses `$BROWSER` / OS default). Node.js is **not** invoked by this plugin.
- **Commands**: `:MarkdownPreview` (start server + open tab), `:MarkdownPreviewStop` (stop server, free port), `:MarkdownPreviewRefresh` (force-push current buffer state to the browser, bypasses debounce). Note: there is **no** `:MarkdownPreviewToggle`.
- **Auto-refresh is on by default** (`InsertLeave` / `TextChanged` / `TextChangedI` / `BufWritePost`, 300 ms debounce), so a manual refresh keymap wasn't bound — `:MarkdownPreviewRefresh` is one Ex-line away if ever needed.

## Keymaps

### Global

| Mode | Key | Action |
| --- | --- | --- |
| n | `<leader>w` | Write file |
| n | `<leader>q` | Quit window |
| n | `<leader>Q` | Quit all (force) |
| n | `<leader>h` | Clear search highlight |
| n/x | `y` / `yy` / `Y` | Yank to system clipboard (`"+`) |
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

### Formatter (conform.nvim)

| Mode | Key | Action |
| --- | --- | --- |
| n/v | `<leader>f` | Format buffer |

### Markdown preview (markdown-preview.nvim)

| Mode | Key | Action |
| --- | --- | --- |
| n | `<leader>mp` | Start markdown preview (browser) |
| n | `<leader>mP` | Stop markdown preview (browser) |

### Completion (blink.cmp)

Completion mappings are managed by `blink.cmp` (configured with `keymap.preset = "default"` in `plugins/blink-cmp.lua`).

`<leader>` is `<Space>` (set in `init.lua`), so the `<leader>c` mapping below triggers on `<Space>c` in insert mode. If that's awkward in practice, swap for another free chord in `plugins/blink-cmp.lua`.

| Mode | Key | Action |
| --- | --- | --- |
| i | `<leader>c` | Open completion menu / open docs (if menu open) |
| i | `<C-n>` / `<Down>` | Next item |
| i | `<C-p>` / `<Up>` | Prev item |
| i | `<C-e>` | Hide menu |
| i | `<C-y>` | Accept completion (preset-dependent) |

### Fuzzy finder (fzf-lua)

| Mode | Key | Action |
| --- | --- | --- |
| n | `<leader>sf` | Search files (current folder) |
| n | `<leader>sF` | Search files (project cwd) |
| n | `<leader>sg` | Search live grep |
| n | `<leader>sw` | Search word under cursor |
| v | `<leader>sw` | Search visual selection |
| n | `<leader>sb` | Search buffers |
| n | `<leader>sr` | Search recent files |
| n | `<leader>sk` | Search keymaps |
| n | `<leader>sc` | Search commands |
| n | `<leader>sh` | Search help tags |
| n | `<leader>s/` | Search current buffer |
| n | `<leader>sR` | Resume last picker |
| n | `<leader>sd` | Search diagnostics |
| n | `<leader>sG` | Search git status |

### Inline git (gitsigns.nvim)

| Mode | Key | Action |
| --- | --- | --- |
| n | `]c` | Next git hunk |
| n | `[c` | Prev git hunk |
| n/v | `<leader>gs` | Stage hunk |
| n/v | `<leader>gr` | Reset hunk |
| n | `<leader>gS` | Stage buffer |
| n | `<leader>gu` | Undo stage hunk |
| n | `<leader>gR` | Reset buffer |
| n | `<leader>gp` | Preview hunk |
| n | `<leader>gb` | Blame line (full) |
| n | `<leader>gB` | Toggle inline blame |
| n | `<leader>gd` | Diff this |
| n | `<leader>gD` | Diff this against HEAD~ |
| o/x | `ih` | Select hunk (text object) |

### Diagnostics / LSP list (trouble.nvim)

| Mode | Key | Action |
| --- | --- | --- |
| n | `<leader>xx` | Diagnostics (workspace) |
| n | `<leader>xX` | Diagnostics (buffer) |
| n | `<leader>xs` | Document symbols |
| n | `<leader>xS` | LSP refs/defs/impl |
| n | `<leader>xl` | Location list |
| n | `<leader>xq` | Quickfix list |

### Jump motion (flash.nvim)

| Mode | Key | Action |
| --- | --- | --- |
| n/x/o | `s` | Flash jump |
| n/x/o | `S` | Flash treesitter |
| o | `r` | Flash remote op |
| o/x | `R` | Flash treesitter search |
| c | `<C-s>` | Flash toggle in cmdline |

### LSP (buffer-local, wired in `on_attach`)

These maps only fire while an LSP client is attached to the buffer.

| Mode | Key | Action |
| --- | --- | --- |
| n | `gd` | LSP: go to definition |
| n | `gD` | LSP: go to declaration |
| n | `gi` | LSP: go to implementation |
| n | `gy` | LSP: go to type definition |
| n | `gr` | LSP: references |
| n | `K` | LSP: hover |
| i/n | `<C-k>` | LSP: signature help |
| n | `<leader>rn` | LSP: rename |
| n/v | `<leader>ca` | LSP: code action |
| n | `[d` | Diagnostic: prev |
| n | `]d` | Diagnostic: next |
| n | `<leader>cd` | Diagnostic: line float |
| n | `<leader>cs` | LSP: document symbols |
| n | `<leader>cS` | LSP: workspace symbols |
| n/v | `<leader>cf` | LSP: format buffer |

### Surround (nvim-surround)

Default vim-surround compatible bindings — see the "Surround (nvim-surround)" section above for the cheat sheet. Operators are `ys` / `cs` / `ds` in normal mode and `S` / `gS` in visual mode.
