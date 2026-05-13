local M = {}

-- nvim-lspconfig configuration
--
-- nvim-lspconfig is a community-maintained collection of LSP *server configs*.
-- It does not install language servers for you; it only knows how to start them
-- (cmd, filetypes, root markers, default settings per server).
--
-- Docs: https://github.com/neovim/nvim-lspconfig
--
-- Notes about Neovim versions:
-- - Neovim 0.11+: prefer the built-in APIs:
--     - vim.lsp.config("<server>", { ... overrides ... })
--     - vim.lsp.enable("<server>")
-- - Neovim 0.10 and older: fall back to:
--     - require("lspconfig")["<server>"].setup({ ... })
--
-- This file is intentionally verbose and heavily commented so you can easily
-- customize it later. Everything below is safe-by-default: servers are disabled
-- until you explicitly enable them.

-- Convenience helpers ---------------------------------------------------------

local function notify_warn(msg)
  vim.notify(msg, vim.log.levels.WARN)
end

-- Deep-merge helper (override wins).
local function merge(a, b)
  return vim.tbl_deep_extend("force", a or {}, b or {})
end

local function is_callable(v)
  if type(v) == "function" then
    return true
  end
  if type(v) == "table" then
    local mt = getmetatable(v)
    return mt and type(mt.__call) == "function"
  end
  return false
end

-- Optional: extend LSP capabilities for blink.cmp completion.
-- Safe to call even if blink.cmp isn't installed.
local function with_blink_capabilities(capabilities)
  local ok, blink = pcall(require, "blink.cmp")
  if not ok or type(blink.get_lsp_capabilities) ~= "function" then
    return capabilities
  end
  return blink.get_lsp_capabilities(capabilities)
end

-- LSP UX defaults (optional) --------------------------------------------------
--
-- These options are *Neovim core* settings, not nvim-lspconfig settings.
-- They are shown here so you have a single place to customize the experience.
--
-- IMPORTANT:
-- - If you don't like changing core defaults globally, set ENABLE = false.
-- - The defaults in Neovim can change between versions. Where an exact default
--   is version-dependent, we keep the option commented and describe it.

local DIAGNOSTICS = {
  ENABLE = true,

  -- vim.diagnostic.config({ ... })
  --
  -- Common options (uncomment to override Neovim defaults):
  -- virtual_text = true,          -- show inline diagnostics
  -- signs = true,                 -- show signs in the sign column
  -- underline = true,             -- underline problematic text
  -- update_in_insert = false,     -- update diagnostics while typing
  -- severity_sort = false,        -- sort diagnostics by severity
  --
  -- float = {                     -- defaults for floating diagnostic windows
  --   focusable = true,
  --   style = "minimal",
  --   border = "rounded",
  --   source = "if_many",         -- "always" | "if_many" | false
  --   header = "",
  --   prefix = "",
  -- },
}

