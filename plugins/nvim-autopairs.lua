local M = {}

function M.setup()
  local ok, npairs = pcall(require, "nvim-autopairs")
  if not ok then
    vim.notify("nvim-autopairs not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- nvim-autopairs configuration
  --
  -- Upstream docs:
  -- - https://github.com/windwp/nvim-autopairs
  -- - `:help nvim-autopairs`
  --
  -- Auto-closes brackets/quotes/etc and handles smart deletion, smart wrap,
  -- and treesitter-aware insertion. Auto-binds itself in insert mode — no
  -- explicit keymap registration needed.

  local opts = {
    -- **enabled** (default: function(_) return true end): predicate to enable
    -- per buffer. Return false to disable in a buffer.
    enabled = function(_bufnr)
      return true
    end,

    -- **disable_filetype** (default: { "TelescopePrompt", "spectre_panel",
    -- "snacks_picker_input" }): filetypes where autopairs is silenced.
    disable_filetype = { "TelescopePrompt", "spectre_panel", "snacks_picker_input" },

    -- **disable_in_macro** (default: true): turn off while recording a macro
    -- to avoid mismatched replay.
    disable_in_macro = true,

    -- **disable_in_visualblock** (default: false): turn off in <C-v> mode.
    disable_in_visualblock = false,

    -- **disable_in_replace_mode** (default: true): turn off when in :R/r
    -- replace mode (otherwise replace would insert extra closers).
    disable_in_replace_mode = true,

    -- **ignored_next_char** (default: [=[[%w%%%'%[%"%.%`%$]]=]): when the
    -- character after the cursor matches this Lua pattern, the opener is
    -- inserted WITHOUT its closer (so you don't get `(|"foo"` from `(`).
    ignored_next_char = [=[[%w%%%'%[%"%.%`%$]]=],

    -- **enable_moveright** (default: true): pressing the closer when the
    -- cursor is already on it moves right instead of inserting a duplicate.
    enable_moveright = true,

    -- **enable_afterquote** (default: true): inserting `(` after a quote
    -- (`"hello "`) inserts the closing `)` even if the next-char rule above
    -- would normally block it.
    enable_afterquote = true,

    -- **enable_check_bracket_line** (default: true): don't insert closer if
    -- the line already has an unmatched closer.
    enable_check_bracket_line = true,

    -- **enable_bracket_in_quote** (default: true): allow brackets to be
    -- auto-paired even inside string literals.
    enable_bracket_in_quote = true,

    -- **enable_abbr** (default: false): trigger neovim :iabbr expansion on
    -- pair insertion (specialized; rarely needed).
    enable_abbr = false,

    -- **break_undo** (default: true): split undo-history before pair insertion
    -- so `u` doesn't undo your previous edit alongside the pair.
    break_undo = true,

    -- **check_ts** (default: false): use treesitter context to decide
    -- whether to pair. Off by default; turning on is heavier but smarter
    -- (e.g. won't pair `'` inside comments).
    check_ts = false,

    -- **map_bs** (default: true): rebind <BS> to delete BOTH halves of a
    -- pair when cursor is between them (e.g. `(|)` + <BS> → empty).
    map_bs = true,

    -- **map_c_h** (default: false): same as map_bs but for <C-h>.
    map_c_h = false,

    -- **map_c_w** (default: false): rebind <C-w> in insert mode to delete
    -- pair around cursor.
    map_c_w = false,

    -- **map_cr** (default: true): rebind <CR> so pressing Enter inside a
    -- pair (e.g. `{|}`) opens a new line and indents (`{\n  |\n}`).
    map_cr = true,

    -- **fast_wrap** (default: {} — disabled): when enabled, <M-e> wraps the
    -- text up to a chosen end-pattern with the opener you just typed.
    -- Useful pattern:
    --   fast_wrap = {
    --     map = "<M-e>",
    --     chars = { "{", "[", "(", '"', "'" },
    --     pattern = [=[[%'%"%>%]%)%}%,]]=],
    --     end_key = "$",
    --     before_key = "h",
    --     after_key = "l",
    --     cursor_pos_before = true,
    --     keys = "qwertyuiopzxcvbnmasdfghjkl",
    --     manual_position = true,
    --     highlight = "Search",
    --     highlight_grey = "Comment",
    --   }
    fast_wrap = {},
  }

  -- Local customization -------------------------------------------------------
  --
  -- Treesitter-aware pairing (`check_ts = true`) prevents pair insertion in
  -- comments and strings — small perf cost, big quality-of-life win for
  -- Lua / Go / Python / YAML. Our treesitter parsers cover these languages.
  opts.check_ts = true

  npairs.setup(opts)

  -- blink.cmp integration: when an autocompletion is accepted that ends in
  -- "(", insert the closing ")". Blink exposes its own hook; we tie into it
  -- only if blink is installed.
  --
  -- (Upstream nvim-autopairs ships a `nvim-cmp` integration helper; for
  -- blink we rely on blink's `completion.accept.auto_brackets.enabled = true`
  -- which is already on by default in plugins/blink-cmp.lua.)
end

return M
