local M = {}

function M.setup()
  local ok, gs = pcall(require, "gitsigns")
  if not ok then
    vim.notify("gitsigns.nvim not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- gitsigns.nvim configuration
  --
  -- Upstream docs:
  -- - https://github.com/lewis6991/gitsigns.nvim
  -- - `:help gitsigns`
  -- - `:Gitsigns` (master command — `:Gitsigns toggle_current_line_blame`, etc.)
  -- - `:checkhealth gitsigns`
  --
  -- gitsigns puts a diff indicator in the sign column for every changed line,
  -- adds hunk-level operations (stage / reset / preview / nav) and an inline
  -- blame virtual-text mode. It auto-attaches to any buffer inside a git repo.
  --
  -- Per-buffer keymaps (the `]c` / `[c` hunk nav and the `<leader>g*` hunk
  -- ops) live in `common/keymaps.lua` under `plug_enabled("gitsigns.nvim")`
  -- so the keymap budget is visible in one place.

  local opts = {
    -- **signs** (default: see below): icons drawn in the sign column for
    -- each kind of change on **unstaged** lines.
    signs = {
      add = { text = "┃" },
      change = { text = "┃" },
      delete = { text = "_" },
      topdelete = { text = "‾" },
      changedelete = { text = "~" },
      untracked = { text = "┆" },
    },

    -- **signs_staged** (default: same shapes as `signs`): icons drawn for
    -- changes that are already staged. Customize to differentiate visually.
    signs_staged = {
      add = { text = "┃" },
      change = { text = "┃" },
      delete = { text = "_" },
      topdelete = { text = "‾" },
      changedelete = { text = "~" },
      untracked = { text = "┆" },
    },

    -- **signs_staged_enable** (default: true): when true, signs_staged shows
    -- staged-change signs in addition to unstaged ones.
    signs_staged_enable = true,

    -- **signcolumn** (default: true): show the sign column. Disable if you
    -- prefer `numhl`/`linehl` only.
    signcolumn = true,

    -- **numhl** (default: false): highlight line numbers per change kind.
    numhl = false,

    -- **linehl** (default: false): highlight the whole line per change kind.
    linehl = false,

    -- **word_diff** (default: false): inline character-level diff inside
    -- changed lines (slower; useful for prose / config).
    word_diff = false,

    -- **watch_gitdir** (default: { follow_files = true }): watch .git for
    -- external changes (rebases, commits made in another terminal).
    watch_gitdir = {
      follow_files = true,
    },

    -- **auto_attach** (default: true): attach automatically when opening a
    -- buffer inside a git repo.
    auto_attach = true,

    -- **attach_to_untracked** (default: false): also draw signs for untracked
    -- files. Off by default to keep gutters clean for new scratch files.
    attach_to_untracked = false,

    -- **current_line_blame** (default: false): inline virtual-text "author,
    -- relative-time - summary" on the current line. Toggle on demand via
    -- `:Gitsigns toggle_current_line_blame`.
    current_line_blame = false,

    -- **current_line_blame_opts** (default: see below): tuning for the blame
    -- virtual text when current_line_blame is on.
    current_line_blame_opts = {
      virt_text = true,
      virt_text_pos = "eol", -- "eol" | "overlay" | "right_align"
      delay = 1000, -- ms before the blame text appears after cursor stops
      ignore_whitespace = false,
      virt_text_priority = 100,
      use_focus = true, -- only render in the focused window
    },

    -- **current_line_blame_formatter** (default: '<author>, <author_time:%R> - <summary>'):
    -- Lua format string or function used to render the inline blame.
    current_line_blame_formatter = "<author>, <author_time:%R> - <summary>",

    -- **blame_formatter** (default: nil): formatter for the full `:Gitsigns blame`
    -- buffer. nil = upstream default.
    blame_formatter = nil,

    -- **sign_priority** (default: 6): vim sign priority. Lower = drawn below
    -- LSP diagnostic signs.
    sign_priority = 6,

    -- **update_debounce** (default: 100): ms before reacting to buffer
    -- changes; raise on slow disks.
    update_debounce = 100,

    -- **status_formatter** (default: nil): function(status) -> string used to
    -- build the `b:gitsigns_status` summary (consumed by lualine).
    status_formatter = nil,

    -- **max_file_length** (default: 40000): files larger than this many lines
    -- are skipped entirely.
    max_file_length = 40000,

    -- **preview_config** (default: see below): nvim_open_win() config for
    -- the `preview_hunk` floating window.
    preview_config = {
      style = "minimal",
      relative = "cursor",
      row = 0,
      col = 1,
    },

    -- **on_attach** (default: nil): callback invoked when gitsigns attaches
    -- to a buffer. Useful for buffer-local keymaps when you want them only
    -- in git-tracked files; we keep mapping in common/keymaps.lua instead.
    on_attach = nil,
  }

  -- Local customization -------------------------------------------------------
  --
  -- No overrides — upstream defaults are well-tuned for DevOps work. If you
  -- want inline blame always-on, flip `current_line_blame = true` here.

  gs.setup(opts)
end

return M
