local M = {}

function M.setup()
  local ok, flash = pcall(require, "flash")
  if not ok then
    vim.notify("flash.nvim not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- flash.nvim configuration
  --
  -- Upstream docs:
  -- - https://github.com/folke/flash.nvim
  -- - `:help flash`
  --
  -- Replaces / augments built-in motions (f, F, t, T, /, ?, ;) with labeled
  -- jump targets — type `s<two chars>` and labels appear over every matching
  -- pair so you can teleport with one keystroke.
  --
  -- Three primary modes:
  --   `s`   in n/x/o : jump anywhere (search-based)
  --   `S`   in n/x/o : jump by treesitter node (e.g. function, statement)
  --   `r`   in o     : remote-op — apply an operator at a remote location
  --                    (e.g. `yr` then jump to a position, yank that text)

  local opts = {
    -- **labels** (default: "asdfghjklqwertyuiopzxcvbnm"): pool of single
    -- characters used as jump labels. Home-row first.
    labels = "asdfghjklqwertyuiopzxcvbnm",

    -- **search** (default: see below): how the search engine matches.
    search = {
      -- **multi_window** (default: true): include all visible windows.
      multi_window = true,
      -- **forward** (default: true): search forward by default.
      forward = true,
      -- **wrap** (default: true): wrap around end of file.
      wrap = true,
      -- **mode** (default: "exact"): "exact" | "search" | "fuzzy". "exact"
      -- treats input literally; "fuzzy" allows out-of-order chars.
      mode = "exact",
      -- **incremental** (default: false): re-render labels on every keystroke.
      incremental = false,
      -- **exclude** (default: see below): filetypes/predicates to skip.
      exclude = {
        "notify",
        "cmp_menu",
        "noice",
        "flash_prompt",
        function(win)
          return not vim.api.nvim_win_get_config(win).focusable
        end,
      },
      -- **trigger** (default: ""): keystroke that re-arms search mode after
      -- a label is selected. Empty = single jump per invocation.
      trigger = "",
      -- **max_length** (default: false): cap on the query length; false = no cap.
      max_length = false,
    },

    -- **jump** (default: see below): cursor behaviour on jump.
    jump = {
      -- **jumplist** (default: true): record the pre-jump position in jumplist
      -- so `<C-o>` returns.
      jumplist = true,
      -- **pos** (default: "start"): "start" | "end" | "range".
      pos = "start",
      -- **history** (default: false): add the jump pattern to search history.
      history = false,
      -- **register** (default: false): write the jump pattern to `/` register.
      register = false,
      -- **nohlsearch** (default: false): clear `hlsearch` after a jump.
      nohlsearch = false,
      -- **autojump** (default: false): jump immediately when only one label is
      -- left after typing the query (skips the label-press step).
      autojump = false,
      -- **inclusive** (default: nil): pos override for operator-pending mode.
      inclusive = nil,
      -- **offset** (default: nil): cursor offset after jump.
      offset = nil,
    },

    -- **label** (default: see below): visual properties of jump labels.
    label = {
      -- **uppercase** (default: true): allow capital labels (doubles the pool).
      uppercase = true,
      -- **exclude** (default: ""): chars to exclude from the label pool.
      exclude = "",
      -- **current** (default: true): also label the match the cursor is on.
      current = true,
      -- **after** (default: true): place label after the match.
      after = true,
      -- **before** (default: false): place label before the match.
      before = false,
      -- **style** (default: "overlay"): "eol" | "overlay" | "right_align" |
      -- "inline".
      style = "overlay",
      -- **reuse** (default: "lowercase"): "all" | "lowercase" | "none" — when
      -- to reuse the search input as a label.
      reuse = "lowercase",
      -- **distance** (default: true): order labels by distance from cursor.
      distance = true,
      -- **min_pattern_length** (default: 0): hide labels until query is N chars.
      min_pattern_length = 0,
      -- **rainbow** (default: enabled = false, shade = 5): colorize labels by
      -- distance group.
      rainbow = {
        enabled = false,
        shade = 5,
      },
    },

    -- **highlight** (default: see below): visual treatment of the rest of
    -- the screen while flash is active.
    highlight = {
      -- **backdrop** (default: true): dim non-match areas.
      backdrop = true,
      -- **matches** (default: true): highlight the match text under each label.
      matches = true,
      -- **priority** (default: 5000): extmark priority — high enough to win
      -- over treesitter highlights.
      priority = 5000,
      groups = {
        match = "FlashMatch",
        current = "FlashCurrent",
        backdrop = "FlashBackdrop",
        label = "FlashLabel",
      },
    },

    -- **action** (default: nil): custom function to run on label selection.
    -- nil = the default "jump cursor" behavior.
    action = nil,

    -- **pattern** (default: ""): pre-seeded query string.
    pattern = "",

    -- **continue** (default: false): keep flash active after a jump.
    continue = false,

    -- **config** (default: nil): hook to mutate config per invocation.
    config = nil,

    -- **modes** (default: see below): mode-specific overrides.
    modes = {
      -- **search** (default: enabled=false): augment built-in `/` `?`.
      search = {
        enabled = false, -- leave native `/` alone unless you want labels there
        highlight = { backdrop = false },
        jump = { history = true, register = true, nohlsearch = true },
        search = {
          forward = true,
          mode = "search",
          incremental = false,
        },
      },
      -- **char** (default: enabled=true): augment f/F/t/T with labels for
      -- ALL occurrences of the typed char.
      char = {
        enabled = true,
        config = function(config)
          config.autohide = config.autohide or (vim.fn.mode(true):find("no") and vim.v.operator == "y")
          config.jump_labels = config.jump_labels and vim.v.count == 0 and vim.fn.reg_executing() == "" and vim.fn.reg_recording() == ""
        end,
        autohide = false, -- hide chars after the cursor when active
        jump_labels = false, -- show labels even with single hit
        multi_line = true, -- search across lines (default = within line)
        label = { exclude = "hjkliardc" },
        keys = { "f", "F", "t", "T", ";", "," },
        char_actions = function(motion)
          return {
            [";"] = "next",
            [","] = "prev",
            [motion:lower()] = "next",
            [motion:upper()] = "prev",
          }
        end,
        search = { wrap = false },
        highlight = { backdrop = true },
        jump = { register = false },
      },
      -- **treesitter** (default: enabled=true): jump to nearest treesitter
      -- node (function / statement / block) — invoked by `S`.
      treesitter = {
        labels = "abcdefghijklmnopqrstuvwxyz",
        jump = { pos = "range", autojump = true },
        search = { incremental = false },
        label = { before = true, after = true, style = "inline" },
        highlight = {
          backdrop = false,
          matches = false,
        },
      },
      -- **treesitter_search** (default: enabled=true): search + treesitter.
      treesitter_search = {
        jump = { pos = "range" },
        search = { multi_window = true, wrap = true, incremental = false },
        remote_op = { restore = true },
        label = { before = true, after = true, style = "inline" },
      },
      -- **remote** (default: see below): used by `r` in op-pending mode.
      remote = {
        remote_op = { restore = true, motion = true },
      },
    },

    -- **prompt** (default: see below): UI for the prompt above the cmdline.
    prompt = {
      enabled = true,
      prefix = { { "⚡", "FlashPromptIcon" } },
      win_config = {
        relative = "editor",
        width = 1, -- fraction
        height = 1,
        row = -1, -- 0-indexed from top; -1 = bottom
        col = 0,
        zindex = 1000,
      },
    },

    -- **remote_op** (default: see below): options applied during remote ops.
    remote_op = {
      restore = false, -- restore previous window/cursor after op
      motion = false, -- treat as a motion for op-pending
    },
  }

  -- Local customization -------------------------------------------------------
  --
  -- Defaults are well-tuned. We keep `search.enabled = false` so the native
  -- `/` still works for "find every match across the file" cases (flash
  -- labels are great for jumping; bad for surveying matches).

  flash.setup(opts)
end

return M