-- Server configuration template ----------------------------------------------
--
-- This table lists the most common client configuration keys you can use with
-- ANY server. Most fields are optional; leaving them as nil means "use the
-- server config defaults from runtimepath (provided by nvim-lspconfig) and
-- Neovim core defaults".
--
-- You typically only need:
-- - settings (server-specific)
-- - on_attach (buffer-local behavior)
-- - cmd (if server isn't on PATH)
-- - root_dir (if project detection needs tweaks)

local SERVER_CONFIG_TEMPLATE = {
  -- cmd = { "my-language-server", "--stdio" }, -- list of strings, executable + args
  -- cmd_env = {},                               -- environment variables for the server process
  -- filetypes = {},                             -- override filetypes this server attaches to
  -- root_dir = nil,                             -- function(fname) -> root path (advanced)
  -- single_file_support = true,                 -- allow running without a detected project root
  -- autostart = true,                           -- start automatically when opening matching buffers
  --
  -- capabilities = vim.lsp.protocol.make_client_capabilities(),
  --   -- If you later add nvim-cmp, you'd typically extend capabilities, e.g.:
  --   -- capabilities = require("cmp_nvim_lsp").default_capabilities(),
  --
  -- on_attach = function(client, bufnr)
  --   -- Called when the server attaches to a buffer.
  --   -- Great place for buffer-local keymaps, formatting behavior, etc.
  -- end,
  --
  -- handlers = {},                               -- override LSP handlers, e.g. ["textDocument/hover"] = ...
  -- flags = {
  --   -- debounce_text_changes = 150,            -- reduce churn when typing
  -- },
  --
  -- settings = {},                               -- server-specific settings (varies per server)
  -- init_options = {},                           -- server-specific init options (varies per server)
  --
  -- before_init = function(params, config) end,  -- advanced: mutate config before initialization
  -- on_init = function(client, result) end,      -- called after the initialize response
  -- on_exit = function(code, signal, client_id) end,
}

-- Your server list ------------------------------------------------------------
--
-- Add/enable servers here. Keep them disabled until you have the actual LSP
-- executable installed on your system.
--
-- The minimal workflow is:
-- 1) Install the language server binary (outside of Neovim).
-- 2) Set `enable = true` for the server below.
-- 3) Restart Neovim, open a relevant file, run :checkhealth vim.lsp (0.11+) or
--    :LspInfo to confirm it attaches.
--
-- TIP: Server names are the same as in `:help lspconfig-all` and match the
-- filenames in nvim-lspconfig's `lsp/` directory.

local SERVERS = {
  -- DevOps-ish defaults (disabled by default).
  bashls = {
    enable = true,
    config = {
      -- settings = {},
    },
  },

  dockerls = {
    enable = true,
    config = {},
  },

  jsonls = {
    enable = true,
    config = function()
      local schemastore_ok, schemastore = pcall(require, "schemastore")
      return {
        settings = {
          json = {
            schemas = schemastore_ok and schemastore.json.schemas() or nil,
            validate = { enable = true },
          },
        },
      }
    end,
  },

  yamlls = {
    enable = true,
    config = function()
      local schemastore_ok, schemastore = pcall(require, "schemastore")
      return {
        settings = {
          yaml = {
            -- Disable yaml-language-server's built-in schema store; let
            -- schemastore.nvim feed us the curated catalog instead. This is
            -- the recommended pattern (avoids double schema downloads and
            -- the upstream "schemaStore.enable" deprecation churn).
            schemaStore = {
              enable = false,
              url = "",
            },
            schemas = schemastore_ok and schemastore.yaml.schemas() or nil,
            validate = true,
            format = { enable = true },
            -- Keep these on so k8s manifests / Compose / Argo etc. detect.
            hover = true,
            completion = true,
          },
        },
      }
    end,
  },

  terraformls = {
    enable = true,
    config = {},
  },

  -- Helm charts / templates.
  helm_ls = {
    enable = true,
    config = {},
  },

  -- Go.
  gopls = {
    enable = true,
    config = {},
  },

  -- Python.
  pyright = {
    enable = true,
    config = {},
  },

  -- Lua (useful to get completion/diagnostics in your Neovim config).
  lua_ls = {
    enable = true,
    config = {
      settings = {
        Lua = {
          runtime = { version = "LuaJIT" },
          diagnostics = {
            globals = { "vim" },
          },
          workspace = {
            checkThirdParty = false,
            library = {
              vim.env.VIMRUNTIME,
            },
          },
          telemetry = { enable = false },
        },
      },
    },
  },
}

-- Implementation --------------------------------------------------------------

local function apply_diagnostic_defaults()
  if not DIAGNOSTICS.ENABLE then
    return
  end

  -- We intentionally pass an empty table. This keeps Neovim defaults but makes
  -- it obvious where to start customizing (see DIAGNOSTICS table above).
  --
  -- If you want to override defaults, copy options from DIAGNOSTICS and
  -- uncomment them in the vim.diagnostic.config() call below.
  vim.diagnostic.config({
    -- virtual_text = true,
    -- signs = true,
    -- underline = true,
    -- update_in_insert = false,
    -- severity_sort = false,
    -- float = { border = "rounded", source = "if_many" },
  })
