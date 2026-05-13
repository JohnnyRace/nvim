# USAGE — getting the most out of this Neovim config

This is the operator's guide. README is the inventory; this file is the playbook.

> Conventions
>
> - `<leader>` is `<Space>`.
> - `n` / `i` / `v` / `x` / `o` = normal / insert / visual / visual-only / operator-pending.
> - "Pickers" = fzf-lua floating windows.
> - All `<leader>*` chords surface in the **which-key** popup if you hesitate >300 ms.

---

## First-run checklist

1. `:PlugInstall` — fetch every plugin.
2. `:TSUpdate` — compile/refresh treesitter parsers (needs `tree-sitter-cli`).
3. `:checkhealth` — fix any red lines (missing LSP servers, missing `fzf`/`rg`, etc.).
4. Install missing system tooling:
   ```bash
   sudo pacman -S --needed fzf ripgrep bat fd tree-sitter-cli \
     bash-language-server lua-language-server pyright \
     yaml-language-server dockerfile-language-server gopls \
     vscode-json-languageserver \
     stylua shfmt terraform yamlfmt jq prettier gofumpt go-tools ruff
   paru -S helm-ls-bin terraform-ls
   ```
5. Re-open Neovim. Press `<Space>` and wait — the which-key popup should list your groups (`buffers`, `explorer`, `git`, `markdown`, `search/find`, `diagnostics/list`, `code/lsp`).

If a plugin doesn't load, `:messages` shows the `pcall` notify warning emitted from its module — usually "run :PlugInstall".

---

## The six most useful chords (start here)

| Chord           | What it does                                          | Why it matters                                                                  |
| --------------- | ----------------------------------------------------- | ------------------------------------------------------------------------------- |
| `<leader>sf`    | fuzzy find files in **current buffer's folder**       | Daily file navigation, scoped so big monorepos don't drown you. Replaces `:e`.  |
| `<leader>sF`    | fuzzy find files from project cwd                     | Escape hatch — same picker, full project scope.                                 |
| `<leader>sg`    | live grep across the project                          | Find every "where is `foo` used?" in seconds.                                   |
| `gd`            | jump to definition (LSP)     | Code navigation. Works in Go / Python / Terraform / Lua / YAML.                 |
| `<leader>ca`    | code action                  | Quick-fix, organize imports, rename refactor.                                   |
| `s` + `2 chars` | flash jump                   | Teleport anywhere on screen. After a week you won't use `f`/`/` for navigation. |

Internalize these first; the rest is icing.

---

## fzf-lua — fuzzy finder

### Mental model

Every picker is a floating fzf window with a preview pane. You filter by typing, navigate with `<C-n>`/`<C-p>` (or arrows), press `<CR>` to select. Inside the window:

- `<F1>` — toggle the inline help cheat sheet
- `<F4>` — toggle preview pane
- `<S-Up>` / `<S-Down>` — scroll the preview
- `<C-q>` — send all current results to the quickfix list (huge for batch edits)
- `<Esc>` — abort
- `<Tab>` — multi-select (for actions that take a list)

### Daily workflows

**Find a file by partial name** — `<leader>sf`, type a few non-contiguous chars. fzf is fuzzy so `tfvars` finds `prod/eu-west-1.tfvars`. **Scope:** `<leader>sf` searches *only inside the current buffer's directory* (DevOps monorepos get noisy fast — this keeps the picker on the part of the tree you're already editing). Need the whole project? Use `<leader>sF`.

**Find all callers of a function**:

- `<leader>sw` (cursor on the symbol) — greps the literal word project-wide.
- Or — better — put the cursor on the symbol and press `gr` (LSP references). Far more accurate; finds across files even with non-unique names.

**Bulk grep + edit**:

1. `<leader>sg` — live grep.
2. Type pattern, refine.
3. `<C-q>` — sends every match to quickfix.
4. `:cdo s/old/new/gc | update` — apply the substitution everywhere.

**"What did I edit yesterday?"** — `<leader>sr` (recent files / oldfiles). Sorted by recency.

**Jump to LSP symbol**:

- `<leader>cs` — document symbols of the current buffer.
- `<leader>cS` — live workspace symbols (queries the LSP servers as you type).

**Resume the previous picker** — `<leader>sR`. Picks back up where you left off, query and selection intact.

### Tips

