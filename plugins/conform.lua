local M = {}

function M.setup()
  local ok, conform = pcall(require, "conform")
  if not ok then
    vim.notify("conform.nvim not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- conform.nvim configuration
  --
  -- Upstream docs:
  -- - https://github.com/stevearc/conform.nvim
  -- - `:help conform`
  -- - `:ConformInfo`           -- shows formatters available for current buffer
  -- - `:checkhealth conform`
  --
  -- conform.nvim is a buffer formatter dispatcher: you configure which formatter
  -- runs for which filetype (`formatters_by_ft`) and, optionally, when to run
  -- it (`format_on_save`).
  --
  -- IMPORTANT: conform does NOT install formatter binaries. Install them with
  -- your system package manager (apt/brew/pacman/asdf/...).

  local opts = {
    -- **formatters_by_ft** (default: {}): filetype -> list of formatter names.
    -- The list is run sequentially. Use sub-tables for chaining / parallel runs;
    -- see upstream docs for the full schema.
    formatters_by_ft = {},

    -- **default_format_opts** (default: see upstream): defaults applied to every
    -- `format()` call unless overridden at the call site.
    default_format_opts = {
      -- **lsp_format** (default: "never"): when to fall back to LSP formatting.
      -- - "never"    : don't use LSP formatting
      -- - "fallback" : use LSP only if no other formatter is configured
      -- - "prefer"   : use LSP if available, otherwise the conform formatters
      -- - "first"    : run LSP first, then conform formatters
      -- - "last"     : run conform formatters first, then LSP
      lsp_format = "fallback",
    },

    -- **format_on_save** (default: nil = disabled). Set to a table (or a function
    -- returning a table) to enable. Leaving nil keeps format-on-save OFF.
    -- Example: format_on_save = { timeout_ms = 500, lsp_format = "fallback" }
    -- Or per-buffer:
    --   format_on_save = function(bufnr)
    --     if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
    --       return
    --     end
    --     return { timeout_ms = 500, lsp_format = "fallback" }
    --   end,
    format_on_save = nil,

    -- **format_after_save** (default: nil): like format_on_save but runs ASYNC
    -- after :w returns. Useful for slow formatters you don't want to block on.
    format_after_save = nil,

    -- **log_level** (default: vim.log.levels.ERROR): bump to DEBUG for troubleshooting.
    log_level = vim.log.levels.ERROR,

    -- **notify_on_error** (default: true): show a notification when a formatter errors.
    notify_on_error = true,

    -- **notify_no_formatters** (default: true): notify when no formatter is configured.
    notify_no_formatters = true,

    -- **formatters** (default: see upstream): override or define custom formatters.
    -- Each key is a formatter name; the table can have `command`, `args`,
    -- `stdin`, `cwd`, `env`, `condition`, `range_args`, etc.
    formatters = {
      -- Example custom formatter:
      -- my_fmt = { command = "my-fmt", args = { "--stdin" }, stdin = true },
    },
  }

  -- Local customization -------------------------------------------------------
  --
  -- DevOps-flavored formatter map matching this config's stated languages
  -- (YAML, JSON, HCL/Terraform, bash, Helm, Go, Python) plus Lua for the
  -- nvim config itself.
  --
  -- Install these binaries separately:
  --   stylua            (Lua)
  --   shfmt             (sh / bash / zsh)
  --   terraform         (terraform, hcl) -- provides `terraform fmt`
  --   yamlfmt           (yaml) -- `go install github.com/google/yamlfmt/cmd/yamlfmt@latest`
  --   jq                (json)
  --   prettier          (jsonc, markdown)
  --   gofumpt           (go)
  --   goimports         (go - import management; runs before gofumpt)
  --   ruff              (python) -- provides `ruff_format`
  opts.formatters_by_ft = {
    lua = { "stylua" },
    sh = { "shfmt" },
    bash = { "shfmt" },
    zsh = { "shfmt" },
    terraform = { "terraform_fmt" },
    hcl = { "terraform_fmt" },
    yaml = { "yamlfmt" },
    json = { "jq" },
    jsonc = { "prettier" },
    markdown = { "prettier" },
    go = { "goimports", "gofumpt" },
    python = { "ruff_format" },
  }

  conform.setup(opts)
end

return M
