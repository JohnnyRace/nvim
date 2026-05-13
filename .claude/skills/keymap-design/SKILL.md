---
name: keymap-design
description: Design and register Neovim keymaps for a plugin/feature, optimized for the user's ZSA Voyager split keyboard. Reads common/keymaps.lua to detect conflicts before proposing, picks ergonomic leader-prefixed mnemonics, ensures every map has a desc field, and gates the new block under plug_enabled(). Owns ALL edits to common/keymaps.lua. Use whenever a new plugin needs keymaps, an existing plugin's maps need adjusting, or the user says "rebind", "remap", "change shortcut", "add a keymap for X", "the X key conflicts", "audit keymaps". Triggers EN: "design keymaps", "rebind", "remap", "change shortcut for X", "add keymap", "audit conflicts". RU: "переназначь", "поменяй горячую клавишу", "добавь хоткей".
---

# Keymap Design

Keymaps are user-facing muscle memory. Bad keymaps stick around for years and frustrate every session. Take this seriously.

## Why this matters

The user uses a **ZSA Voyager** (split, low-profile, ortholinear, layered) — see `layout.pdf` for the actual layout. Two consequences:
1. Modifier keys (`<C-…>`, `<S-…>`) on thumb clusters are easier than on QWERTY; still, leader-prefixed mnemonics are more discoverable and avoid system collisions.
2. The user prefers mnemonic groupings (`<leader>b…` = buffer) over arbitrary keys (`<leader>x` = some random action).

The `desc` field is also load-bearing here: docs-qa generates the README keymap table from it. A missing `desc` breaks downstream docs.

## Read first, propose second

Always read `common/keymaps.lua` end-to-end before proposing maps. Build a mental inventory of:
- Which leaders are taken (`<leader>w`, `<leader>q`, `<leader>Q`, `<leader>h`, `<leader>b…`, `<leader>e`, `<leader>o`, `<leader>O`, `<leader>et`, `<leader>;`, `[;`, `];`)
- Which `<S-…>` and `<C-…>` keys are taken
- What's in the global block (always-on) vs. what's gated under `plug_enabled(...)`

If the user has LSP keymaps in `plugins/nvim-lspconfig.lua` (`on_attach`), read those too.

## Mnemonic namespace rules

Reuse existing namespaces; do not fragment them:

| Namespace | Reserved for | Existing maps |
|-----------|--------------|---------------|
| `<leader>b…` | Buffers | `bp`, `bd` |
| `<leader>e…` `<leader>o` `<leader>O` | Explorer (yazi) | `e`, `o`, `O`, `et` |
| `<leader>;` `[;` `];` | Breadcrumbs (dropbar) | three maps |
| `<leader>w` / `q` / `Q` / `h` | Core actions | write, quit, quit-all, clear-hl |
| `<S-h>` / `<S-l>` | Buffer cycling (frequent) | prev/next buffer |
| `<C-h/j/k/l>` | Window navigation | ←/↓/↑/→ |
| `y` / `yy` / `Y` (n/x) | System clipboard yank | yanks `+` register |

Conventional namespaces for **new** plugins (claim only if needed, all under one plugin):

| Namespace | Typical use |
|-----------|------------|
| `<leader>f…` | Find / fuzzy finder (telescope, fzf-lua) |
| `<leader>g…` | Git (fugitive, gitsigns, neogit, lazygit) |
| `<leader>l…` | LSP / diagnostics (or per-buffer in on_attach) |
| `<leader>t…` | Test / terminal |
| `<leader>s…` | Search / substitute / spell |
| `<leader>d…` | Debug (DAP) |
| `<leader>x…` | Trouble / quickfix |
| `<leader>c…` | Code action / comment |

Pick **one** namespace per plugin. Don't split a fuzzy finder across `<leader>f…` and `<leader>p…`.

## Voyager ergonomics — concrete rules

- Avoid right-hand pinky stretches as repeated actions: `<C-;>`, `<C-'>` are awkward.
- Prefer same-hand bigrams that aren't rolls in the wrong direction: `<leader>fg` (left-then-right) is easier than `<leader>gd` on a Voyager.
- Capital letters (`<leader>F`, `<leader>O`) require shift — fine for less-frequent actions, avoid for everyday ones.
- Layered keymaps via the Voyager's firmware (Oryx) are out of scope here — you only configure Neovim-side keys.

## The `map()` helper

Use the existing helper in `common/keymaps.lua`. Don't introduce a new one:

```lua
local function map(mode, lhs, rhs, opts)
  opts = opts or {}
  if opts.silent == nil then
    opts.silent = true
  end
  vim.keymap.set(mode, lhs, rhs, opts)
end
```

Calling convention:

