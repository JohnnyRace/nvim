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
  Plug("nvim-treesitter/nvim-treesitter", { ["branch"] = "main", ["do"] = ":TSUpdate" }) -- syntax/indent via tree-sitter (main branch)
  Plug("stevearc/conform.nvim") -- formatter dispatcher (terraform/yaml/go/python/...)
  Plug("selimacerbas/live-server.nvim") -- dependency for markdown-preview.nvim
  Plug("selimacerbas/markdown-preview.nvim", { ["tag"] = "v1.7.0" }) -- mermaid-capable browser preview

  -- IDE quality-of-life plugins (added 2026-05-12 audit).
  Plug("ibhagwan/fzf-lua") -- files / live_grep / buffers / lsp pickers, fzf-native fast
  Plug("lewis6991/gitsigns.nvim") -- inline git hunks, blame, stage/reset hunk
  Plug("nvim-lualine/lualine.nvim") -- statusline
  Plug("folke/which-key.nvim") -- leader keymap discovery popup
  Plug("folke/trouble.nvim") -- pretty diagnostics / LSP refs / quickfix list
  Plug("b0o/schemastore.nvim") -- JSON Schema Store catalog for jsonls/yamlls
  Plug("kylechui/nvim-surround", { ["tag"] = "*" }) -- ys/cs/ds surround motions
  Plug("windwp/nvim-autopairs") -- auto-close brackets/quotes
  Plug("lukas-reineke/indent-blankline.nvim") -- indent guides (matters for YAML/HCL)
  Plug("folke/flash.nvim") -- s/S jump-anywhere motion

  vim.call("plug#end")
end

-- Core config.
require("common.editor").setup()
require("common.filetypes").setup()

-- vim-plug exposes declared plugins via g:plugs after plug#end.
local plugs = vim.g.plugs or {}
local function plug_enabled(name)
  return plugs[name] ~= nil
end

-- yazi.nvim can open when you edit a directory. To avoid netrw competing with
-- it, we disable netrw entirely (both the netrw plugin and netrw itself —
-- recommended by yazi.nvim upstream).
if plug_enabled("yazi.nvim") then
  vim.g.loaded_netrw = 1
  vim.g.loaded_netrwPlugin = 1
end

require("common.keymaps").setup(plugs)

-- Theme after plugin runtime is available.
local theme_plugin_names = { "tokyonight.nvim", "cyberdream.nvim", "material.nvim" }
if vim.iter(theme_plugin_names):any(plug_enabled) then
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

if plug_enabled("nvim-treesitter") then
  require("plugins.nvim-treesitter").setup()
end

if plug_enabled("conform.nvim") then
  require("plugins.conform").setup()
end

if plug_enabled("markdown-preview.nvim") then
  require("plugins.markdown-preview").setup()
end

if plug_enabled("which-key.nvim") then
  require("plugins.which-key").setup()
end

if plug_enabled("fzf-lua") then
  require("plugins.fzf-lua").setup()
end

if plug_enabled("gitsigns.nvim") then
  require("plugins.gitsigns").setup()
end

if plug_enabled("lualine.nvim") then
  require("plugins.lualine").setup()
end

if plug_enabled("trouble.nvim") then
  require("plugins.trouble").setup()
end

if plug_enabled("nvim-surround") then
  require("plugins.nvim-surround").setup()
end

if plug_enabled("nvim-autopairs") then
  require("plugins.nvim-autopairs").setup()
end

if plug_enabled("indent-blankline.nvim") then
  require("plugins.indent-blankline").setup()
end

if plug_enabled("flash.nvim") then
  require("plugins.flash").setup()
end
