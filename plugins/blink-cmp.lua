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
  -- - https://cmp.saghen.dev/configuration/general.html
  -- - https://cmp.saghen.dev/configuration/reference.html
  --
  -- This table starts with upstream defaults (with comments), then applies our
  -- local customizations at the end.

  local opts = {
    -- **keymap.preset** (default: "default"):
    -- - "default"   : <C-Space> show, <C-y> accept, <C-n>/<C-p> navigate
    -- - "super-tab" : <Tab>/<S-Tab> navigate & accept
    -- - "enter"     : <Enter> to accept
    -- - "none"      : no mappings
    -- Per-key overrides may be set alongside the preset.
    keymap = {
      preset = "default",
    },

    -- **appearance** (default: see upstream): visual settings for the menu/icons.
    appearance = {
      -- **nerd_font_variant** (default: "mono"):
      -- - "mono"   : "Nerd Font Mono" (narrow glyphs)
      -- - "normal" : "Nerd Font" (wider glyphs; matters for alignment)
      nerd_font_variant = "mono",

      -- **use_nvim_cmp_as_default** (default: false): map blink's highlight
      -- groups to nvim-cmp's, so existing colorschemes "just work".
      use_nvim_cmp_as_default = false,

      -- **kind_icons** (default: full LSP-kind set from upstream): icon shown
      -- next to each completion item kind. Leave nil/unset to keep upstream's
      -- defaults (covers Function, Method, Class, Module, Snippet, ...).
      -- kind_icons = { ... },
    },

    -- **completion** (default: see upstream).
    completion = {
      -- **completion.keyword** (default: prefix matching).
      keyword = {
        -- - "prefix" (default): only the part before the cursor is matched.
        -- - "full"            : the entire keyword under the cursor is matched.
        range = "prefix",
      },

      -- **completion.trigger** (default: show on every keystroke).
      trigger = {
        -- **show_on_keyword** (default: true): show when typing a keyword char.
        show_on_keyword = true,
        -- **show_on_trigger_character** (default: true): show on LSP trigger chars.
        show_on_trigger_character = true,
        -- **show_in_snippet** (default: true): show menu while inside an active snippet.
        show_in_snippet = true,
        -- **show_on_blocked_trigger_characters** (default: { " ", "\n", "\t" }):
        -- characters that do NOT trigger the menu even if they're trigger chars.
        show_on_blocked_trigger_characters = { " ", "\n", "\t" },
      },

      -- **completion.list** (default: see upstream).
      list = {
        -- **max_items** (default: 200): cap on completion items displayed.
        max_items = 200,
        selection = {
          -- **preselect** (default: true): pre-select the first item.
          preselect = true,
          -- **auto_insert** (default: false): selecting an item inserts it
          -- immediately (useful for ghost-text-style workflows).
          auto_insert = false,
        },
      },

      -- **completion.accept** (default: see upstream).
      accept = {
        -- **create_undo_point** (default: true): split undo before insertion.
        create_undo_point = true,
        auto_brackets = {
          -- **enabled** (default: true): auto-insert brackets for functions.
          enabled = true,
        },
      },

      -- **completion.menu** (default: see upstream).
      menu = {
        -- **enabled** (default: true): show the completion menu.
        enabled = true,
        -- **min_width** (default: 15): minimum menu width.
        min_width = 15,
        -- **max_height** (default: 10): maximum menu height (lines).
        max_height = 10,
        -- **border** (default: "none"): nvim_open_win-style border.
        border = "none",
        -- **winblend** (default: 0): transparency, 0-100.
        winblend = 0,
        -- **scrollbar** (default: true): show menu scrollbar.
        scrollbar = true,
        -- **auto_show** (default: true): show automatically when triggered.
        auto_show = true,
      },

      -- **completion.documentation** (default: auto_show = false).
      documentation = {
        -- **auto_show** (default: false): only show docs when manually triggered.
        auto_show = false,
        -- **auto_show_delay_ms** (default: 500): delay before docs appear (if auto_show).
        auto_show_delay_ms = 500,
        -- **treesitter_highlighting** (default: true): syntax-highlight the doc window.
        treesitter_highlighting = true,
        window = {
          -- **min_width / max_width / max_height** (defaults: 10 / 60 / 20).
          min_width = 10,
          max_width = 60,
          max_height = 20,
          -- **border** (default: "padded").
          border = "padded",
          -- **winblend** (default: 0).
          winblend = 0,
          -- **scrollbar** (default: true).
          scrollbar = true,
        },
      },

      -- **completion.ghost_text** (default: enabled = false).
      ghost_text = {
        enabled = false,
      },
    },

    -- **sources** (default: see upstream): which providers feed the completion list.
    sources = {
      -- **default** (default: { "lsp", "path", "snippets", "buffer" }):
      -- order matters; earlier providers rank higher when scores tie.
      default = { "lsp", "path", "snippets", "buffer" },

      -- **providers** (default: see upstream): per-provider overrides.
      -- Leave unset to use upstream's reasonable per-provider defaults.
      -- providers = {
      --   lsp      = { ... },
      --   path     = { ... },
      --   snippets = { ... },
      --   buffer   = { ... },
      -- },
    },

    -- **fuzzy** (default: see upstream): fuzzy matching engine.
    fuzzy = {
      -- **implementation** (default: "prefer_rust_with_warning"):
      -- - "prefer_rust_with_warning" : Rust matcher; warns if unavailable.
      -- - "prefer_rust"               : Rust matcher; silent Lua fallback.
      -- - "rust"                      : Rust matcher only (errors if missing).
      -- - "lua"                       : Pure-Lua matcher (slower, no binary).
      implementation = "prefer_rust_with_warning",

      -- **frecency.enabled** (default: true): boost recently/frequently used items.
      -- Replaces the deprecated top-level `use_frecency` (removed in v2.0.0).
      frecency = {
        enabled = true,
      },

      -- **use_proximity** (default: true): boost items defined near the cursor.
      -- (Still a top-level key in blink.cmp v1; may move under `proximity = {...}`
      -- in a future major version — track upstream deprecations.)
      use_proximity = true,

      -- **prebuilt_binaries** (default: download = true).
      prebuilt_binaries = {
        download = true,
        ignore_version_mismatch = false,
      },
    },

    -- **signature** (default: enabled = false): LSP signature help window.
    signature = {
      enabled = false,
    },

    -- **snippets** (default: preset = "default" using vim.snippet).
    snippets = {
      -- **preset** (default: "default"):
      -- - "default"        : vim.snippet (Neovim 0.10+)
      -- - "luasnip"        : delegate to luasnip
      -- - "mini_snippets"  : delegate to mini.snippets
      preset = "default",
    },

    -- **cmdline** (default: see upstream): command-line completion behavior.
    -- Leave unset unless you want richer ':' completion.
    -- cmdline = { ... },
  }

  -- Local customization -------------------------------------------------------
  --
  -- Your system uses <C-Space> for input methods, so we disable blink's default
  -- and provide <leader>c instead.
  --
  -- NOTE: <leader> is <Space> (set in init.lua), so this mapping fires on
  -- "<Space>c" in INSERT mode. If that's awkward in practice, swap for <C-c>
  -- or any other free chord here.
  opts.keymap["<C-space>"] = false
  opts.keymap["<leader>c"] = { "show", "show_documentation", "hide_documentation" }

  blink.setup(opts)
end

return M