```lua
map("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { desc = "Find files" })
```

- `mode` — `"n"`, `"i"`, `"v"`, `"x"`, `"t"`, or `{"n","v"}` for multiple
- `lhs` — the key sequence
- `rhs` — string (`<cmd>...<CR>`) or function
- `opts` — must include `desc`. Other useful opts: `expr`, `buffer`

## The `plug_enabled` gate

Wrap every plugin block:

```lua
if plug_enabled("repo") then
  map(...)
  map(...)
end
```

Where `repo` matches the integrator's gate in `init.lua`. If those names diverge, the integration is broken; SendMessage the integrator to clarify.

## Workflow

### Step 1: Read inputs

- `_workspace/01_researcher_{plugin}.md` (upstream-suggested maps, what features need binding)
- `_workspace/02_integrator_{plugin}_plan.md` (confirms `plug_enabled` name)
- `common/keymaps.lua` (live state — read fresh)
- For LSP plugins: also `plugins/nvim-lspconfig.lua`

### Step 2: Inventory existing maps

Build a list of every taken lhs and its mode. This is your conflict-detection input.

### Step 3: Pick mappings

For each feature in the dossier that warrants a key:
1. Choose a namespace (existing or new)
2. Pick a mnemonic key within it
3. Cross-check against the inventory — reject if taken in the same mode
4. Confirm Voyager ergonomics: not a stretch, not a same-finger same-hand bigram

Aim for 3-7 maps per plugin. More than 7 means the user won't remember them.

### Step 4: Document rejected alternatives

For each chosen map, briefly note one alternative you considered and why you rejected it. This helps docs-qa understand intent and avoids re-litigation later.

### Step 5: Write `_workspace/03_keymaps_{plugin}.md`

Format:

```markdown
# Keymaps: {plugin}

## Chosen mappings

| Mode | Key | rhs | desc | Rationale |
|------|-----|-----|------|-----------|
| n | `<leader>ff` | `<cmd>Telescope find_files<CR>` | "Find files" | Conventional `<leader>f` namespace; left→right roll |

## Rejected alternatives

- `<leader>p` for find files — too generic, would block git/picker namespaces
- `<C-p>` — conflicts with insert-mode completion next-item in many setups

## Conflict scan

Read `common/keymaps.lua` at {timestamp}. Taken keys: {list}. None overlap chosen maps.

## Voyager ergonomics note

The chosen maps stay on the home row + leader; no pinky stretches. Heaviest map `<leader>ff` is a same-hand left-side double-tap, comfortable on Voyager's column-staggered layout.
```

### Step 6: Edit `common/keymaps.lua`

Add a `plug_enabled` block in the **Plugins** section (between existing blocks, ordered alphabetically by plugin name if practical):

```lua
if plug_enabled("telescope.nvim") then
  map("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { desc = "Find files" })
  -- ...
end
```

### Step 7: Notify docs-qa

SendMessage docs-qa with file diff summary so it can update README.

## Special case: LSP keymaps

LSP keymaps typically attach per-buffer when the server starts. They belong in `plugins/nvim-lspconfig.lua` inside an `on_attach` callback, not in `common/keymaps.lua`.

If a plugin extends LSP (e.g., adds code-action UI), coordinate with plugin-integrator: the `on_attach` callback edit might be theirs, but the key choices are yours. Document this split clearly in `_workspace/03_keymaps_{plugin}.md`.

Document buffer-local LSP maps in the keymaps file as a comment so the README captures them:

```lua
-- LSP keymaps (registered in plugins/nvim-lspconfig.lua on_attach):
--   n <leader>ca → vim.lsp.buf.code_action  -- Code action
--   n gd         → vim.lsp.buf.definition   -- Go to definition
```

## Edge cases

- **All sensible lhs in a namespace are taken** → SendMessage orchestrator; consider sub-namespace (`<leader>fg…` if `<leader>f` is a finder root) or a different namespace
- **User explicitly requests a conflicting lhs** → confirm via orchestrator: keep old, replace old with new, or move old to a different key
- **Operator-pending or text-object** maps → use `mode = "o"` or `"x"`; document carefully because they're non-obvious
- **Plugin auto-registers maps** (some plugins call `vim.keymap.set` themselves) → ask the integrator to disable that in `plugins/{name}.lua` (often via `keys = {}` or `defaults.mappings = false`), then register canonically in `common/keymaps.lua`

## Re-invocation

If a block for this plugin already exists:
- **"add map X"** → append in place
- **"remove map X"** → delete line, notify docs-qa to sync README
- **"rename leader"** → in-place rename, preserve order, notify docs-qa
- **"audit"** → produce plan only; do not edit until orchestrator approves
