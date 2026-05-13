local M = {}

function M.setup()
  local ok, ts = pcall(require, "nvim-treesitter")
  if not ok then
    vim.notify("nvim-treesitter not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- Detect whether the on-disk plugin is the `main`-branch rewrite. If we're
  -- still loading the legacy `master` checkout (e.g. user hasn't yet run
  -- `:PlugUpdate nvim-treesitter` after switching branches in init.lua), bail
  -- gracefully — master's API surface differs entirely and calling `ts.install`
  -- / `ts.setup{install_dir=...}` would error out.
  if type(ts.install) ~= "function" or type(ts.get_installed) ~= "function" then
    vim.notify(
      "nvim-treesitter on disk is still the legacy `master` branch. "
        .. "Run `:PlugUpdate nvim-treesitter` then `:TSUpdate` to activate the `main`-branch config.",
      vim.log.levels.WARN
    )
    return
  end

  -- nvim-treesitter configuration (main branch / "new architecture")
  --
  -- Upstream docs:
  -- - https://github.com/nvim-treesitter/nvim-treesitter
  -- - `:help nvim-treesitter`
  -- - `:TSInstall <lang>`   -- install a parser asynchronously
  -- - `:TSUpdate [<lang>]`  -- update installed parsers to manifest revision
  -- - `:TSUninstall <lang>` -- remove a parser
  -- - `:TSLog`              -- view installer log
  -- - `:checkhealth nvim-treesitter`
  --
  -- This config targets the `main` branch (new architecture), which is a full,
  -- incompatible rewrite of the legacy `master` branch. Upstream README warns:
  -- "Treat this as a different plugin you need to set up from scratch."
  -- The branch is pinned in init.lua's Plug() call.
  --
  -- Key differences from `master`:
  -- - `require("nvim-treesitter.configs").setup{...}` is GONE. The new entry
  --   point is `require("nvim-treesitter").setup{...}` and accepts only one
  --   option (`install_dir`).
  -- - Parser list is an imperative `install({...})` call, not an
  --   `ensure_installed` config field.
  -- - Highlighting / folds / indent do NOT auto-attach. The user must register
  --   a `FileType` autocmd that calls `vim.treesitter.start()` per buffer.
  -- - Modules system (`highlight`, `indent`, `incremental_selection`, etc.) is
  --   removed. Highlighting + folds delegate to Neovim core APIs.
  --
  -- System preconditions (Arch):
  -- - Neovim 0.12+ (main branch dropped 0.11 on 2026-04-01).
  -- - `tree-sitter` CLI >= 0.26.1 installed via system package manager
  --   (`sudo pacman -S tree-sitter-cli`), NOT npm.

  -- Step 1: optional setup{} call.
  --
  -- The new `setup()` accepts a single field. Listed exhaustively (n=1) below:
  --
  -- **install_dir** (default: vim.fn.stdpath("data") .. "/site"): directory
  -- where compiled parsers (.so) and queries (.scm) are written. The plugin
  -- prepends this dir to `runtimepath` so Neovim core can find parsers via
  -- `vim.treesitter.get_parser()`. Leave at default unless sharing parsers
  -- across multiple Neovim configs (LunarVim, NvChad, etc.).
  local opts = {
    -- install_dir = vim.fn.stdpath("data") .. "/site",
  }

  ts.setup(opts)

  -- Local customization -------------------------------------------------------
  --
  -- DevOps-flavored parser list to match this config's stated languages
  -- (YAML, JSON, HCL/Terraform, bash, Helm, Go, Python) plus the languages we
  -- edit alongside (Lua for nvim config, markdown for docs, dockerfile, etc).
  --
  -- `install()` is asynchronous and idempotent: it only kicks off background
  -- downloads for parsers not already on disk. On first run after migration
  -- expect a one-time install burst; vim-plug's `do = ":TSUpdate"` hook also
  -- runs at PlugInstall/PlugUpdate time to keep parsers pinned to the manifest
  -- revision. For synchronous installation (e.g. headless bootstrap), chain
  -- `:wait(<ms>)` — e.g. `ts.install({...}):wait(300000)`. Not needed at runtime.
  ts.install({
    "bash",
    "diff",
    "dockerfile",
    "git_config",
    "git_rebase",
    "gitcommit",
    "gitignore",
    "go",
    "gomod",
    "gosum",
    "gowork",
    "hcl",
    "helm",
    "html",
    "ini",
    "json",
    "jsonc",
    "lua",
    "luadoc",
    "make",
    "markdown",
    "markdown_inline",
    "python",
    "regex",
    "terraform",
    "toml",
    "vim",
    "vimdoc",
    "yaml",
  })

  -- Step 2: enable highlighting + indent + folds per buffer.
  --
  -- The `main` branch does NOT auto-attach treesitter to buffers. We register
  -- a `FileType` autocmd that attaches to ANY filetype whose parser is
  -- installed (mirrors master's behaviour for our `install()` list without
  -- hardcoding a pattern allowlist). The `language.get_lang()` lookup respects
  -- the filetype aliases registered by upstream's `plugin/filetypes.lua`
  -- (e.g. `sh -> bash`, `pl -> perl`, `ts -> typescript`).
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("nvim-treesitter-attach", { clear = true }),
    callback = function(args)
      local lang = vim.treesitter.language.get_lang(args.match) or args.match
      local installed = require("nvim-treesitter").get_installed("parsers")
      if not vim.tbl_contains(installed, lang) then
        return
      end

      -- syntax highlighting (provided by Neovim core).
      pcall(vim.treesitter.start, args.buf)

      -- folds (Neovim core); window-local. Set inside the autocmd so they
      -- only apply to buffers that successfully attached above.
      vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
      vim.wo.foldmethod = "expr"

      -- indentation (provided by this plugin; upstream marks it experimental).
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end,
  })

  -- No compat patch needed: the `main` branch removed the buggy
  -- `set-lang-from-info-string!` directive entirely. The markdown injection
  -- query was rewritten to use a bare `(language) @injection.language`
  -- capture, which Neovim core handles directly via
  -- `vim.treesitter.language.get_lang()` (helped by `plugin/filetypes.lua`).
  -- The legacy master-only directive patch that lived in this file is gone.
end

return M