- `live_grep` inline ripgrep flags (e.g. `error -- --type=lua`) are **disabled** in this config (`grep.rg_glob = false` in `plugins/fzf-lua.lua`). To filter by filetype, either flip `rg_glob = true` there, or pipe through quickfix: `<leader>sg`, `<C-q>`, then `:cdo` against the quickfix list.
- Multi-select with `<Tab>`, then `<CR>` opens _all_ selected files at once (use sparingly — opens many buffers).
- For huge monorepos: prefer `<leader>sf` (files, scoped to the buffer's folder) + `<leader>s/` (current-buffer fuzzy) over project-wide grep when you already know the rough location. Reach for `<leader>sF` only when the file lives in a sibling folder you can't predict.

---

## gitsigns.nvim — git in the gutter

### Mental model

Every line touched since `HEAD` gets a sign in the column. You can navigate hunks, preview them, and stage/reset them granularly without leaving the buffer. No replacement for `git commit` — pair with a separate terminal or `:!git commit`.

### The hunk loop (single file)

1. Edit lines. Signs appear (`┃` for add/change, `_`/`‾` for delete).
2. `]c` / `[c` — jump between hunks.
3. `<leader>gp` — preview hunk inline (floating window).
4. Decide: keep it (`<leader>gs` stage) or trash it (`<leader>gr` reset).
5. Repeat.
6. `<leader>gS` — stage everything left in the buffer.
7. Commit from terminal: `git commit -m "…"`.

### The blame loop (whodunit)

- `<leader>gb` — full blame popup for the current line (commit, author, message, full diff). Press `q` to dismiss.
- `<leader>gB` — toggle inline virtual-text blame (1s delay) for every line as you move the cursor. Toggle off when it gets noisy.

### Reviewing a PR locally

- `<leader>gd` — diff buffer against the index (what `git diff` shows).
- `<leader>gD` — diff against `HEAD~` (what `git diff HEAD~ -- file` shows).
- Use `]c`/`[c` inside the diff to step through changes.

### The hunk text object (`ih`)

`vih` selects the hunk in visual mode. `dih` deletes it. `yih` yanks it. Combines with surround/format/comment operators (e.g. `=ih` reformats the hunk).

### Tips

- Signs are colored by the colorscheme — `DiffAdd`/`DiffChange`/`DiffDelete` highlights.
- gitsigns won't touch your working tree unless you stage/reset _via gitsigns_. `:!git checkout` etc. is still authoritative.
- Disable signs on a noisy migration with `:Gitsigns toggle_signs`.

---

## LSP — code intelligence

### Attached automatically

The 9 configured servers (bash/docker/json/yaml/terraform/helm/go/python/lua) attach when you open a matching filetype, provided the binary is installed. Verify via `:checkhealth vim.lsp`.

The lualine right side shows attached servers (` gopls,terraformls` etc.).

### The navigation tier

- `gd` — definition. Use this 100× a day. Routes through fzf-lua so multiple definitions surface as a picker.
- `gD` — declaration (different from definition in C/C++; usually same as `gd` elsewhere).
- `gi` — implementation (interfaces → concretes — main use in Go).
- `gy` — type definition.
- `gr` — all references project-wide.
- `K` — hover doc tooltip. Press `K` again to enter the floating window and scroll.
- `<C-k>` (insert) — signature help. Shows parameter types while typing a call.

### The action tier

- `<leader>rn` — rename across project. Confirms, applies edits to every file.
- `<leader>ca` — code action menu. Includes "Organize imports", "Quick fix", "Extract function", refactors. Different per LSP server.

### The diagnostic tier

- `[d` / `]d` — prev/next diagnostic in buffer.
- `<leader>cd` — float the current line's diagnostic (read message + code).
- `<leader>xx` — workspace diagnostic list in trouble panel.

### Symbols

- `<leader>cs` — document symbols (current file structure).
- `<leader>cS` — workspace symbols (live query — type a class/function name, jump there).

### Formatting

- `<leader>f` — format buffer via conform.nvim (terraform_fmt / yamlfmt / stylua / gofumpt / ruff / prettier).
- `<leader>cf` — same via LSP fallback. Use `<leader>f` 99% of the time.

### Tips

- LSP doesn't replace `<leader>sg` (project grep). LSP is symbol-aware (semantic); grep is text-aware. Use both.
- `gr` (references) opens in fzf-lua so you can fuzzy-filter within results.
- For Terraform/Helm specifically: `terraform-ls` provides resource attribute completion; `helm_ls` lets you jump from a `templates/*.yaml` reference to the `values.yaml` key.

---

## Diagnostics & lists — trouble.nvim

### When to use trouble vs. fzf-lua

| Use case                                                                           | Better tool          |
| ---------------------------------------------------------------------------------- | -------------------- |
| "Show me a sortable, groupable list of all current diagnostics across the project" | `<leader>xx` trouble |
| "Let me fuzzy-filter diagnostic messages"                                          | `<leader>sd` fzf-lua |
| "Walk through LSP references with previews"                                        | `<leader>xS` trouble |
| "Find one specific reference fast"                                                 | `gr` fzf-lua         |

Trouble is for survey & step-through; fzf-lua is for retrieval.

### Panel chords (inside trouble)

- `<CR>` — jump to item, close panel.
- `o` — jump but keep panel open.
- `<C-s>` / `<C-v>` — open in horizontal/vertical split.
- `q` — close.
- `r` — refresh.
- `zo` / `zc` / `za` — fold open / close / toggle (group folds).
- `?` — built-in help.

### Tips

- `<leader>xq` mirrors the existing quickfix list — useful after `<leader>sg` + `<C-q>`.
- `<leader>xs` document symbols renders a tree; great for navigating big files (Go test files, multi-1000-line YAML).

---

## flash.nvim — jump motion

### The model

You press `s`, type 1-2 chars of where you want to go, and a single letter ("label") is overlaid on every match (this config uses `label.style = "overlay"`). Press that letter — you're there. No `n`/`N` cycling.

### Concrete examples

- `sfo` — jump to the next `fo` on screen. Each match gets a one-key label.
- `sFun` — jump to the next `Fun`. Labels narrow as you type.
- `S` (capital) — jump by treesitter node. Useful in Go/Python: `S` then `f` to jump to the next function-node-start.
- Visual: `vsfo` — start visual select, then flash-extend to the next `fo`.
- Operator-pending: `dsfo` — delete from cursor up to the next `fo` you label. Replaces `df<char>` for cross-line cases.

### When to use what

- Single char on the current line → built-in `f<char>` / `t<char>` (still works).
- 2-3 chars on screen → `s<chars>`. Faster than `/`.
- A whole function/block → `S`.
- "Delete from here up to _that_ place I can see" → `d` + `s<chars>` + label.

### Tips

- Flash is ON for `f`/`F`/`t`/`T`/`;`/`,` automatically — they show labels for every occurrence of the typed char (`modes.char.enabled = true`).
- The label pool is lowercase + uppercase (`label.uppercase = true`), so ~52 chars before duplicates appear. With `search.multi_window = true`, labels are shared across every visible window, so a screen with multiple buffers exhausts the pool faster than a single buffer. For dense file-wide matches, `/` is still cleaner.

---

## which-key — keymap discovery

### Usage

Press `<Space>` and pause. After 300 ms, a popup lists every `<leader>*` binding grouped by prefix. Press a key — popup updates with that subgroup. Press `<Esc>` to dismiss.

### When it matters

- You forgot the exact chord — start with `<leader>` and let it guide you.
- You want to discover what's available — `<leader>g` shows every git binding.

### Tips

- `<leader>sk` (fzf-lua keymaps picker) gives an even better full search across _all_ keymaps with previews of where they're defined.
- Group labels live in `plugins/which-key.lua` (`opts.spec`). Add `{ "<leader>X", group = "label" }` to label a new prefix.

---

## Treesitter — syntax / folds / indent

### What it does silently

- Syntax highlighting beyond regex (works on every parser in `plugins/nvim-treesitter.lua`).
- Folds (`zc` close, `zo` open, `za` toggle, `zM`/`zR` close/open all).
- Indent (experimental; works fine for most languages).

### Commands

- `:TSUpdate` — recompile/refresh parsers.
- `:TSInstall <lang>` — add a single parser.
- `:checkhealth nvim-treesitter` — diagnose.

### Tips

- `<leader>;` (dropbar) uses treesitter to populate the symbol picker — works without LSP.
- For prose work (markdown/git commits), treesitter folds the document by heading. `zR` to unfold everything, `zM` to collapse all sections, `za` to toggle the current one.

---

## Surround — `ys` / `cs` / `ds`

### The grammar

`<verb><motion><surround>` for add/change/delete:

- **Add (`ys`)**: `ysiw"` = "yank surround inner-word with `\"`".
- **Change (`cs`)**: `cs'"` = change `'…'` to `"…"`.
- **Delete (`ds`)**: `ds(` = delete the surrounding `(…)`.

The "surround" character can be expanded by aliases:

- `b` = `(`/`)`, `B` = `{`/`}`, `r` = `[`/`]`, `a` = `<`/`>`, `q` = any quote.
- `t` = HTML tag (prompts for tag name).
- `f` = function call (prompts for name; `ysiwfprint` wraps inner word in `print(...)`).

### Daily examples

- Wrap word in quotes: `ysiw"`.
- Change `'foo'` to `"foo"`: `cs'"`.
- Strip surrounding parens: `ds(` (or `dsb`).
- Wrap visual selection in backticks (markdown): select, `S\``.
- Wrap line in `if __name__ == "__main__":` etc. (Python): visual-select lines, `S` for tag-like prompt (or use a snippet).

### Tips

- Combine with flash: `cs<motion-to-quote>'` — `cs` then a flash-driven find of the surround target.
- "Replace HTML tag attributes": `cst<div>` changes the current tag to `<div>` and preserves contents.

---

## Schema-aware YAML / JSON

### What changed

`yamlls` and `jsonls` now have access to the SchemaStore catalog. When you open a file whose filename or contents match a known schema, you get:

- **Completion**: type a key — valid options drop in (kind:, apiVersion:, etc. for k8s).
- **Validation**: invalid values get diagnostics underlined.
- **Hover**: `K` over a key shows the schema-supplied docs.
- **Templates**: many schemas include snippet-style starter content.

### Common detected patterns

- `*.k8s.yaml`, `*kustomization.yaml` → Kubernetes
- `.github/workflows/*.yml` → GitHub Actions
- `docker-compose*.yml`, `compose.yaml` → Compose
- `Chart.yaml`, `values.yaml` (Helm context) → Helm chart
- `package.json`, `tsconfig.json` → npm / TypeScript

### Forcing a schema

For ambiguous files, prefix with a modeline:

```yaml
# yaml-language-server: $schema=https://json.schemastore.org/kustomization.json
```

The plugin's pure-LSP layer respects this — no extra config needed.

### Tips

- For Argo CD `Application` resources, accept the GitOps-Toolkit schema suggestion when prompted (or add it manually with the modeline).
- If completion is missing in a file you _know_ should have a schema, run `:LspInfo` (or `:checkhealth vim.lsp`) and look for "yamlls" — make sure it attached. Then `<leader>sd` (fzf-lua diagnostics) or `<leader>xx` (trouble) for the underlying errors, or `:messages` — yamlls logs schema-detection details there.

---

## conform.nvim — formatting

### Behavior

`<leader>f` runs the right formatter for the buffer's filetype (see `plugins/conform.lua:formatters_by_ft`) and falls back to LSP if none is configured.

### Per-language coverage in this config

| Filetype         | Formatter           |
| ---------------- | ------------------- |
| lua              | stylua              |
| sh / bash / zsh  | shfmt               |
| terraform / hcl  | terraform_fmt       |
| yaml             | yamlfmt             |
| json             | jq                  |
| jsonc / markdown | prettier            |
| go               | goimports → gofumpt |
| python           | ruff_format         |

### Tips

- Format-on-save is OFF by default. Enable per-buffer: `:lua require("conform").format()` in an autocmd, or flip `format_on_save = { timeout_ms = 500, lsp_format = "fallback" }` in `plugins/conform.lua`.
- Visual mode `<leader>f` formats only the selection (uses the formatter's range support if available).
- `:ConformInfo` shows which formatters are available + their executable paths.

---

## yazi — file explorer

### Mental model

yazi is a full-screen TUI file manager that overlays Neovim. You pick a file/dir; on close, yazi tells Neovim what to open. Replaces netrw.

### Entry points

- `<leader>e` — open yazi at the directory of the current buffer.
- `<leader>o` — same (alias).
- `<leader>O` — open yazi at the project cwd.
- `<leader>et` — resume the last yazi session.

### Inside yazi

Yazi-internal (configured by `~/.config/yazi/`, outside this nvim config):

- `h`/`l` — navigate up/into.
- `<Enter>` — open file in Neovim.
- `<Space>` — multi-select toggle.
- `q` — close yazi (no selection).

yazi.nvim integration keys (configured in `plugins/yazi.lua` → `keymaps`):

- `<F1>` — yazi.nvim help popup.
- `<C-v>` — open file in vertical split.
- `<C-x>` — open file in horizontal split.
- `<C-t>` — open file in a new tab.
- `<C-o>` — open file and pick the target window interactively.
- `<C-s>` — grep inside the current dir (drops back into Neovim's grep picker).
- `<C-g>` — replace-in-directory (search-and-replace across the current yazi directory; pipes to your configured `replace_in_directory` integration — left as a stub here, so no-op until you wire fzf-lua or telescope).
- `<C-q>` — send selection to quickfix.
- `<Tab>` — cycle through open Neovim buffers while yazi stays open.
- `<C-y>` — copy relative path(s) of selection to the `*` clipboard register.
- `<C-\>` — change Neovim's cwd to yazi's cwd.

### Tips

- Use `<C-s>` from yazi to start a grep scoped to a subdirectory — much faster than `<leader>sg` then `--` glob.
- Multi-select with `<Space>` inside yazi, then `<Enter>` to open all.
- yazi reads `~/.config/yazi/` — change theme/keymaps there, not in nvim.

---

## bufferline & dropbar — buffer / file navigation

### bufferline (the buffer tab strip)

- `<S-h>` / `<S-l>` — cycle buffers.
- `<leader>bp` — pick a buffer by hint letter.
- `<leader>bd` — delete current buffer.

Diagnostic indicators appear on each tab; modified marker is the bullet.

### dropbar (winbar breadcrumb)

The top-of-window bar shows `directory > directory > file > class > method`. Each segment is clickable:

- `<leader>;` — pick into a segment with hint letters.
- `[;` — jump to the start of the current context (e.g. start of enclosing function).
- `];` — select next context (sibling node).

LSP sources the symbol segments when an LSP client is attached; treesitter is the fallback when no LSP is available (see `dropbar.lua` — `sources = utils.source.fallback({ sources.lsp, sources.treesitter })`).

### Tips

- For large Go files: `<leader>;` then pick the method — faster than scrolling.
- Right-click a segment in a GUI for menu.

---

## blink.cmp — completion

### Modes

- Auto-show on keyword char (default).
- `<leader>c` (insert) — manually open completion menu / open docs panel.
- `<C-n>` / `<Down>` — next.
- `<C-p>` / `<Up>` — prev.
- `<C-e>` — hide.
- `<C-y>` — accept.
- `<Tab>` — moves to the next snippet placeholder when expanding a snippet.

### Sources, ranked

1. LSP (semantic completions from attached server)
2. Path (filesystem completions in strings)
3. Snippets (`friendly-snippets`)
4. Buffer (words already in open buffers)

### Tips

- After accepting a function-name completion, blink inserts the parens itself (`completion.accept.auto_brackets.enabled = true` in `plugins/blink-cmp.lua`) and places the cursor between them. nvim-autopairs is **not** wired into blink's accept event — it only auto-closes brackets you type by hand. Press `<C-k>` for signature help.
- Snippet expansion is `<C-y>` (or `<Enter>` in many setups; this config uses preset = "default" → `<C-y>`).
- If completions feel stale on big projects, raise `flags.debounce_text_changes` in `plugins/nvim-lspconfig.lua` (currently 150 ms).

---

## Markdown preview

### Workflow

1. Open a `.md` file.
2. `<leader>mp` — browser opens with live-rendered preview, including mermaid diagrams.
3. Edit. The preview auto-refreshes on `InsertLeave`, `TextChanged`, `TextChangedI`, `BufWritePost` (300 ms debounced).
4. `<leader>mP` — stop the server.

### Tips

- The preview tab is shared across Neovim instances (`instance_mode = "takeover"`). Open a second file's preview → previous tab takes the new content.
- Mermaid is rendered by mermaid.js loaded from CDN — needs internet on first load.
- For offline preview, see the plugin's "Self-hosting libraries" doc.

---

## Editor settings worth knowing

The config sets these in `common/editor.lua`. Most are conventional; a few are opinionated:

- **`relativenumber = true`** — every line shows offset from the cursor. Lets `5j`, `12k`, `3dd` etc. be guesses based on visible numbers, not counting.
- **`signcolumn = "yes"`** — always reserved; text never shifts when diagnostics/gitsigns appear.
- **`expandtab = true; shiftwidth = 2`** — DevOps default (YAML / Terraform). Go uses tabs via filetype override.
- **`smartcase = true`** — `/foo` matches everything; `/Foo` is case-sensitive.
- **`inccommand = "split"`** — `:%s/old/new/` shows a live preview window.
- **`updatetime = 250`** — gitsigns blame and CursorHold-driven events feel responsive.
- **`timeoutlen = 300`** — which-key popup latency.
- **`undofile = true`** — `u` works across sessions (stored in `~/.local/state/nvim/undo`).
- **`clipboard = ""`** — yanks do NOT auto-sync to the system clipboard. You explicitly use `y` (mapped to `"+y`) for clipboard, plain text registers for buffer-local copies. Pasted clipboard text remains in `+`, your in-buffer kill ring stays separate. Less surprise.
- **`virtualedit = "block"`** — visual-block mode (`<C-v>`) can extend past EOL. Useful for ASCII tables / aligning Terraform attributes.

---

## Putting it together — three example flows

### Flow 1: "I'm reviewing a teammate's Terraform PR locally."

```
git checkout their-branch
nvim infra/eu-west-1/main.tf
<leader>sF prod        # find related prod tfvars (project-wide — cross-folder)
<leader>gd             # diff this file against index (what they changed)
]c ]c ]c               # walk hunks
<leader>gp             # preview a suspect hunk in detail
gd                     # jump to the resource definition that changed
<leader>xS             # see all places it's referenced (trouble)
<leader>ca             # code action — maybe organize attribs
<leader>f              # format
:wqa
```

### Flow 2: "Find every usage of `OldClassName`, rename to `NewClassName`."

```
<leader>sw on the symbol         # quick text-based survey first
gr                               # accurate LSP references — opens picker
<C-q>                            # quickfix all references
<leader>rn  →  NewClassName      # LSP rename does the safe semantic refactor
<leader>xq                       # trouble shows the rename diffs
```

If the LSP refuses (rare — pyright stubs, terraformls), fall back:

```
<leader>sg OldClassName
<C-q>
:cdo s/OldClassName/NewClassName/gc | update
```

### Flow 3: "Authoring a new Helm chart."

```
nvim Chart.yaml                  # schemastore.nvim hands yamlls the Helm chart schema
type 'a'                         # completion suggests 'apiVersion'
<C-k>                            # signature help docs
:e templates/deployment.yaml
type 'kind: '                    # k8s schema kicks in
gd                               # jumps to relevant values.yaml ref (helm-ls)
<leader>f                        # yamlfmt aligns indentation
<leader>gs                       # stage current hunk
```

---

## Troubleshooting

- **Nothing fzf-related works** → `which fzf` returns nothing; `sudo pacman -S fzf`.
- **LSP completion missing** → `:checkhealth vim.lsp`. Most likely the server binary is missing from PATH.
- **Schemas not applying to YAML** → `:LspInfo`; confirm yamlls attached. Check for a `# yaml-language-server: $schema=…` modeline overriding detection.
- **Treesitter highlight broken** → `:TSUpdate`; check `:checkhealth nvim-treesitter`.
- **Gitsigns silent** → file isn't tracked by git, or you're outside a repo. `:Gitsigns attach` manually if needed.
- **Format does nothing** → `:ConformInfo` lists configured + missing formatters for the buffer.
- **Which-key popup never appears** → `timeoutlen` too low or other plugin clobbered it. `:lua print(vim.o.timeoutlen)` should print `300`.

---

## Where to extend

| Adding              | Edit                                                                  |
| ------------------- | --------------------------------------------------------------------- |
| A new plugin        | `init.lua` (Plug + plug_enabled), `plugins/<name>.lua`                |
| A new keymap        | `common/keymaps.lua`, gated under `plug_enabled()` if plugin-specific |
| An LSP server       | `plugins/nvim-lspconfig.lua:SERVERS`                                  |
| A formatter         | `plugins/conform.lua:formatters_by_ft`                                |
| A treesitter parser | `plugins/nvim-treesitter.lua` install list                            |
| Editor toggle       | `common/editor.lua`                                                   |
| Theme               | `common/theme.lua` (or `vim.g.colorscheme` before `theme.setup()`)    |

For full plugin additions: invoke the `nvim-plugin-workflow` skill — the team enforces the strict pattern (full upstream defaults with comments, pcall guard, plug_enabled gate, README keymap-table sync).
