local M = {}

function M.setup()
  local ok, yazi = pcall(require, "yazi")
  if not ok then
    vim.notify("yazi.nvim not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- yazi.nvim configuration
  --
  -- Upstream docs:
  -- - https://github.com/mikavilpas/yazi.nvim
  -- - `:help yazi`
  -- - `:checkhealth yazi`
  --
  -- This table starts with upstream defaults (with comments), then applies our
  -- local customizations at the end.

  local opts = {
    -- **log_level** (default: vim.log.levels.OFF): plugin log verbosity.
    -- Bump to vim.log.levels.DEBUG when troubleshooting (writes to :messages).
    log_level = vim.log.levels.OFF,

    -- **open_for_directories** (default: false): if true, yazi opens when you
    -- edit a directory (acts as a replacement for netrw / nvim-tree).
    open_for_directories = false,

    -- **enable_mouse_support** (default: false): forward mouse events to yazi.
    enable_mouse_support = false,

    -- **open_multiple_tabs** (default: false): when true, selecting multiple
    -- files in yazi opens each in its own tabpage.
    open_multiple_tabs = false,

    -- **chosen_file_path** (default: tempname()-derived): tmp file used to read
    -- the user's selection back from yazi. Override only if you have a reason.
    chosen_file_path = vim.fn.tempname() .. ".chosen",

    -- **floating_window_scaling_factor** (default: 0.9): fraction of the Neovim
    -- window that yazi occupies. 1.0 = fullscreen.
    floating_window_scaling_factor = 0.9,

    -- **yazi_floating_window_winblend** (default: 0): transparency, 0-100.
    yazi_floating_window_winblend = 0,

    -- **yazi_floating_window_border** (default: "rounded"):
    -- - "none" | "single" | "double" | "rounded" | "solid" | "shadow" | "bold"
    -- - or a list of border characters (see `:help nvim_open_win()`)
    yazi_floating_window_border = "rounded",

    -- **yazi_floating_window_zindex** (default: 1): z-index of the floating window.
    yazi_floating_window_zindex = 1,

    -- **highlight_groups** (default: {}): override yazi.nvim highlight groups.
    -- Example:
    --   highlight_groups = {
    --     hovered_buffer = { italic = true },
    --     hovered_buffer_in_same_directory = { italic = false },
    --   }
    highlight_groups = {},

    -- **highlight_hovered_buffers_in_same_directory** (default: false): when true,
    -- buffers in the same directory as the hovered file get visually highlighted.
    highlight_hovered_buffers_in_same_directory = false,

    -- **clipboard_register** (default: "*"): register used when copying paths
    -- from yazi via the picker keymaps.
    clipboard_register = "*",

    -- **use_ya_for_events_reading** (default: true on recent versions): use the
    -- `ya` binary to subscribe to yazi events (enables the richer integrations,
    -- e.g. "hovered buffer" features).
    use_ya_for_events_reading = true,

    -- **use_yazi_client_id_flag** (default: true): use yazi's `--client-id`
    -- flag to identify the spawned process. Disable only if your yazi is old.
    use_yazi_client_id_flag = true,

    -- **forwarded_dap_strategies** (default: {}): nvim-dap strategy names that
    -- should be forwarded to yazi (advanced; usually leave empty).
    forwarded_dap_strategies = {},

    -- **integrations** (default: see upstream): callbacks used by built-in
    -- pickers (grep_in_directory, replace_in_directory, etc). Override these
    -- only if you wire yazi into telescope/fzf-lua/snacks etc.
    integrations = {
      -- grep_in_directory = function(dir) ... end,
      -- grep_in_selected_files = function(files) ... end,
      -- replace_in_directory = function(dir) ... end,
      -- replace_in_selected_files = function(files) ... end,
      -- picker_add_copy_relative_path_action = function(items) ... end,
      -- resolve_relative_path_application = "yazi",
    },

    -- **hooks** (default: no-op): callbacks for yazi lifecycle events.
    hooks = {
      -- yazi_opened = function(preselected_path, yazi_buffer_id, config) end,
      -- yazi_closed_successfully = function(chosen_file, config, state) end,
      -- yazi_opened_multiple_files = function(chosen_files, config, state) end,
    },

    -- **keymaps** (default: see upstream): keys active inside the yazi terminal
    -- buffer. Set a value to `false` to disable that specific mapping.
    keymaps = {
      show_help = "<f1>",
      open_file_in_vertical_split = "<c-v>",
      open_file_in_horizontal_split = "<c-x>",
      open_file_in_tab = "<c-t>",
      grep_in_directory = "<c-s>",
      replace_in_directory = "<c-g>",
      cycle_open_buffers = "<tab>",
      copy_relative_path_to_selected_files = "<c-y>",
      send_to_quickfix_list = "<c-q>",
      change_working_directory = "<c-\\>",
      open_and_pick_window = "<c-o>",
    },
  }

  -- Local customization -------------------------------------------------------
  -- Open yazi when we try to edit a directory (netrw is disabled in init.lua
  -- so yazi has the field to itself).
  opts.open_for_directories = true

  -- Slightly larger floating window than the upstream 0.9 default.
  opts.floating_window_scaling_factor = 0.92

  yazi.setup(opts)
end

return M
