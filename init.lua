-- Neovim config entrypoint.
--
-- Folder layout:
-- - init.lua
-- - common/
--   - editor.lua
--   - keymaps.lua
--   - theme.lua
-- - plugins/
--   - bufferline.lua
--   - yazi.lua
--   - nvim-web-devicons.lua

-- Must be set before creating mappings.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local config_dir = vim.fn.stdpath("config")
package.path = table.concat({
  config_dir .. "/?.lua",
  config_dir .. "/?/init.lua",
  package.path,
}, ";")

-- vim-plug availability check (vim-plug provides plug#begin/plug#end).
local function has_vimplug()
  if vim.fn.exists("*plug#begin") == 1 then
    return true
  end

  local plug_vim = vim.fn.stdpath("data") .. "/site/autoload/plug.vim"
  if vim.fn.filereadable(plug_vim) == 1 then
    return true
  end

  return false, plug_vim
end

local vimplug_ok, plug_vim_path = has_vimplug()
if not vimplug_ok then
  vim.notify(
    "vim-plug is not installed. Install plug.vim at: " .. plug_vim_path,
    vim.log.levels.WARN
  )
end

-- Plugins (vim-plug).
if vimplug_ok then
  local Plug = vim.fn["plug#"]
  vim.call("plug#begin", vim.fn.stdpath("data") .. "/plugged")

  -- Toggle plugins by commenting/uncommenting these lines.
  Plug("folke/tokyonight.nvim")
  Plug("marko-cerovac/material.nvim")
  Plug("scottmckendry/cyberdream.nvim")
  Plug("mikavilpas/yazi.nvim")
  Plug("nvim-lua/plenary.nvim") -- yazi.nvim dependency
  Plug("nvim-tree/nvim-web-devicons") -- recommended for icons
  Plug("akinsho/bufferline.nvim", { ["tag"] = "*" }) -- recommends devicons
  Plug("Bekaboo/dropbar.nvim") -- IDE-like breadcrumbs with dropdown menus
  Plug("neovim/nvim-lspconfig") -- LSP server configs (does NOT install servers)
  Plug("saghen/blink.cmp", { ["tag"] = "v1.*" }) -- completion (uses prebuilt fuzzy matcher on tags)
  Plug("rafamadriz/friendly-snippets") -- optional: snippets collection for blink.cmp

  vim.call("plug#end")
end

-- Core config.
require("common.editor").setup()

-- vim-plug exposes declared plugins via g:plugs after plug#end.
local plugs = vim.g.plugs or {}
local function plug_enabled(name)
  return plugs[name] ~= nil
end

-- yazi.nvim can open when you edit a directory. To avoid netrw competing with
-- it, we disable netrw's plugin (recommended by yazi.nvim upstream).
if plug_enabled("yazi.nvim") then
  vim.g.loaded_netrwPlugin = 1
end

require("common.keymaps").setup(plugs)

-- Theme after plugin runtime is available.
if plug_enabled("tokyonight.nvim") or plug_enabled("cyberdream.nvim") or plug_enabled("material.nvim") then
  require("common.theme").setup()
end

-- Plugin configuration modules.
if plug_enabled("nvim-web-devicons") then
  require("plugins.nvim-web-devicons").setup()
end

if plug_enabled("bufferline.nvim") then
  require("plugins.bufferline").setup()
end

if plug_enabled("yazi.nvim") then
  require("plugins.yazi").setup()
end

if plug_enabled("dropbar.nvim") then
  require("plugins.dropbar").setup()
end

if plug_enabled("blink.cmp") then
  require("plugins.blink-cmp").setup()
end

if plug_enabled("nvim-lspconfig") then
  require("plugins.nvim-lspconfig").setup()
end
