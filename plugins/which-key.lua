local M = {}

function M.setup()
  local ok, wk = pcall(require, "which-key")
  if not ok then
    vim.notify("which-key.nvim not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- which-key.nvim configuration
  --
  -- Upstream docs:
  -- - https://github.com/folke/which-key.nvim
  -- - `:help which-key`
  -- - `:WhichKey` to manually trigger the popup
  -- - `:checkhealth which-key`
  --
  -- which-key displays a floating popup with available keybindings as you type
  -- a key chord. It indexes existing `vim.keymap.set` calls automatically and
  -- requires no per-keymap registration — though groups (labels for prefixes
  -- like `<leader>g` = "git") are nice-to-have and registered in the Local
  -- customization block below.
  --
  -- This file documents the full v3 default config surface. See:
  -- https://github.com/folke/which-key.nvim#%EF%B8%8F-configuration

  local opts = {
    -- **preset** (default: "classic"): visual style of the popup.
    -- - "classic" : original which-key look (rows of "<key> -> <desc>").
    -- - "modern"  : nicer typography, taller window.
    -- - "helix"   : Helix-editor-inspired condensed layout.
    preset = "modern",

    -- **delay** (default: function returning 0 for plugins, 200 otherwise):
    -- ms to wait before showing the popup after the trigger key is pressed.
    -- Tweak to taste: shorter feels snappier, longer avoids popups on fast typists.
    delay = function(ctx)
      return ctx.plugin and 0 or 200
    end,

    -- **filter** (default: function returning true): predicate used to decide
    -- whether a mapping is shown in the popup. Default = show everything.
    filter = function(_mapping)
      return true
    end,

    -- **spec** (default: {}): list of mapping/group definitions added at setup.
    -- We register groups (`{ <prefix>, group = "<label>" }`) in the local
    -- customization block at the bottom of this file.
    spec = {},

    -- **notify** (default: true): emit a vim.notify warning when which-key
    -- detects a duplicate mapping spec.
    notify = true,

    -- **triggers** (default: { { "<auto>", mode = "nxso" } }): which key sequences
    -- trigger the popup. "<auto>" auto-discovers triggers from existing maps.
    triggers = {
      { "<auto>", mode = "nxso" },
    },

    -- **defer** (default: function based on visual/block mode): predicate for
    -- whether the popup should be deferred (e.g. avoid triggering inside
    -- counted operators like `3d` until the operator is complete).
    defer = function(ctx)
      return ctx.mode == "V" or ctx.mode == "<C-V>"
    end,

    -- **plugins** (default: see upstream): which built-in plugins are enabled.
    -- These add popups for marks, registers, spelling suggestions, and key presets.
    plugins = {
      marks = true, -- show marks on ' and `
      registers = true, -- show registers on " in normal / <C-r> in insert
      spelling = {
        enabled = true, -- popup with spelling suggestions on z=
        suggestions = 20,
      },
      presets = {
        operators = true, -- preset popups for d, y, c, ...
        motions = true, -- preset popups for f, F, t, T
        text_objects = true, -- preset popups for i, a
        windows = true, -- preset popups for <C-w>
        nav = true, -- preset popups for next/prev navigation
        z = true, -- preset popups for fold-related z*
        g = true, -- preset popups for g*
      },
    },

    -- **win** (default: see upstream): popup window appearance/behavior.
    win = {
      -- **no_overlap** (default: true): avoid overlapping the cursor.
      no_overlap = true,
      -- **padding** (default: { 1, 2 }): { vertical, horizontal } padding.
      padding = { 1, 2 },
      -- **title** (default: true): show "WhichKey" in window title.
      title = true,
      -- **title_pos** (default: "center"): title position.
      title_pos = "center",
      -- **zindex** (default: 1000): nvim_open_win zindex.
      zindex = 1000,
      -- **wo** (default: {}): window-local options applied to the popup.
      wo = {
        winblend = 0, -- 0 = opaque; raise to 10-30 for slight transparency
      },
    },

    -- **layout** (default: see upstream): visual layout of the rows.
    layout = {
      width = { min = 20 }, -- min column width
      spacing = 3, -- columns between key and description
    },

    -- **keys** (default: see upstream): which-key's own popup keymaps.
    keys = {
      scroll_down = "<c-d>", -- scroll the description column down
      scroll_up = "<c-u>", -- scroll the description column up
    },

    -- **sort** (default: { "local", "order", "group", "alphanum", "mod" }):
    -- ordering rules applied to keys in the popup.
    sort = { "local", "order", "group", "alphanum", "mod" },

    -- **expand** (default: 0): expand groups when popup has <= N entries.
    expand = 0,

    -- **replace** (default: see upstream): key/desc replacement rules used
    -- to make popup entries readable (e.g. `<Space>` -> "SPC").
    replace = {
      key = {
        function(key)
          return require("which-key.view").format(key)
        end,
      },
      desc = {
        { "<Plug>%(?(.*)%)?", "%1" },
        { "^%+", "" },
        { "<[cC]md>", "" },
        { "<[cC][rR]>", "" },
        { "<[sS]ilent>", "" },
        { "^lua%s+", "" },
        { "^call%s+", "" },
        { "^:%s*", "" },
      },
    },

    -- **icons** (default: see upstream): icon set for popup decorations.
    icons = {
      breadcrumb = "»", -- separator between prefixes
      separator = "➜", -- separator between key and label
      group = "+", -- prefix shown before group names
      ellipsis = "…",
      -- **mappings** (default: true): use icons for common mappings.
      mappings = true,
      -- **rules** (default: see upstream): icon rules per pattern (icon mapping).
      rules = {},
      -- **colors** (default: true): apply highlights to icons.
      colors = true,
      -- **keys** (default: see upstream): icons for special keys (<Up>, <CR>, etc).
      keys = {},
    },

    -- **show_help** (default: true): show the "?" key help footer in the popup.
    show_help = true,

    -- **show_keys** (default: true): show the typed key sequence in the popup.
    show_keys = true,

    -- **disable** (default: { ft = {}, bt = {} }): filetypes / buftypes where
    -- the popup should never appear.
    disable = {
      ft = {},
      bt = {},
    },

    -- **debug** (default: false): print diagnostic info to :messages.
    debug = false,
  }

  -- Local customization -------------------------------------------------------
  --
  -- Register group labels so the popup shows e.g. "<leader>s + search/grep"
  -- instead of just listing the leaf bindings. These are pure labels — they
  -- do nothing on their own.
  opts.spec = {
    { "<leader>b", group = "buffers" },
    { "<leader>e", group = "explorer" },
    { "<leader>g", group = "git" },
    { "<leader>m", group = "markdown" },
    { "<leader>s", group = "search/find" },
    { "<leader>x", group = "diagnostics/list" },
    { "<leader>c", group = "code/lsp" },
  }

  wk.setup(opts)
end

return M
