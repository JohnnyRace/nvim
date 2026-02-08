local M = {}

function M.setup()
  local ok, devicons = pcall(require, "nvim-web-devicons")
  if not ok then
    vim.notify("nvim-web-devicons not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- nvim-web-devicons configuration
  -- Provides filetype / filename icons and highlight groups for other plugins.
  --
  -- Upstream docs:
  -- - https://github.com/nvim-tree/nvim-web-devicons
  --
  -- This table starts with the upstream defaults, then applies our local
  -- customizations at the end (so you can easily see what changed).

  local opts = {
    -- **override**: custom icons by "extension-like" keys.
    -- Use this to override or add your own icons. Example (from upstream):
    -- override = {
    --   zsh = { icon = "", color = "#428850", cterm_color = "65", name = "Zsh" },
    -- }
    override = {},

    -- **color_icons** (default: true): enable per-icon highlight colors.
    -- If false, icons use the default icon's color (more uniform).
    color_icons = true,

    -- **default** (default: false): whether to return a "default icon"
    -- when an icon is not found.
    default = false,

    -- **strict** (default: false): strict icon selection.
    -- If true: first match by *filename*, then by *extension*.
    -- Prevents: files without extension accidentally matching an extension icon.
    strict = false,

    -- **variant** (default: nil): manually force "light" or "dark" icon palette.
    -- If nil, devicons follows `:set background?` (and can be refreshed).
    -- variant = "light", -- or "dark"
    variant = nil,

    -- **blend** (default: nil): override highlight blend value (opacity).
    -- Setting 0 makes icons opaque (useful with pumblend issues).
    -- blend = 0,
    blend = nil,

    -- **override_by_filename**: custom icons by exact filename.
    -- Takes effect when `strict = true`.
    override_by_filename = {},

    -- **override_by_extension**: custom icons by extension.
    -- Takes effect when `strict = true`.
    override_by_extension = {},

    -- **override_by_operating_system**: icons by OS name (rarely needed).
    -- Takes effect when `strict = true`.
    override_by_operating_system = {},
  }

  -- Local customization -------------------------------------------------------
  --
  -- Previously you had `default = true` to always show an icon even for unknown
  -- filetypes. Keep it enabled if you prefer a consistent UI.
  opts.default = true

  devicons.setup(opts)
end

return M