end

-- Per-buffer LSP keymaps wired in on_attach.
--
-- Neovim 0.11+ ships default `gr*` mappings (grn = rename, gra = code_action,
-- grr = references, gri = implementation) when an LSP client attaches. We
-- keep those AND add the shorter aliases people expect: `gd`, `gD`, `gi`,
-- `<leader>rn`, `<leader>ca`, `[d` / `]d` for diagnostic nav, `<leader>d`
-- to peek the diagnostic float.
--
-- Wherever fzf-lua provides a richer picker for the same data (references,
-- workspace symbols, code actions) we route to it; we fall back to the
-- built-in `vim.lsp.buf.*` handlers when fzf-lua isn't loaded.
local function lsp_buf_keymaps(_client, bufnr)
  -- Resolve the right picker callable for an LSP source. fzf-lua exposes its
  -- LSP pickers as TOP-LEVEL functions (`fzf.lsp_references` etc.), NOT under
  -- `fzf.lsp.*`. We fall back to `vim.lsp.buf.*` when fzf-lua isn't loaded.
  local function fzf_or(fzf_fn_name, builtin)
    return function()
      local ok, fzf = pcall(require, "fzf-lua")
      if ok and type(fzf[fzf_fn_name]) == "function" then
        fzf[fzf_fn_name]()
      else
        builtin()
      end
    end
  end

  local function map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
  end

  -- Navigation. Where fzf-lua wraps the LSP result in a picker, we route
  -- through it; otherwise the built-in `vim.lsp.buf.*` is used directly.
  map("n", "gd", fzf_or("lsp_definitions", vim.lsp.buf.definition), "LSP: go to definition")
  map("n", "gD", vim.lsp.buf.declaration, "LSP: go to declaration")
  map("n", "gi", fzf_or("lsp_implementations", vim.lsp.buf.implementation), "LSP: go to implementation")
  map("n", "gy", fzf_or("lsp_typedefs", vim.lsp.buf.type_definition), "LSP: go to type definition")
  map("n", "gr", fzf_or("lsp_references", vim.lsp.buf.references), "LSP: references")

  -- Hover / signature.
  -- `K` is auto-mapped by Neovim 0.11+ when LSP attaches; we override it
  -- only to set a desc field for which-key.
  map("n", "K", vim.lsp.buf.hover, "LSP: hover")
  map({ "i", "n" }, "<C-k>", vim.lsp.buf.signature_help, "LSP: signature help")

  -- Refactor / actions.
  map("n", "<leader>rn", vim.lsp.buf.rename, "LSP: rename")
  map({ "n", "v" }, "<leader>ca", fzf_or("lsp_code_actions", vim.lsp.buf.code_action), "LSP: code action")

  -- Diagnostics.
  map("n", "[d", function()
    vim.diagnostic.jump({ count = -1, float = true })
  end, "Diagnostic: prev")
  map("n", "]d", function()
    vim.diagnostic.jump({ count = 1, float = true })
  end, "Diagnostic: next")
  map("n", "<leader>cd", vim.diagnostic.open_float, "Diagnostic: line float")

  -- Document / workspace symbols (fzf-lua only — built-in has no picker).
  map("n", "<leader>cs", fzf_or("lsp_document_symbols", function()
    vim.lsp.buf.document_symbol()
  end), "LSP: document symbols")
  map("n", "<leader>cS", fzf_or("lsp_live_workspace_symbols", function()
    vim.lsp.buf.workspace_symbol()
  end), "LSP: workspace symbols")

  -- Format (delegates to conform.nvim if installed; otherwise LSP).
  map({ "n", "v" }, "<leader>cf", function()
    local ok, conform = pcall(require, "conform")
    if ok then
      conform.format({ async = true, lsp_format = "fallback" })
    else
      vim.lsp.buf.format({ async = true })
    end
  end, "LSP: format buffer")
end

