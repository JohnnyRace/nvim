local M = {}

function M.setup()
  -- Theme configuration
  --
  -- This config supports multiple colorschemes. We keep the setup in one place
  -- so it's easy to switch later.
  --
  -- Choose your colorscheme by setting this before loading the theme:
  --   vim.g.colorscheme = "tokyonight" -- default (dark)
  --   vim.g.colorscheme = "cyberdream" -- default (dark)
  --   vim.g.colorscheme = "material"
  --
  -- If both themes are installed, the selected `vim.g.colorscheme` wins.
  -- If only one is installed, we'll fall back automatically.
  --
  -- Upstream docs:
  -- - TokyoNight: https://github.com/folke/tokyonight.nvim
  -- - Cyberdream: https://github.com/scottmckendry/cyberdream.nvim
  -- - Material:   https://github.com/marko-cerovac/material.nvim
  --

  vim.g.colorscheme = vim.g.colorscheme or "tokyonight"

  -- Prefer cyberdream (dark) by default.
  local tokyonight_ok, tokyonight = pcall(require, "tokyonight")
  local cyberdream_ok, cyberdream = pcall(require, "cyberdream")
  local material_ok, material = pcall(require, "material")

  local function setup_tokyonight()
    -- Full default configuration (copied from upstream README) with comments.
    -- You can edit any option later without needing to look it up.
    --
    -- Upstream docs:
    -- - https://github.com/folke/tokyonight.nvim
    --
    -- NOTE: TokyoNight must be configured BEFORE loading the colorscheme.
    vim.o.background = "dark"

    tokyonight.setup({
      -- The theme comes in four styles: "storm", "moon", "night", and "day".
      -- The user asked for the "tokyo-night" default colorscheme, so we pick "night".
      style = "night",

      -- The theme is used when the background is set to light.
      light_style = "day",

      -- Enable this to disable setting the background color.
      transparent = false,

      -- Configure the colors used when opening a `:terminal` in Neovim.
      terminal_colors = true,

      styles = {
        -- Style to be applied to different syntax groups.
        -- Value is any valid attr-list value for `:help nvim_set_hl`.
        comments = { italic = true },
        keywords = { italic = true },
        functions = {},
        variables = {},

        -- Background styles. Can be "dark", "transparent" or "normal".
        sidebars = "dark", -- style for sidebars
        floats = "dark", -- style for floating windows
      },

      -- Adjust brightness of Day style. Number between 0 and 1.
      day_brightness = 0.3,

      -- Dims inactive windows.
      dim_inactive = false,

      -- When true, section headers in the lualine theme will be bold.
      lualine_bold = false,

      -- You can override specific color groups to use other groups or a hex color.
      -- Function will be called with a ColorScheme table.
      on_colors = function(_colors) end,

      -- You can override specific highlights to use other groups or a hex color.
      -- Function will be called with a Highlights and ColorScheme table.
      on_highlights = function(_highlights, _colors) end,

      -- When set to true, the theme will be cached for better performance.
      cache = true,

      ---@type table<string, boolean|{enabled:boolean}>
      plugins = {
        -- enable all plugins when not using lazy.nvim
        -- set to false to manually enable/disable plugins
        all = package.loaded.lazy == nil,
        -- uses your plugin manager to automatically enable needed plugins
        -- currently only lazy.nvim is supported
        auto = true,
        -- add any plugins here that you want to enable
        -- for all possible plugins, see:
        --   * https://github.com/folke/tokyonight.nvim/tree/main/lua/tokyonight/groups
        -- telescope = true,
      },
    })

    local ok = pcall(vim.cmd.colorscheme, "tokyonight-night")
    if not ok then
      vim.notify("colorscheme 'tokyonight-night' not found (run :PlugInstall)", vim.log.levels.WARN)
    end
  end

  local function setup_cyberdream()
    -- Full default configuration (copied from upstream README) with comments.
    -- You can edit any option later without needing to look it up.
    --
    -- We want the dark theme. Cyberdream uses `variant = "default"` for dark.
    -- (The "light" variant is `variant = "light"`).
    vim.o.background = "dark"

    cyberdream.setup({
      -- Set light or dark variant
      variant = "default", -- use "light" for the light variant. Also accepts "auto" to set dark or light colors based on the current value of `vim.o.background`

      -- Enable transparent background
      transparent = false,

      -- Reduce the overall saturation of colours for a more muted look
      saturation = 1, -- accepts a value between 0 and 1. 0 will be fully desaturated (greyscale) and 1 will be the full color (default)

      -- Enable italics comments
      italic_comments = false,

      -- Replace all fillchars with ' ' for the ultimate clean look
      hide_fillchars = false,

      -- Apply a modern borderless look to pickers like Telescope, Snacks Picker & Fzf-Lua
      borderless_pickers = false,

      -- Set terminal colors used in `:terminal`
      terminal_colors = true,

      -- Improve start up time by caching highlights. Generate cache with :CyberdreamBuildCache and clear with :CyberdreamClearCache
      cache = false,

      -- Override highlight groups with your own colour values
      highlights = {
        -- Highlight groups to override, adding new groups is also possible
        -- See `:h highlight-groups` for a list of highlight groups or run `:hi` to see all groups and their current values
        --
        -- Example:
        -- Comment = { fg = "#696969", bg = "NONE", italic = true },
      },

      -- Override a highlight group entirely using the built-in colour palette
      overrides = function(colors) -- NOTE: This function nullifies the `highlights` option
        -- Example:
        -- return {
        --   Comment = { fg = colors.green, bg = "NONE", italic = true },
        --   ["@property"] = { fg = colors.magenta, bold = true },
        -- }
        return {}
      end,

      -- Override colors
      colors = {
        -- For a list of colors see `lua/cyberdream/colours.lua`

        -- Override colors for both light and dark variants
        -- Example:
        -- bg = "#000000",
        -- green = "#00ff00",

        -- If you want to override colors for light or dark variants only, use the following format:
        dark = {
          -- Example:
          -- magenta = "#ff00ff",
          -- fg = "#eeeeee",
        },
        light = {
          -- Example:
          -- red = "#ff5c57",
          -- cyan = "#5ef1ff",
        },
      },

      -- Disable or enable colorscheme extensions
      extensions = {
        telescope = true,
        notify = true,
        mini = true,
        -- The upstream config supports many more extensions; keep defaults here.
        -- You can turn them on/off later if you install those plugins.
      },
    })

    local ok = pcall(vim.cmd.colorscheme, "cyberdream")
    if not ok then
      vim.notify("colorscheme 'cyberdream' not found (run :PlugInstall)", vim.log.levels.WARN)
    end
  end

  local function setup_material()
    -- material.nvim supports multiple "styles". Pick one via `vim.g.material_style`
    -- before applying the colorscheme.
    vim.g.material_style = vim.g.material_style or "palenight"

    material.setup({
      contrast = {
        terminal = false, -- Contrast background for built-in terminal buffers
        sidebars = false, -- Contrast background for sidebar-like windows
        floating_windows = false, -- Contrast background for floating windows
        cursor_line = false, -- Darker background for CursorLine
        lsp_virtual_text = false, -- Contrast background for LSP virtual text
        non_current_windows = false, -- Contrast background for non-current windows
        filetypes = {}, -- List of filetypes that should use contrast background
      },

      styles = {
        -- Add styles like bold/italic/underline to syntax groups.
        -- Examples:
        -- comments = { italic = true }
        -- keywords = { underline = true }
        comments = {},
        strings = {},
        keywords = {},
        functions = {},
        variables = {},
        operators = {},
        types = {},
      },

      plugins = {
        -- Uncomment the plugins you use to get extra highlight groups.
        -- Available plugins (upstream list):
        -- "blink", "coc", "colorful-winsep", "dap", "dashboard", "eyeliner",
        -- "fidget", "flash", "gitsigns", "harpoon", "hop", "illuminate",
        -- "indent-blankline", "lspsaga", "mini", "neo-tree", "neogit",
        -- "neorg", "neotest", "noice", "nvim-cmp", "nvim-navic",
        -- "nvim-notify", "nvim-tree", "nvim-web-devicons",
        -- "rainbow-delimiters", "sneak", "telescope", "trouble", "which-key",
      },

      disable = {
        colored_cursor = false, -- Disable the colored cursor
        borders = false, -- Disable borders between vertical splits
        background = false, -- Do not set background (use terminal background)
        term_colors = false, -- Do not set terminal colors
        eob_lines = false, -- Hide end-of-buffer lines (~)
      },

      high_visibility = {
        lighter = false, -- Higher contrast text for "lighter" style
        darker = false, -- Higher contrast text for "darker" style
      },

      lualine_style = "default", -- "default" | "stealth"

      async_loading = true, -- Load parts of the theme asynchronously for faster startup

      -- custom_colors:
      -- If you want to override the default palette, set this to a function
      -- that receives the colors table and mutates it.
      -- See upstream: lua/material/colors/init.lua
      custom_colors = nil,

      -- custom_highlights:
      -- Overwrite highlight groups with your own. Values can be tables or
      -- functions(colors, highlights) -> table.
      custom_highlights = {},
    })

    local ok = pcall(vim.cmd.colorscheme, "material")
    if not ok then
      vim.notify("colorscheme 'material' not found (run :PlugInstall)", vim.log.levels.WARN)
    end
  end

  if vim.g.colorscheme == "cyberdream" and cyberdream_ok then
    setup_cyberdream()
    return
  end

  if vim.g.colorscheme == "tokyonight" and tokyonight_ok then
    setup_tokyonight()
    return
  end

  if vim.g.colorscheme == "material" and material_ok then
    setup_material()
    return
  end

  -- Fallback: prefer tokyonight, then cyberdream, then material.
  if tokyonight_ok then
    setup_tokyonight()
    return
  end
  if cyberdream_ok then
    setup_cyberdream()
    return
  end
  if material_ok then
    setup_material()
    return
  end

  vim.notify("No supported theme plugin found (run :PlugInstall)", vim.log.levels.WARN)
end

return M

