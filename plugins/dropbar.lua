local M = {}

-- dropbar.nvim configuration
-- Provides IDE-like breadcrumbs in the winbar with dropdown menus
-- Supports LSP, Treesitter, Markdown, Path, and Terminal sources
function M.setup()
  local ok, dropbar = pcall(require, "dropbar")
  if not ok then
    vim.notify("dropbar.nvim not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- dropbar.nvim configuration
  --
  -- Upstream docs:
  -- - https://github.com/Bekaboo/dropbar.nvim
  -- - `:help dropbar`
  --
  -- Full default configuration (copied from upstream `lua/dropbar/configs.lua`)
  -- with comments, so you can customize it later without hunting through docs.

  local utils = require("dropbar.utils")
  local api = require("dropbar.api")

  local function eval(opt, ...)
    if opt and vim.is_callable(opt) then
      return opt(...)
    end
    return opt
  end

  local opts
  opts = {
    icons = {
      enable = true,
      kinds = {
        -- Directory icon and highlighting getter, set to empty string to disable.
        ---@type fun(path: string): string, string?|string?
        dir_icon = function(_)
          return opts.icons.kinds.symbols.Folder, "DropBarIconKindFolder"
        end,

        -- File icon and highlighting getter, set to empty string to disable.
        ---@type fun(path: string): string, string?|string?
        file_icon = function(path)
          local icon_kind_opts = opts.icons.kinds
          local file_icon = icon_kind_opts.symbols.File
          local file_icon_hl = "DropBarIconKindFile"
          local devicons_ok, devicons = pcall(require, "nvim-web-devicons")
          if not devicons_ok then
            return file_icon, file_icon_hl
          end

          -- Try to find icon using the filename, explicitly disable the default icon so
          -- that we can try to find the icon using the filetype if the filename does
          -- not have a corresponding icon.
          local devicon, devicon_hl = devicons.get_icon(
            vim.fs.basename(path),
            vim.fn.fnamemodify(path, ":e"),
            { default = false }
          )

          -- No corresponding devicon found using the filename, try finding icon with
          -- filetype if the file is loaded as a buf in nvim.
          if not devicon then
            local buf = vim.iter(vim.api.nvim_list_bufs()):find(function(bufnr)
              return vim.api.nvim_buf_get_name(bufnr) == path
            end)
            if buf then
              local filetype = vim.api.nvim_get_option_value("filetype", { buf = buf })
              devicon, devicon_hl = devicons.get_icon_by_filetype(filetype)
            end
          end

          file_icon = devicon and (devicon .. " ") or file_icon
          file_icon_hl = devicon_hl

          return file_icon, file_icon_hl
        end,

        -- Symbol kind -> icon mapping.
        symbols = {
          Array = "󰅪 ",
          BlockMappingPair = "󰅩 ",
          Boolean = " ",
          BreakStatement = "󰙧 ",
          Call = "󰃷 ",
          CaseStatement = "󱃙 ",
          Class = " ",
          Color = "󰏘 ",
          Constant = "󰏿 ",
          Constructor = " ",
          ContinueStatement = "→ ",
          Copilot = " ",
          Declaration = "󰙠 ",
          Delete = "󰩺 ",
          DoStatement = "󰑖 ",
          Element = "󰅩 ",
          Enum = " ",
          EnumMember = " ",
          Event = " ",
          Field = " ",
          File = "󰈔 ",
          Folder = "󰉋 ",
          ForStatement = "󰑖 ",
          Function = "󰊕 ",
          GotoStatement = "󰁔 ",
          Identifier = "󰀫 ",
          IfStatement = "󰇉 ",
          Interface = " ",
          Keyword = "󰌋 ",
          List = "󰅪 ",
          Log = "󰦪 ",
          Lsp = " ",
          Macro = "󰁌 ",
          MarkdownH1 = "󰉫 ",
          MarkdownH2 = "󰉬 ",
          MarkdownH3 = "󰉭 ",
          MarkdownH4 = "󰉮 ",
          MarkdownH5 = "󰉯 ",
          MarkdownH6 = "󰉰 ",
          Method = "󰆧 ",
          Module = "󰏗 ",
          Namespace = "󰅩 ",
          Null = "󰢤 ",
          Number = "󰎠 ",
          Object = "󰅩 ",
          Operator = "󰆕 ",
          Package = "󰆦 ",
          Pair = "󰅪 ",
          Property = " ",
          Reference = "󰦾 ",
          Regex = " ",
          Repeat = "󰑖 ",
          Return = "󰌑 ",
          Rule = "󰅩 ",
          RuleSet = "󰅩 ",
          Scope = "󰅩 ",
          Section = "󰅩 ",
          Snippet = "󰩫 ",
          Specifier = "󰦪 ",
          Statement = "󰅩 ",
          String = "󰉾 ",
          Struct = " ",
          SwitchStatement = "󰺟 ",
          Table = "󰅩 ",
          Terminal = " ",
          Text = " ",
          Type = " ",
          TypeParameter = "󰆩 ",
          Unit = " ",
          Value = "󰎠 ",
          Variable = "󰀫 ",
          WhileStatement = "󰑖 ",
        },
      },
      ui = {
        bar = {
          separator = " ",
          extends = "…",
        },
        menu = {
          separator = " ",
          indicator = " ",
        },
      },
    },

    symbol = {
      -- Called when clicking a symbol in the bar/menu (or pressing <CR> in menu).
      -- Default toggles dropdown menus and jumps to definitions.
      on_click = function(symbol)
        -- Update current context highlights if the symbol is shown inside a menu.
        if symbol.entry and symbol.entry.menu then
          symbol.entry.menu:update_current_context_hl(symbol.entry.idx)
        elseif symbol.bar then
          symbol.bar:update_current_context_hl(symbol.bar_idx)
        end

        -- Determine menu configs.
        local prev_win = nil ---@type integer?
        local prev_buf = nil ---@type integer?
        local entries_source = nil ---@type dropbar_symbol_t[]?
        local init_cursor = nil ---@type integer[]?
        local win_configs = {}
        if symbol.bar then
          prev_win = symbol.bar.win
          prev_buf = symbol.bar.buf
          entries_source = symbol.opts.siblings
          init_cursor = symbol.opts.sibling_idx and { symbol.opts.sibling_idx, 0 }
          if symbol.bar.in_pick_mode then
            local function tbl_sum(tbl)
              local sum = 0
              for _, v in ipairs(tbl) do
                sum = sum + v
              end
              return sum
            end
            win_configs.relative = "win"
            win_configs.win = vim.api.nvim_get_current_win()
            win_configs.row = 0
            win_configs.col = symbol.bar.padding.left
              + tbl_sum(vim.tbl_map(function(component)
                return component:displaywidth() + symbol.bar.separator:displaywidth()
              end, vim.tbl_filter(function(component)
                return component.bar_idx < symbol.bar_idx
              end, symbol.bar.components)))
          end
        elseif symbol.entry and symbol.entry.menu then
          prev_win = symbol.entry.menu.win
          prev_buf = symbol.entry.menu.buf
          entries_source = symbol.opts.children
        end

        -- Toggle existing menu.
        if symbol.menu then
          symbol.menu:toggle({
            prev_win = prev_win,
            prev_buf = prev_buf,
            win_configs = win_configs,
          })
          return
        end

        -- Create a new menu for the symbol.
        if not entries_source or vim.tbl_isempty(entries_source) then
          return
        end

        local menu = require("dropbar.menu")
        local configs = require("dropbar.configs")
        symbol.menu = menu.dropbar_menu_t:new({
          prev_win = prev_win,
          prev_buf = prev_buf,
          cursor = init_cursor,
          win_configs = win_configs,
          entries = vim.tbl_map(function(sym)
            local menu_indicator_icon = configs.opts.icons.ui.menu.indicator
            local menu_indicator_on_click = nil
            if not sym.children or vim.tbl_isempty(sym.children) then
              menu_indicator_icon = string.rep(" ", vim.fn.strdisplaywidth(menu_indicator_icon))
              menu_indicator_on_click = false
            end
            return menu.dropbar_menu_entry_t:new({
              components = {
                sym:merge({
                  name = "",
                  icon = menu_indicator_icon,
                  icon_hl = "dropbarIconUIIndicator",
                  on_click = menu_indicator_on_click,
                }),
                sym:merge({
                  on_click = function()
                    local root_menu = symbol.menu and symbol.menu:root()
                    if root_menu then
                      root_menu:close(false)
                    end
                    sym:jump()
                  end,
                }),
              },
            })
          end, entries_source),
        })
        symbol.menu:toggle()
      end,

      -- Reorient source window while previewing a symbol (default: no-op).
      preview = {
        reorient = function(_, _) end,
      },

      -- Reorient source window after jumping to a symbol (default: no-op).
      jump = {
        reorient = function(_, _) end,
      },
    },

    bar = {
      -- Controls whether to attach dropbar to the current buffer and window.
      enable = function(buf, win, _)
        buf = vim._resolve_bufnr(buf)
        if not vim.api.nvim_buf_is_valid(buf) or not vim.api.nvim_win_is_valid(win) then
          return false
        end

        if
          vim.fn.win_gettype(win) ~= ""
          or vim.wo[win].winbar ~= ""
          or vim.bo[buf].ft == "help"
        then
          return false
        end

        -- Exclude very large files (> 1MB) for performance.
        local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(buf))
        if stat and stat.size > 1024 * 1024 then
          return false
        end

        return vim.bo[buf].bt == "terminal"
          or vim.bo[buf].ft == "markdown"
          or pcall(vim.treesitter.get_parser, buf)
          or not vim.tbl_isempty(vim.lsp.get_clients({
            bufnr = buf,
            method = "textDocument/documentSymbol",
          }))
      end,

      -- When to evaluate enable() and attach dropbar.
      attach_events = {
        "TermOpen",
        "BufEnter",
        "BufWinEnter",
        "BufWritePost",
        "FileType",
        "LspAttach",
      },

      -- Debounced updates for smoother scrolling.
      update_debounce = 32,

      -- Which events trigger bar updates.
      update_events = {
        win = { "CursorMoved", "WinResized" },
        buf = { "BufModifiedSet", "FileChangedShellPost", "TextChanged", "ModeChanged" },
        global = { "DirChanged", "VimResized" },
      },

      hover = true, -- requires 'mousemoveevent'

      -- Sources shown in the bar (path + fallback to lsp/treesitter, etc).
      sources = function(buf, _)
        local sources = require("dropbar.sources")
        if vim.bo[buf].ft == "markdown" then
          return { sources.path, sources.markdown }
        end
        if vim.bo[buf].buftype == "terminal" then
          return { sources.terminal }
        end
        return {
          sources.path,
          utils.source.fallback({ sources.lsp, sources.treesitter }),
        }
      end,

      padding = { left = 1, right = 1 },
      pick = { pivots = "abcdefghijklmnopqrstuvwxyz" },
      truncate = true,

      -- Periodic cleanup (removes bars from invalid buffers/windows).
      gc = { interval = 60000 },
    },

    menu = {
      preview = true,
      hover = true,
      quick_navigation = true,
      entry = { padding = { left = 1, right = 1 } },
      scrollbar = { enable = true, background = true },

      -- Keymaps inside dropdown menus.
      keymaps = {
        ["q"] = "<C-w>q",
        ["<Esc>"] = "<C-w>q",
        ["<LeftMouse>"] = function()
          local menu = utils.menu.get_current()
          if not menu then
            return
          end
          local mouse = vim.fn.getmousepos()
          local clicked_menu = utils.menu.get({ win = mouse.winid })
          -- If clicked on a menu, invoke the corresponding click action,
          -- else close all menus and set the cursor to the clicked window.
          if clicked_menu then
            clicked_menu:click_at({ mouse.line, mouse.column - 1 }, nil, 1, "l")
            return
          end
          utils.menu.exec("close")
          utils.bar.exec("update_current_context_hl")
          if vim.api.nvim_win_is_valid(mouse.winid) then
            vim.api.nvim_set_current_win(mouse.winid)
          end
        end,
        ["<CR>"] = function()
          local menu = utils.menu.get_current()
          if not menu then
            return
          end
          local cursor = vim.api.nvim_win_get_cursor(menu.win)
          local component = menu.entries[cursor[1]]:first_clickable(cursor[2])
          if component then
            menu:click_on(component, nil, 1, "l")
          end
        end,
        ["<MouseMove>"] = function()
          local menu = utils.menu.get_current()
          if not menu then
            return
          end
          local mouse = vim.fn.getmousepos()
          if opts.menu.hover then
            utils.menu.update_hover_hl(mouse)
          end
          if opts.menu.preview then
            utils.menu.update_preview(mouse)
          end
        end,
        ["i"] = function()
          local menu = utils.menu.get_current()
          if not menu then
            return
          end
          menu:fuzzy_find_open()
        end,
      },

      -- Window config for dropdown menus (uses nvim_open_win()).
      win_configs = {
        style = "minimal",
        row = function(menu)
          return (menu.prev_menu and menu.prev_menu.clicked_at and (menu.prev_menu.clicked_at[1] - vim.fn.line("w0"))) or 0
        end,
        col = function(menu)
          if menu.prev_menu then
            return menu.prev_menu._win_configs.width
              + ((menu.prev_menu.scrollbar and menu.prev_menu.scrollbar.background and 1) or 0)
          end
          local mouse = vim.fn.getmousepos()
          local bar = utils.bar.get({ win = menu.prev_win })
          if not bar then
            return mouse.wincol
          end
          local _, range = bar:get_component_at(math.max(0, mouse.wincol - 1))
          return range and range.start or mouse.wincol
        end,
        relative = "win",
        win = function(menu)
          return (menu.prev_menu and menu.prev_menu.win) or vim.fn.getmousepos().winid
        end,
        height = function(menu)
          return math.max(1, math.min(#menu.entries, (vim.go.pumheight ~= 0 and vim.go.pumheight) or math.ceil(vim.go.lines / 4)))
        end,
        width = function(menu)
          local min_width = (vim.go.pumwidth ~= 0 and vim.go.pumwidth) or 8
          if vim.tbl_isempty(menu.entries) then
            return min_width
          end
          return math.max(min_width, math.max(unpack(vim.tbl_map(function(entry)
            return entry:displaywidth()
          end, menu.entries))))
        end,
        zindex = function(menu)
          if not menu.prev_menu then
            return
          end
          return (menu.prev_menu.scrollbar and menu.prev_menu.scrollbar.thumb and vim.api.nvim_win_get_config(menu.prev_menu.scrollbar.thumb).zindex)
            or vim.api.nvim_win_get_config(menu.prev_win).zindex
        end,
      },
    },

    -- Fuzzy finder configuration for dropbar menus (requires fzf-native).
    fzf = {
      win_configs = {
        relative = "win",
        anchor = "NW",
        height = 1,
        win = function(menu)
          return menu.win
        end,
        width = function(menu)
          local function border_width(border)
            if not border then
              border = vim.go.winborder
            end

            if type(border) == "string" then
              if border == "" or border == "none" or border == "shadow" then
                return 0
              end
              return 2
            end

            local left, right = 1, 1
            if ((#border == 1 and border[1] == "") or (#border == 4 and border[4] == "") or (#border == 8 and border[8] == "")) then
              left = 0
            end
            if ((#border == 1 and border[1] == "") or (#border == 4 and border[4] == "") or (#border == 8 and border[4] == "")) then
              right = 0
            end
            return left + right
          end

          local menu_width = menu._win_configs.width + border_width(menu._win_configs.border)
          local self_width = menu._win_configs.width
          local self_border = border_width(
            (opts.fzf.win_configs and eval(opts.fzf.win_configs.border, menu))
              or (menu.fzf_win_configs and eval(menu.fzf_win_configs.border, menu))
              or menu._win_configs.border
          )

          if self_width + self_border > menu_width then
            return self_width - self_border
          else
            return menu_width - self_border
          end
        end,
        row = function(menu)
          local menu_border = menu._win_configs.border or vim.go.winborder
          if type(menu_border) == "string" and menu_border ~= "shadow" and menu_border ~= "none" and menu_border ~= "" then
            return menu._win_configs.height + 1
          elseif menu_border == "none" or menu_border == "" then
            return menu._win_configs.height
          end
          local len_menu_border = #menu_border
          if (len_menu_border == 1 and menu_border[1] ~= "")
            or ((len_menu_border == 2 or len_menu_border == 4) and menu_border[2] ~= "")
            or (len_menu_border == 8 and menu_border[8] ~= "") then
            return menu._win_configs.height + 1
          else
            return menu._win_configs.height
          end
        end,
        col = function(menu)
          local menu_border = menu._win_configs.border or vim.go.winborder
          if type(menu_border) == "string" and menu_border ~= "shadow" and menu_border ~= "none" and menu_border ~= "" then
            return -1
          end
          if type(menu_border) == "table" and menu_border[#menu_border] ~= "" then
            return -1
          end
          return 0
        end,
      },

      keymaps = {
        ["<LeftMouse>"] = function()
          local menu = utils.menu.get_current()
          if not menu then
            return
          end
          local mouse = vim.fn.getmousepos()
          if not mouse then
            return
          end
          if mouse.winid ~= menu.win then
            local default_func = opts.menu.keymaps["<LeftMouse>"]
            if type(default_func) == "function" then
              default_func()
            end
            menu:fuzzy_find_close()
            return
          elseif mouse.winrow > vim.api.nvim_buf_line_count(menu.buf) then
            return
          end
          vim.api.nvim_win_set_cursor(menu.win, { mouse.line, mouse.column - 1 })
          menu:fuzzy_find_click_on_entry(function(entry)
            return entry:get_component_at(mouse.column - 1, true)
          end)
        end,
        ["<MouseMove>"] = function()
          local menu = utils.menu.get_current()
          if not menu then
            return
          end
          local mouse = vim.fn.getmousepos()
          if not mouse then
            return
          end
          if mouse.winid ~= menu.win
            or mouse.line <= 0
            or mouse.column <= 0
            or mouse.winrow > (#menu.entries + 1) then
            menu = menu:root()
            if menu then
              menu:finish_preview(true)
              if opts.menu.hover then
                menu:update_hover_hl()
              end
            end
            return
          end
          if opts.menu.preview then
            menu:preview_symbol_at({ mouse.line, mouse.column - 1 }, true)
          end
          if opts.menu.hover then
            menu:update_hover_hl({ mouse.line, mouse.column - 1 })
          end
        end,
        ["<Up>"] = api.fuzzy_find_prev,
        ["<Down>"] = api.fuzzy_find_next,
        ["<C-k>"] = api.fuzzy_find_prev,
        ["<C-j>"] = api.fuzzy_find_next,
        ["<C-p>"] = api.fuzzy_find_prev,
        ["<C-n>"] = api.fuzzy_find_next,
        ["<CR>"] = api.fuzzy_find_click,
        ["<S-Enter>"] = function()
          api.fuzzy_find_click(-1)
        end,
      },

      prompt = "%#htmlTag# ",
      char_pattern = "[%w%p]",
      retain_inner_spaces = true,
      fuzzy_find_on_click = true,
    },

    -- Source-specific defaults (path/treesitter/lsp/markdown/terminal).
    sources = {
      path = {
        max_depth = 16,
        relative_to = function(_, win)
          local ok2, cwd = pcall(vim.fn.getcwd, win)
          return ok2 and cwd or vim.fn.getcwd()
        end,
        filter = function(_)
          return true
        end,
        modified = function(sym)
          return sym
        end,
        preview = true,
        min_widths = {},
      },

      treesitter = {
        max_depth = 16,
        name_regex = [=[[#~!@\*&.]*[[:keyword:]]\+!\?]=]
          .. [=[\(\(\(->\)\+\|-\+\|\.\+\|:\+\|\s\+\)\?[#~!@\*&.]*[[:keyword:]]\+!\?\)*]=],
        valid_types = {
          "block_mapping_pair",
          "array",
          "boolean",
          "break_statement",
          "call",
          "case_statement",
          "class",
          "constant",
          "constructor",
          "continue_statement",
          "delete",
          "do_statement",
          "element",
          "enum",
          "enum_member",
          "event",
          "for_statement",
          "function",
          "goto_statement",
          "if_statement",
          "interface",
          "keyword",
          "macro",
          "method",
          "namespace",
          "null",
          "number",
          "operator",
          "package",
          "pair",
          "property",
          "reference",
          "repeat",
          "return_statement",
          "rule",
          "rule_set",
          "scope",
          "section",
          "specifier",
          "struct",
          "switch_statement",
          "table",
          "type",
          "type_parameter",
          "unit",
          "value",
          "variable",
          "while_statement",
          "declaration",
          "field",
          "identifier",
          "object",
          "statement",
        },
        min_widths = {},
      },

      lsp = {
        max_depth = 16,
        valid_symbols = {
          "File",
          "Module",
          "Namespace",
          "Package",
          "Class",
          "Method",
          "Property",
          "Field",
          "Constructor",
          "Enum",
          "Interface",
          "Function",
          "Variable",
          "Constant",
          "String",
          "Number",
          "Boolean",
          "Array",
          "Object",
          "Keyword",
          "Null",
          "EnumMember",
          "Struct",
          "Event",
          "Operator",
          "TypeParameter",
        },
        request = {
          ttl_init = 60,
          interval = 1000,
        },
        min_widths = {},
      },

      markdown = {
        max_depth = 6,
        parse = {
          look_ahead = 200,
        },
        min_widths = {},
      },

      terminal = {
        icon = function(_)
          return opts.icons.kinds.symbols.Terminal
        end,
        name = vim.api.nvim_buf_get_name,
        show_current = true,
      },
    },
  }

  dropbar.setup(opts)
end

return M
