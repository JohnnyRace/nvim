local M = {}

function M.setup()
  -- Numbers / cursor / mouse ----------------------------------------------
  vim.wo.number = true
  vim.wo.relativenumber = true -- pair w/ split-keyboard hjkl motions
  vim.opt.mouse = "a"
  vim.opt.cursorline = true

  -- Sign column always on — keeps text from shifting when diagnostics /
  -- gitsigns appear or disappear.
  vim.opt.signcolumn = "yes"

  -- Disable remote-plugin providers we don't use. Silences :checkhealth
  -- warnings about missing `neovim` npm/gem/cpan packages. Re-enable by
  -- removing the relevant line (and installing the language's neovim host).
  vim.g.loaded_node_provider = 0
  vim.g.loaded_perl_provider = 0
  vim.g.loaded_ruby_provider = 0
  -- Python 3 provider is already disabled elsewhere (loaded_python3_provider=0
  -- shown in :checkhealth) — left alone here to avoid double-setting.

  -- Files / encoding ------------------------------------------------------
  vim.opt.encoding = "utf-8"
  vim.opt.swapfile = false
  vim.opt.undofile = true -- persistent undo across sessions
  vim.opt.fileformat = "unix"

  -- Scrolling / folding ---------------------------------------------------
  vim.opt.scrolloff = 7
  vim.opt.sidescrolloff = 8

  -- Open every file with all folds expanded. Folds still work on demand
  -- (`zc` close, `zo` open, `zM` close-all, `zR` open-all). Without this,
  -- treesitter `foldexpr` would collapse markdown sections / Go funcs /
  -- Python defs on file open, which is rarely what you want.
  vim.opt.foldlevelstart = 99

  -- Indentation -----------------------------------------------------------
  -- DevOps default: spaces, width 2 for YAML / Terraform / Helm.
  -- The conform.nvim formatters (terraform_fmt / yamlfmt / stylua) will
  -- normalize to project-specific widths on `<leader>f`; these are the
  -- pre-format defaults.
  vim.opt.expandtab = true
  vim.opt.tabstop = 2
  vim.opt.softtabstop = 2
  vim.opt.shiftwidth = 2
  vim.opt.autoindent = true
  vim.opt.smartindent = true

  -- 4-space override for languages that conventionally use 4.
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("indent-overrides", { clear = true }),
    pattern = { "python", "go", "lua" },
    callback = function()
      local sw = (vim.bo.filetype == "lua") and 2 or 4
      vim.bo.tabstop = sw
      vim.bo.softtabstop = sw
      vim.bo.shiftwidth = sw
      if vim.bo.filetype == "go" then
        vim.bo.expandtab = false -- gofmt uses tabs
      end
    end,
  })

  -- Search ----------------------------------------------------------------
  vim.opt.ignorecase = true
  vim.opt.smartcase = true -- case-sensitive iff query has uppercase
  vim.opt.inccommand = "split" -- live preview of :s/foo/bar/

  -- Splits ----------------------------------------------------------------
  vim.opt.splitright = true
  vim.opt.splitbelow = true

  -- Timings ---------------------------------------------------------------
  -- 250ms updatetime drives CursorHold (used by gitsigns blame, LSP signs).
  vim.opt.updatetime = 250
  -- 300ms timeoutlen drives which-key popup latency.
  vim.opt.timeoutlen = 300

  -- Visual --------------------------------------------------------------
  vim.opt.termguicolors = true
  vim.opt.showmode = false -- lualine renders mode; native indicator redundant
  vim.opt.list = true
  vim.opt.listchars = {
    tab = "» ",
    trail = "·",
    nbsp = "␣",
    extends = "›",
    precedes = "‹",
  }
  -- fillchars: only override fields where we have a strict single-char value.
  -- Nerd-Font glyphs for foldopen/foldclose are unreliable here (some font
  -- variants encode them as multi-codepoint sequences which Neovim rejects
  -- with E1511 "Wrong number of characters for field"). We keep the safe
  -- ASCII / single-glyph subset and let Neovim defaults cover the rest.
  vim.opt.fillchars = {
    eob = " ", -- hide ~ on empty lines
    fold = "·",
  }

  -- Misc ----------------------------------------------------------------
  vim.opt.clipboard = "" -- keep yank ops explicit (`"+y`); avoid surprising auto-syncs
  vim.opt.confirm = true -- ask instead of erroring on :q with unsaved changes
  vim.opt.virtualedit = "block" -- visual-block past EOL for ASCII table editing
end

return M

