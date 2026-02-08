local M = {}

function M.setup()
  local ok, blink = pcall(require, "blink.cmp")
  if not ok then
    vim.notify("blink.cmp not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- blink.cmp configuration
  --
  -- Upstream docs:
  -- - https://github.com/saghen/blink.cmp
  -- - https://cmp.saghen.dev/installation/
  -- - https://cmp.saghen.dev/configuration/
  --
  -- Philosophy of this config:
  -- - Keep it close to upstream recommended defaults
  -- - Make the key behavior explicit so it's easy to customize later
  -- - Let blink.cmp manage its own insert-mode mappings via `keymap.preset`
  --
  -- Keymap presets (from upstream docs):
  -- - "default"   : built-in completion-like (C-y to accept)
  -- - "super-tab" : VSCode-like (Tab to accept)
  -- - "enter"     : Enter to accept
  -- - "none"      : no mappings
  blink.setup({
    keymap = {
      preset = "default",

      -- Your system uses <C-Space>, so we disable blink's default binding and
      -- use <leader>c instead (applies in insert mode).
      --
      -- Docs: https://cmp.saghen.dev/configuration/keymap.html
      ["<C-space>"] = false,
      ["<leader>c"] = { "show", "show_documentation", "hide_documentation" },
    },

    appearance = {
      -- "mono" (default) for "Nerd Font Mono" or "normal" for "Nerd Font"
      -- Adjusts spacing so icons align nicely.
      nerd_font_variant = "mono",
    },

    completion = {
      documentation = {
        -- Only show docs when manually triggered (<leader>c when menu is open).
        -- Upstream "recommended default" config sets this to false.
        auto_show = false,
      },
    },

    sources = {
      -- Default list of enabled providers.
      -- Keep it explicit so it's easy to extend later.
      default = { "lsp", "path", "snippets", "buffer" },
    },

    fuzzy = {
      -- Rust matcher for typo resistance and performance.
      -- Falls back if the binary isn't available.
      implementation = "prefer_rust_with_warning",
    },
  })
end

return M
