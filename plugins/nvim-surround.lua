local M = {}

function M.setup()
  local ok, surround = pcall(require, "nvim-surround")
  if not ok then
    vim.notify("nvim-surround not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- nvim-surround configuration
  --
  -- Upstream docs:
  -- - https://github.com/kylechui/nvim-surround
  -- - `:help nvim-surround`
  -- - default config: lua/nvim-surround/config.lua (in the plugin)
  --
  -- Provides ys/cs/ds operators to add/change/delete surrounding pairs:
  --   `ysiw"`  → wrap inner word with "..."
  --   `cs"'`   → change "..." to '...'
  --   `ds"`    → delete surrounding "..."
  --   `S"` (x) → surround visual selection
  --
  -- v4+ Note: keymaps are NO LONGER configured through setup(). The plugin
  -- auto-registers <Plug>(nvim-surround-*) defaults (ys/cs/ds in normal,
  -- S/gS in visual, <C-g>s/<C-g>S in insert) unless explicitly disabled via
  -- `g:nvim_surround_no_mappings = true`. We rely on the defaults.

  local opts = {
    -- **surrounds** (default: built-in set covering (){}[]<>"'`tT etc.):
    -- per-character surround definitions. Each entry has `add` / `find` /
    -- `delete` / optional `change`. Leave at defaults; override here only
    -- for filetype-specific extras via `buffer_setup` in `after/ftplugin/`.
    -- See upstream config.lua for the full reference set.
    -- Special key:
    --   surrounds.invalid_key_behavior — fallback when user picks an
    --   unbound char (defaults to wrap the char around itself).
    surrounds = nil, -- nil = use upstream defaults

    -- **aliases** (default: see below): single-char shortcuts that expand to
    -- another char or list of chars. Used by ys/cs/ds prompts.
    aliases = {
      ["a"] = ">", -- "a" → angle bracket
      ["b"] = ")", -- "b" → ()
      ["B"] = "}", -- "B" → {}
      ["r"] = "]", -- "r" → []
      ["q"] = { '"', "'", "`" }, -- "q" → any quote
      ["s"] = { "}", "]", ")", ">", '"', "'", "`" }, -- "s" → any surround
    },

    -- **highlight** (default: { duration = 0 }): briefly flash the surround
    -- on operation. duration in ms; 0 = no flash; 200-300 = visible feedback.
    highlight = {
      duration = 0,
    },

    -- **move_cursor** (default: "begin"): cursor placement after add/change.
    -- - "begin" : cursor at the start of the added/changed surround
    -- - "sticky": stay in original position
    -- - false   : let vim handle it
    move_cursor = "begin",

    -- **indent_lines** (default: re-indent the selection if a formatter is
    -- set via `equalprg`/`indentexpr`/`cindent`/`smartindent`/`lisp`):
    -- function(start, stop) called after line-wise surrounds (`yS`, `gS`).
    -- Setting to `false` disables auto re-indent.
    indent_lines = nil, -- nil = use upstream default function
  }

  -- Local customization -------------------------------------------------------
  --
  -- Brief 150ms highlight on add/change/delete makes the operation visible
  -- without slowing the workflow. Surround set + aliases left at defaults.
  opts.highlight.duration = 150

  surround.setup(opts)
end

return M
