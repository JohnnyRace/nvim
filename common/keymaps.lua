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

  if plug_enabled("conform.nvim") then
    -- conform.nvim format keymap. `lsp_format = "fallback"` means: run a conform
    -- formatter if one is configured for this filetype; otherwise fall back to
    -- the LSP formatter. Works in normal mode (whole buffer) and visual (range).
    map({ "n", "v" }, "<leader>f", function()
      require("conform").format({ async = true, lsp_format = "fallback" })
    end, { desc = "Format buffer" })
  end

  if plug_enabled("markdown-preview.nvim") then
    -- markdown-preview.nvim keymaps for browser-based live preview with mermaid rendering.
    -- Upstream exposes no :MarkdownPreviewToggle, so the two-key model (start / stop)
    -- uses the lowercase-vs-uppercase convention.
    map("n", "<leader>mp", "<cmd>MarkdownPreview<CR>", { desc = "Start markdown preview (browser)" })
    map("n", "<leader>mP", "<cmd>MarkdownPreviewStop<CR>", { desc = "Stop markdown preview (browser)" })
  end

  if plug_enabled("fzf-lua") then
    -- fzf-lua picker keymaps. `<leader>s` chosen over `<leader>f` because
    -- `<leader>f` is already bound to format (conform.nvim) and chord-conflict
    -- triggers a `timeoutlen` delay. Mnemonic: "search/sift".
    map("n", "<leader>sf", function()
      -- Search files scoped to the current buffer's directory. Falls back to
      -- the working directory for unnamed buffers (where %:p:h returns cwd
      -- anyway, but be explicit).
      local dir = vim.fn.expand("%:p:h")
      if dir == nil or dir == "" then
        dir = vim.fn.getcwd()
      end
      require("fzf-lua").files({ cwd = dir })
    end, { desc = "Search files (current folder)" })
    map("n", "<leader>sF", "<cmd>FzfLua files<CR>", { desc = "Search files (project cwd)" })
    map("n", "<leader>sg", "<cmd>FzfLua live_grep<CR>", { desc = "Search live grep" })
    map("n", "<leader>sw", "<cmd>FzfLua grep_cword<CR>", { desc = "Search word under cursor" })
    map("v", "<leader>sw", "<cmd>FzfLua grep_visual<CR>", { desc = "Search visual selection" })
    map("n", "<leader>sb", "<cmd>FzfLua buffers<CR>", { desc = "Search buffers" })
    map("n", "<leader>sr", "<cmd>FzfLua oldfiles<CR>", { desc = "Search recent files" })
    map("n", "<leader>sk", "<cmd>FzfLua keymaps<CR>", { desc = "Search keymaps" })
    map("n", "<leader>sc", "<cmd>FzfLua commands<CR>", { desc = "Search commands" })
    map("n", "<leader>sh", "<cmd>FzfLua helptags<CR>", { desc = "Search help tags" })
    map("n", "<leader>s/", "<cmd>FzfLua lgrep_curbuf<CR>", { desc = "Search current buffer" })
    map("n", "<leader>sR", "<cmd>FzfLua resume<CR>", { desc = "Resume last picker" })
    map("n", "<leader>sd", "<cmd>FzfLua diagnostics_workspace<CR>", { desc = "Search diagnostics" })
    map("n", "<leader>sG", "<cmd>FzfLua git_status<CR>", { desc = "Search git status" })
  end

  if plug_enabled("gitsigns.nvim") then
    -- Gitsigns hunk operations + nav. Prefix `<leader>g` chosen over `<leader>h`
    -- to avoid conflict with `<leader>h` (clear search highlight).
    map("n", "]c", function()
      if vim.wo.diff then
        vim.cmd.normal({ "]c", bang = true })
      else
        require("gitsigns").nav_hunk("next")
      end
    end, { desc = "Next git hunk" })
    map("n", "[c", function()
      if vim.wo.diff then
        vim.cmd.normal({ "[c", bang = true })
      else
        require("gitsigns").nav_hunk("prev")
      end
    end, { desc = "Prev git hunk" })

    map({ "n", "v" }, "<leader>gs", "<cmd>Gitsigns stage_hunk<CR>", { desc = "Stage hunk" })
    map({ "n", "v" }, "<leader>gr", "<cmd>Gitsigns reset_hunk<CR>", { desc = "Reset hunk" })
    map("n", "<leader>gS", "<cmd>Gitsigns stage_buffer<CR>", { desc = "Stage buffer" })
    map("n", "<leader>gu", "<cmd>Gitsigns undo_stage_hunk<CR>", { desc = "Undo stage hunk" })
    map("n", "<leader>gR", "<cmd>Gitsigns reset_buffer<CR>", { desc = "Reset buffer" })
    map("n", "<leader>gp", "<cmd>Gitsigns preview_hunk<CR>", { desc = "Preview hunk" })
    map("n", "<leader>gb", function()
      require("gitsigns").blame_line({ full = true })
    end, { desc = "Blame line (full)" })
    map("n", "<leader>gB", "<cmd>Gitsigns toggle_current_line_blame<CR>", { desc = "Toggle inline blame" })
    map("n", "<leader>gd", "<cmd>Gitsigns diffthis<CR>", { desc = "Diff this" })
    map("n", "<leader>gD", function()
      require("gitsigns").diffthis("~")
    end, { desc = "Diff this against HEAD~" })
    -- Hunk text object (`ih`) — `vih` selects the hunk, `dih` deletes it.
    map({ "o", "x" }, "ih", "<cmd>Gitsigns select_hunk<CR>", { desc = "Select hunk" })
  end

  if plug_enabled("trouble.nvim") then
    -- Trouble diagnostic/LSP/quickfix panel keymaps. `<leader>x` ("e[X]amine")
    -- is the canonical Trouble prefix in the upstream README.
    map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", { desc = "Diagnostics (workspace)" })
    map("n", "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", { desc = "Diagnostics (buffer)" })
    map("n", "<leader>xs", "<cmd>Trouble symbols toggle focus=false<CR>", { desc = "Document symbols" })
    map("n", "<leader>xS", "<cmd>Trouble lsp toggle focus=false win.position=right<CR>", { desc = "LSP refs/defs/impl" })
    map("n", "<leader>xl", "<cmd>Trouble loclist toggle<CR>", { desc = "Location list" })
    map("n", "<leader>xq", "<cmd>Trouble qflist toggle<CR>", { desc = "Quickfix list" })
  end

  if plug_enabled("flash.nvim") then
    -- flash.nvim motion keymaps. `s` replaces the (rarely-used) builtin
    -- substitute. The motion works in normal, visual and operator-pending
    -- modes so `ysiwS<chars>` / `dS<chars>` / `vS<chars>` are valid.
    map({ "n", "x", "o" }, "s", function()
      require("flash").jump()
    end, { desc = "Flash jump" })
    map({ "n", "x", "o" }, "S", function()
      require("flash").treesitter()
    end, { desc = "Flash treesitter" })
    map("o", "r", function()
      require("flash").remote()
    end, { desc = "Flash remote op" })
    map({ "o", "x" }, "R", function()
      require("flash").treesitter_search()
    end, { desc = "Flash treesitter search" })
    map("c", "<C-s>", function()
      require("flash").toggle()
    end, { desc = "Flash toggle in cmdline" })
  end
end

return M

