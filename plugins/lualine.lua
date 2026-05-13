local M = {}

function M.setup()
  local ok, lualine = pcall(require, "lualine")
  if not ok then
    vim.notify("lualine.nvim not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- lualine.nvim configuration
  --
  -- Upstream docs:
  -- - https://github.com/nvim-lualine/lualine.nvim
  -- - `:help lualine`
  -- - `:help lualine-Component-specific-options`
  --
  -- lualine renders the statusline (and optionally tabline/winbar) by
  -- composing "components" inside named sections (a, b, c, x, y, z) — left to
  -- right. Each component can be a built-in name (string) or a table with
  -- options. The default sections cover mode/branch/diagnostics/filename/
  -- encoding/filetype/progress/location and are what most users want.

  local opts = {
    -- **options** (default: see below): global presentation knobs.
    options = {
      -- **icons_enabled** (default: true): use devicons in the statusline.
      icons_enabled = true,

      -- **theme** (default: "auto"): "auto" picks based on colorscheme; can
      -- also be a theme name ("tokyonight", "gruvbox") or a custom table.
      theme = "auto",

      -- **component_separators** (default: { left = '', right = '' }):
      -- separators between components within a section (powerline glyphs).
      component_separators = { left = "", right = "" },

      -- **section_separators** (default: { left = '', right = '' }):
      -- separators between adjacent sections.
      section_separators = { left = "", right = "" },

      -- **disabled_filetypes** (default: { statusline = {}, winbar = {} }):
      -- filetypes where statusline / winbar are hidden.
      disabled_filetypes = {
        statusline = {},
        winbar = {},
      },

      -- **ignore_focus** (default: {}): filetypes that should not toggle the
      -- "focused" highlight when entered.
      ignore_focus = {},

      -- **always_divide_middle** (default: true): keep the divider between
      -- `c` and `x` even if one side is empty.
      always_divide_middle = true,

      -- **always_show_tabline** (default: true): keep the tabline visible
      -- even with a single tab (only matters if `tabline = {...}` is set).
      always_show_tabline = true,

      -- **globalstatus** (default: false): one statusline at the bottom of
      -- the screen instead of per-window. Recommended on Neovim 0.7+.
      globalstatus = true,

      -- **refresh** (default: see below): poll intervals (ms) per surface.
      refresh = {
        statusline = 1000,
        tabline = 1000,
        winbar = 1000,
        refresh_time = 16, -- frame budget; rarely worth tuning
        events = {
          "WinEnter",
          "BufEnter",
          "BufWritePost",
          "SessionLoadPost",
          "FileChangedShellPost",
          "VimResized",
          "Filetype",
          "CursorMoved",
          "CursorMovedI",
          "ModeChanged",
        },
      },
    },

    -- **sections** (default: see below): components in each section for the
    -- ACTIVE window's statusline.
    sections = {
      lualine_a = { "mode" },
      lualine_b = { "branch", "diff", "diagnostics" },
      lualine_c = { "filename" },
      lualine_x = { "encoding", "fileformat", "filetype" },
      lualine_y = { "progress" },
      lualine_z = { "location" },
    },

    -- **inactive_sections** (default: see below): components shown in
    -- NON-focused windows. Stripped-down by default.
    inactive_sections = {
      lualine_a = {},
      lualine_b = {},
      lualine_c = { "filename" },
      lualine_x = { "location" },
      lualine_y = {},
      lualine_z = {},
    },

    -- **tabline** (default: {}): components rendered as the tabline. Empty
    -- = use Neovim default (or bufferline.nvim, which renders its own tabline).
    tabline = {},

    -- **winbar** (default: {}): components rendered as the winbar for the
    -- ACTIVE window. Empty by default. dropbar.nvim owns the winbar in this
    -- config, so leave empty here to avoid double-rendering.
    winbar = {},

    -- **inactive_winbar** (default: {}): winbar for non-focused windows.
    inactive_winbar = {},

    -- **extensions** (default: {}): drop-in component bundles for specific
    -- buffer types ("quickfix", "fugitive", "fzf", "lazy", "man", "mason",
    -- "neo-tree", "nvim-dap-ui", "nvim-tree", "oil", "overseer", "quickfix",
    -- "symbols-outline", "toggleterm", "trouble").
    extensions = {},
  }

  -- Local customization -------------------------------------------------------
  --
  -- DevOps-flavored components:
  -- - filename with relative path (more useful in deep Terraform repos)
  -- - LSP server names visible in section X so you can tell at a glance
  --   which servers attached (gopls / pyright / terraformls / yamlls)
  -- - searchcount in section Y so `/foo` results stay visible after `<Esc>`
  -- - extensions for trouble + fzf-lua + quickfix
  opts.sections.lualine_c = {
    {
      "filename",
      path = 1, -- 0=just name, 1=relative path, 2=abs path, 3=abs w/tilde, 4=name + parent
      symbols = {
        modified = "●",
        readonly = "",
        unnamed = "[No Name]",
        newfile = "[New]",
      },
    },
  }
  opts.sections.lualine_x = {
    {
      function()
        local clients = vim.lsp.get_clients({ bufnr = 0 })
        if #clients == 0 then
          return ""
        end
        local names = {}
        for _, c in ipairs(clients) do
          table.insert(names, c.name)
        end
        return " " .. table.concat(names, ",")
      end,
      cond = function()
        return #vim.lsp.get_clients({ bufnr = 0 }) > 0
      end,
    },
    "encoding",
    "fileformat",
    "filetype",
  }
  opts.sections.lualine_y = { "searchcount", "progress" }
  opts.extensions = { "trouble", "fzf", "quickfix" }

  lualine.setup(opts)
end

return M
