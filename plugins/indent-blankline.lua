local M = {}

function M.setup()
  local ok, ibl = pcall(require, "ibl")
  if not ok then
    vim.notify("indent-blankline.nvim not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- indent-blankline.nvim (ibl) configuration — v3 API
  --
  -- Upstream docs:
  -- - https://github.com/lukas-reineke/indent-blankline.nvim
  -- - `:help ibl`
  -- - `:IBLToggle`
  --
  -- Draws vertical guides at each indent level. v3 (rewrite) introduced a new
  -- module name (`ibl`, not `indent_blankline`) and a redesigned config —
  -- this file targets v3.
  --
  -- Particularly useful for YAML / Terraform / Helm where nesting depth is
  -- semantic and easy to lose track of.

  local opts = {
    -- **enabled** (default: true): render guides at startup.
    enabled = true,

    -- **debounce** (default: 200): ms before re-rendering after a change.
    -- Raise on very large files.
    debounce = 200,

    -- **viewport_buffer** (default: { min = 30, max = 500 }): how many lines
    -- above/below the viewport ibl pre-computes indent for. Wider = smoother
    -- scrolling, more memory.
    viewport_buffer = {
      min = 30,
      max = 500,
    },

    -- **indent** (default: see below): visual properties of regular indent
    -- guides (the "background" guides at every indent level).
    indent = {
      -- **char** (default: "│"): glyph used for guides on space-indented lines.
      char = "│",
      -- **tab_char** (default: "│"): glyph used for guides on tab-indented lines.
      -- Set to `{ "▏", "▎" }` for alternating tabs.
      tab_char = "│",
      -- **highlight** (default: "IblIndent"): highlight group OR a list of
      -- groups for rainbow-style cycling per depth.
      highlight = "IblIndent",
      -- **smart_indent_cap** (default: true): cap the deepest guide to the
      -- depth of the current line (avoids "ghost" guides past code).
      smart_indent_cap = true,
      -- **priority** (default: 2): extmark priority for indent guides.
      priority = 2,
    },

    -- **whitespace** (default: see below): visual properties of whitespace
    -- (trailing spaces, blank lines).
    whitespace = {
      highlight = "IblWhitespace",
      -- **remove_blankline_trail** (default: true): don't draw whitespace
      -- guides on trailing blank lines (cleaner look).
      remove_blankline_trail = true,
    },

    -- **scope** (default: see below): the highlighted "active scope" guide.
    -- This is the bolder/colored guide showing the block enclosing the cursor.
    scope = {
      -- **enabled** (default: true): show the active-scope guide.
      enabled = true,
      -- **char** (default: "│"): glyph for the scope guide.
      char = "│",
      -- **show_start** (default: true): underline the line where the scope begins.
      show_start = true,
      -- **show_end** (default: true): underline the line where the scope ends.
      show_end = true,
      -- **injected_languages** (default: true): use treesitter injection info
      -- (e.g. SQL inside a Python string) for accurate scope.
      injected_languages = true,
      -- **highlight** (default: "IblScope"): highlight group for the scope guide.
      highlight = "IblScope",
      -- **priority** (default: 1024): extmark priority for the scope guide.
      priority = 1024,
      -- **include** (default: nil): treesitter node types to consider as scopes.
      -- nil = use sensible defaults per language.
      include = nil,
      -- **exclude** (default: nil): treesitter node types to exclude.
      exclude = nil,
    },

    -- **exclude** (default: { filetypes = {}, buftypes = {} }): never draw
    -- guides for these filetypes / buftypes.
    exclude = {
      filetypes = {
        "help",
        "alpha",
        "dashboard",
        "neo-tree",
        "Trouble",
        "trouble",
        "lazy",
        "mason",
        "notify",
        "toggleterm",
        "lazyterm",
        "yazi",
        "fzf",
      },
      buftypes = {
        "terminal",
        "nofile",
        "quickfix",
        "prompt",
      },
    },
  }

  -- Local customization -------------------------------------------------------
  --
  -- Tone down end markers (`show_end = false`) — they tend to add visual
  -- noise to deeply-nested YAML without paying off. Start markers stay on
  -- because the underline at scope start is a useful "you are here" cue.
  opts.scope.show_end = false

  ibl.setup(opts)
end

return M
