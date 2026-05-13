local M = {}

function M.setup()
  vim.opt.termguicolors = true

  local ok, bufferline = pcall(require, "bufferline")
  if not ok then
    vim.notify("bufferline not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- bufferline.nvim configuration
  --
  -- Upstream docs:
  -- - https://github.com/akinsho/bufferline.nvim
  -- - `:help bufferline-configuration`
  --
  -- This config starts from upstream defaults (documented in
  -- `lua/bufferline/config.lua`) and then applies our customizations below.

  local opts = {
    options = {
      -- **mode** (default: "buffers"):
      -- - "buffers": show listed buffers
      -- - "tabs": show tabpages only
      mode = "buffers",

      -- **themable** (default: true): allow external highlight overrides.
      themable = true,

      -- **style_preset** (default: nil): determines default highlight styling.
      -- You can set this to one of:
      -- - bufferline.style_preset.default
      -- - bufferline.style_preset.minimal
      -- - bufferline.style_preset.no_bold
      -- - bufferline.style_preset.no_italic
      -- Leave nil to use the upstream default styling.
      style_preset = nil,

      -- **numbers** (default: "none"):
      -- - "none" | "ordinal" | "buffer_id" | "both" | function(opts) -> string
      numbers = "none",

      -- **buffer_close_icon** (default: ""): icon on each buffer tab.
      buffer_close_icon = "",

      -- **modified_icon** (default: "●"): shown when buffer has changes.
      modified_icon = "●",

      -- **close_icon** (default: ""): icon for the global close button.
      close_icon = "",

      -- **close_command** (default: "bdelete! %d"): close buffer action.
      close_command = "bdelete! %d",

      -- **left_mouse_command** (default: "buffer %d"): go to buffer.
      left_mouse_command = "buffer %d",

      -- **right_mouse_command** (default: "bdelete! %d"): close buffer.
      right_mouse_command = "bdelete! %d",

      -- **middle_mouse_command** (default: nil): optional middle click action.
      middle_mouse_command = nil,

      -- **indicator** (default: { icon = '▎', style = "icon" }):
      -- - style: "icon" | "underline" | "none"
      indicator = {
        icon = "▎",
        style = "icon",
      },

      -- **left_trunc_marker/right_trunc_marker** (defaults: ""/""):
      -- Shown when the bufferline is truncated.
      left_trunc_marker = "",
      right_trunc_marker = "",

      -- **separator_style** (default: "thin"):
      -- - "thin" | "thick" | "slant" | "slope" | "padded_slant" | "padded_slope"
      -- - or { left_sep, right_sep }
      separator_style = "thin",

      -- **name_formatter** (default: nil): function(buf) -> string to rename tabs.
      name_formatter = nil,

      -- **truncate_names** (default: true): truncate long names.
      truncate_names = true,

      -- **tab_size** (default: 18): minimum tab size.
      tab_size = 18,

      -- **max_name_length** (default: 18): max filename length.
      max_name_length = 18,

      -- **color_icons** (default: true): apply devicons highlight colors.
      color_icons = true,

      -- **show_buffer_icons** (default: true): show filetype icons.
      show_buffer_icons = true,

      -- **show_buffer_close_icons** (default: true): show per-buffer close icons.
      show_buffer_close_icons = true,

      -- **get_element_icon** (default: nil): custom icon getter.
      get_element_icon = nil,

      -- **show_close_icon** (default: true): show the global close icon.
      show_close_icon = true,

      -- **show_tab_indicators** (default: true): show tab indicators.
      show_tab_indicators = true,

      -- **show_duplicate_prefix** (default: true): show dedup prefix.
      show_duplicate_prefix = true,

      -- **duplicates_across_groups** (default: true): detect duplicates across groups.
      duplicates_across_groups = true,

      -- **enforce_regular_tabs** (default: false): fixed-width tabs (disables dedup).
      enforce_regular_tabs = false,

      -- **always_show_bufferline** (default: true): keep visible with one buffer.
      always_show_bufferline = true,

      -- **auto_toggle_bufferline** (default: true): hide/show automatically.
      auto_toggle_bufferline = true,

      -- **persist_buffer_sort** (default: true): keep custom sort order.
      persist_buffer_sort = true,

      -- **move_wraps_at_ends** (default: false): wrap cycle commands at ends.
      move_wraps_at_ends = false,

      -- **max_prefix_length** (default: 15): prefix length when deduplicating.
      max_prefix_length = 15,

      -- **sort_by** (default: "id"):
      -- - "id" | "insert_at_end" | "insert_after_current" | "extension" | "directory"
      -- - "relative_directory" | "tabs" | function(buf_a, buf_b) -> boolean
      sort_by = "insert_at_end",

      -- **diagnostics** (default: false): show diagnostics indicators.
      -- - false | "nvim_lsp" | "coc"
      diagnostics = false,

      -- **diagnostics_indicator** (default: nil): custom text for diagnostics.
      diagnostics_indicator = nil,

      -- **diagnostics_update_in_insert** (default: true): legacy behavior for "coc".
      -- For Neovim diagnostics, prefer `vim.diagnostic.config({ update_in_insert = true })`.
      -- NOTE: Setting this to true together with `diagnostics = "nvim_lsp"`
      -- triggers a deprecation warning in recent bufferline versions.
      -- Keep it false here; control "update in insert" via:
      --   vim.diagnostic.config({ update_in_insert = true })
      diagnostics_update_in_insert = false,

      -- **diagnostics_update_on_event** (default: true): update when diagnostics change.
      diagnostics_update_on_event = true,

      -- **offsets** (default: {}): reserve space for sidebar-style windows.
      offsets = {},

      -- **groups** (default: { items = {}, options = { toggle_hidden_on_enter = true } }):
      groups = {
        items = {},
        options = {
          toggle_hidden_on_enter = true,
        },
      },

      -- **hover** (default: { enabled = false, reveal = {}, delay = 200 })
      -- Requires `:set mousemoveevent`.
      hover = {
        enabled = false,
        reveal = {},
        delay = 200,
      },

      -- **debug** (default: { logging = false })
      debug = {
        logging = false,
      },

      -- **pick** (default: alphabet includes upper/lower/digits)
      pick = {
        alphabet = "abcdefghijklmopqrstuvwxyzABCDEFGHIJKLMOPQRSTUVWXYZ1234567890",
      },
    },

    -- **highlights** (default: derived from the current colorscheme):
    -- Defaults depend on your colorscheme; bufferline derives them automatically.
    -- To override, set a table of highlight groups here. See `:help bufferline-highlights`.
    highlights = function(defaults)
      return defaults.highlights
    end,
  }

  -- Local customization -------------------------------------------------------
  --
  -- Your current choices (keep behavior consistent with your existing config):
  opts.options.style_preset = bufferline.style_preset.minimal
  opts.options.diagnostics = "nvim_lsp"
  opts.options.show_close_icon = false

  bufferline.setup(opts)
end

return M
