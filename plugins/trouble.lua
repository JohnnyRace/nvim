local M = {}

function M.setup()
  local ok, trouble = pcall(require, "trouble")
  if not ok then
    vim.notify("trouble.nvim not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- trouble.nvim configuration (v3 API)
  --
  -- Upstream docs:
  -- - https://github.com/folke/trouble.nvim
  -- - `:help trouble`
  -- - `:Trouble` (master command — `:Trouble diagnostics`, `:Trouble symbols`, ...)
  --
  -- trouble.nvim turns the quickfix-like surfaces (workspace diagnostics, LSP
  -- references, document/workspace symbols, loclist, quickfix) into a single
  -- consistent split panel with preview, grouping and folding. v3 introduced
  -- the new "modes" abstraction — each mode is a saved view config.

  local opts = {
    -- **auto_close** (default: false): close the panel when its list becomes
    -- empty (e.g. all diagnostics resolved).
    auto_close = false,

    -- **auto_open** (default: false): open the panel automatically when its
    -- source produces items (e.g. on first diagnostic).
    auto_open = false,

    -- **auto_preview** (default: true): show preview of the focused item.
    auto_preview = true,

    -- **auto_refresh** (default: true): refresh the list when the source
    -- changes (diagnostics update, LSP results update).
    auto_refresh = true,

    -- **auto_jump** (default: false): jump to the location automatically when
    -- there's only one result.
    auto_jump = false,

    -- **focus** (default: false): move cursor into the Trouble window on open.
    -- Set true if you prefer keyboard-first interaction.
    focus = false,

    -- **restore** (default: true): re-open last view when toggled back on.
    restore = true,

    -- **follow** (default: true): keep the Trouble cursor in sync with the
    -- file cursor (highlight matching item).
    follow = true,

    -- **indent_guides** (default: true): draw indent guides between hierarchy
    -- levels (e.g. file -> diagnostic).
    indent_guides = true,

    -- **max_items** (default: 200): hard cap on visible items per source.
    max_items = 200,

    -- **multiline** (default: true): allow items to wrap to multiple lines.
    multiline = true,

    -- **pinned** (default: false): keep the panel open across mode switches.
    pinned = false,

    -- **warn_no_results** (default: true): notify on opening an empty view.
    warn_no_results = true,

    -- **open_no_results** (default: false): still open the panel when empty.
    open_no_results = false,

    -- **win** (default: {}): nvim_open_win()-style options for the panel.
    -- Empty = use the split defaults from the mode.
    win = {},

    -- **preview** (default: { type = "main", scratch = true }): preview
    -- behaviour. "main" opens the file in the main window; "split" opens
    -- a preview split inside Trouble; "float" opens a floating window.
    preview = {
      type = "main",
      scratch = true, -- use scratch buffer for preview
    },

    -- **throttle** (default: see upstream): debounce intervals (ms) for
    -- internal updates. Tune up if Trouble feels jittery on huge result lists.
    throttle = {
      refresh = 20,
      update = 10,
      render = 10,
      follow = 100,
      preview = { ms = 100, debounce = true },
    },

    -- **keys** (default: see upstream): keymaps inside the Trouble window.
    -- Leave at defaults to match upstream documentation. Customize per-key
    -- by setting `keys["<key>"] = "<action>"`.
    keys = {
      ["?"] = "help",
      r = "refresh",
      R = "toggle_refresh",
      q = "close",
      o = "jump_close",
      ["<esc>"] = "cancel",
      ["<cr>"] = "jump",
      ["<2-leftmouse>"] = "jump",
      ["<c-s>"] = "jump_split",
      ["<c-v>"] = "jump_vsplit",
      gK = "jump_only", -- jump without closing
      K = "preview", -- explicit preview (top of file)
      P = "toggle_preview",
      p = "preview",
      zo = "fold_open",
      zO = "fold_open_recursive",
      zc = "fold_close",
      zC = "fold_close_recursive",
      za = "fold_toggle",
      zA = "fold_toggle_recursive",
      zm = "fold_more",
      zM = "fold_close_all",
      zr = "fold_reduce",
      zR = "fold_open_all",
      zx = "fold_update",
      zX = "fold_update_all",
      zn = "fold_disable",
      zN = "fold_enable",
      zi = "fold_toggle_enable",
      ["s"] = { action = "jump_split", desc = "Jump (split)" },
      ["v"] = { action = "jump_vsplit", desc = "Jump (vsplit)" },
    },

    -- **modes** (default: built-in set): named view configurations.
    -- Built-ins include: diagnostics, symbols, lsp_definitions,
    -- lsp_references, lsp_implementations, lsp_type_definitions, qflist,
    -- loclist, fzf, fzf_files, telescope, telescope_files, snacks. You can
    -- add/override here — most users keep upstream defaults.
    modes = {},

    -- **icons** (default: see upstream): indent symbols and kind icons used
    -- by the panel. Leave at defaults unless you use a non-nerd-font.
    icons = {
      indent = {
        top = "│ ",
        middle = "├╴",
        last = "└╴",
        fold_open = " ",
        fold_closed = " ",
        ws = "  ",
      },
      folder_closed = " ",
      folder_open = " ",
      kinds = {
        Array = " ",
        Boolean = "󰨙 ",
        Class = " ",
        Constant = "󰏿 ",
        Constructor = " ",
        Enum = " ",
        EnumMember = " ",
        Event = " ",
        Field = " ",
        File = " ",
        Function = "󰊕 ",
        Interface = " ",
        Key = " ",
        Method = "󰊕 ",
        Module = " ",
        Namespace = "󰦮 ",
        Null = " ",
        Number = "󰎠 ",
        Object = " ",
        Operator = " ",
        Package = " ",
        Property = " ",
        String = " ",
        Struct = "󰆼 ",
        TypeParameter = " ",
        Variable = "󰀫 ",
      },
    },
  }

  -- Local customization -------------------------------------------------------
  --
  -- No overrides — upstream defaults are well-tuned. Adjust here later if
  -- you want the panel to auto-jump when there's a single match
  -- (`auto_jump = true`) or to grab focus on open (`focus = true`).

  trouble.setup(opts)
end

return M
