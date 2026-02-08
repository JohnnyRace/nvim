local M = {}

function M.setup()
  local ok, yazi = pcall(require, "yazi")
  if not ok then
    vim.notify("yazi.nvim not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- yazi.nvim configuration
  --
  -- Upstream docs:
  -- - https://github.com/mikavilpas/yazi.nvim
  -- - :checkhealth yazi
  --
  -- We keep this intentionally small and close to upstream defaults.
  -- Keymaps live in `common/keymaps.lua`.
  yazi.setup({
    -- Open yazi when editing a directory (replacement for netrw / nvim-tree).
    open_for_directories = true,

    -- Window look & feel.
    floating_window_scaling_factor = 0.92,
    yazi_floating_window_border = "rounded",
    yazi_floating_window_winblend = 0,

    -- Keep default yazi.nvim terminal keymaps (ctrl-v/x/t/q etc), but make sure
    -- help stays discoverable.
    keymaps = {
      show_help = "<f1>",
    },
  })
end

return M