local function make_on_attach(user_on_attach)
  return function(client, bufnr)
    lsp_buf_keymaps(client, bufnr)
    if type(user_on_attach) == "function" then
      user_on_attach(client, bufnr)
    end
  end
end

-- Default LSP client config (generic).
--
-- This is NOT server-specific. nvim-lspconfig provides server defaults (cmd,
-- filetypes, root markers, and often server settings). Here we only set values
-- that are safe and useful as global defaults.
local function default_server_config()
  local capabilities = vim.lsp.protocol.make_client_capabilities()
  capabilities = with_blink_capabilities(capabilities)

  return {
    -- Start LSP automatically when opening matching files.
    -- Default: true (Neovim / nvim-lspconfig defaults).
    autostart = true,

    -- Base client capabilities advertised to servers.
    -- Default: vim.lsp.protocol.make_client_capabilities().
    --
    -- If you later install a completion plugin like nvim-cmp, you'd typically
    -- replace/extend this with its helper (see SERVER_CONFIG_TEMPLATE).
    capabilities = capabilities,

    -- Common nvim-lspconfig flag (applies to many servers).
    -- Default: 150ms (used by nvim-lspconfig examples and many setups).
    flags = {
      debounce_text_changes = 150,
    },
  }
end

local function has_new_lsp_api()
  -- Neovim 0.11+ API:
  -- - `vim.lsp.config(name, cfg)` (callable; may be a function or callable table)
  -- - `vim.lsp.enable(name)`
  return is_callable(vim.lsp.config) and type(vim.lsp.enable) == "function"
end

local function setup_server_new_api(name, cfg)
  -- With Neovim 0.11+, configs from runtimepath (including nvim-lspconfig's
  -- `lsp/<name>.lua`) are discovered automatically. We only provide overrides.
  vim.lsp.config(name, cfg)
  local ok, err = pcall(vim.lsp.enable, name)
  if not ok then
    notify_warn(("vim.lsp.enable(%s) failed: %s"):format(name, tostring(err)))
  end
end

function M.setup()
  -- Diagnostics UI tweaks (optional).
  apply_diagnostic_defaults()

  local use_new = has_new_lsp_api()
  if not use_new then
    -- We intentionally avoid `require("lspconfig")` because the legacy framework
    -- is deprecated and will be removed in nvim-lspconfig v3.
    notify_warn(
      "Neovim 0.11+ is required for this LSP config (vim.lsp.config/vim.lsp.enable)."
    )
    return
  end

  for name, spec in pairs(SERVERS) do
    if spec.enable then
      -- Allow `config` to be a function so it can pcall-require optional
      -- helpers (e.g. schemastore.nvim) without erroring when the helper
      -- plugin isn't installed yet.
      local user_cfg
      if type(spec.config) == "function" then
        local ok_cfg, cfg_or_err = pcall(spec.config)
        user_cfg = ok_cfg and cfg_or_err or {}
        if not ok_cfg then
          notify_warn(("LSP %s config() failed: %s"):format(name, tostring(cfg_or_err)))
        end
      else
        user_cfg = spec.config or {}
      end

      -- Apply generic defaults, then user overrides.
      -- Server-specific defaults come from nvim-lspconfig's `lsp/<name>.lua`.
      local cfg = merge(default_server_config(), user_cfg)

      -- Wrap on_attach so we wire global per-buffer LSP keymaps
      -- (see lsp_buf_keymaps above) then call any server-specific
      -- on_attach the user provided in SERVERS[name].config.on_attach.
      cfg.on_attach = make_on_attach(cfg.on_attach)

      setup_server_new_api(name, cfg)
    end
  end

  -- If you want to inspect what configs exist (for discovery/debugging):
  -- - Neovim 0.11+: :checkhealth vim.lsp
  -- - All versions: :LspInfo
  --
  -- For a list of supported server names, see:
  -- - `:help lspconfig-all`
  -- - https://github.com/neovim/nvim-lspconfig
end

-- Export the template so you can reference it in other files if you want.
M.SERVER_CONFIG_TEMPLATE = SERVER_CONFIG_TEMPLATE

return M

