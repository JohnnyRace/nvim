local M = {}

local function map(mode, lhs, rhs, opts)
  opts = opts or {}
  if opts.silent == nil then
    opts.silent = true
  end
  vim.keymap.set(mode, lhs, rhs, opts)
end

function M.setup(enable)
  -- `plugs` is vim-plug's g:plugs table (declared plugins).
  local plugs = enable or {}
  local function plug_enabled(name)
    return plugs[name] ~= nil
  end

  -- Core / "default-ish" convenience mappings.
  -- Source - https://stackoverflow.com/a/76784599
  -- Posted by zhuosheng
  -- Retrieved 2026-02-08, License - CC BY-SA 4.0

  -- set system clipboard
  map('n','y','"+y')
  map('n','yy','"+yy')
  map('n','Y','"+Y')
  map('x','y','"+y')
  map('x','Y','"+Y')

  map("n", "<leader>w", "<cmd>write<CR>", { desc = "Write file" })
  map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit window" })
  map("n", "<leader>Q", "<cmd>qa!<CR>", { desc = "Quit all (force)" })
  map("n", "<leader>h", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

  -- Keep visual selection when indenting.
  map("v", "<", "<gv", { desc = "Indent left" })
  map("v", ">", ">gv", { desc = "Indent right" })

  -- Better window navigation.
  map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
  map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
  map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
  map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

  -- Plugins.
  if plug_enabled("bufferline.nvim") then
    map("n", "<S-h>", "<cmd>BufferLineCyclePrev<CR>", { desc = "Prev buffer" })
    map("n", "<S-l>", "<cmd>BufferLineCycleNext<CR>", { desc = "Next buffer" })
    map("n", "<leader>bp", "<cmd>BufferLinePick<CR>", { desc = "Pick buffer" })
    map("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Delete buffer" })
  end

  if plug_enabled("yazi.nvim") then
    map({ "n", "v" }, "<leader>e", "<cmd>Yazi<CR>", { desc = "Explorer (yazi)" })
    map("n", "<leader>o", "<cmd>Yazi<CR>", { desc = "Reveal in explorer (yazi)" })
    map("n", "<leader>O", "<cmd>Yazi cwd<CR>", { desc = "Explorer in cwd (yazi)" })
    map("n", "<leader>et", "<cmd>Yazi toggle<CR>", { desc = "Resume last yazi session" })
  end

  if plug_enabled("dropbar.nvim") then
    -- dropbar.nvim keymaps for breadcrumb navigation
    -- Pick mode: interactively select a component in the winbar
    map("n", "<leader>;", function()
      local api = require("dropbar.api")
      api.pick()
    end, { desc = "Pick symbol in breadcrumb" })
    -- Navigate to start of current context
    map("n", "[;", function()
      local api = require("dropbar.api")
      api.goto_context_start()
    end, { desc = "Go to start of context" })
    -- Select next context
    map("n", "];", function()
      local api = require("dropbar.api")
      api.select_next_context()
    end, { desc = "Select next context" })
  end
end

return M

