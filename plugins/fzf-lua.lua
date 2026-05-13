local M = {}

function M.setup()
  local ok, fzf = pcall(require, "fzf-lua")
  if not ok then
    vim.notify("fzf-lua not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- fzf-lua configuration
  --
  -- Upstream docs:
  -- - https://github.com/ibhagwan/fzf-lua
  -- - `:help fzf-lua`
  -- - `:FzfLua` (master command: lists every available picker)
  -- - `:checkhealth fzf-lua`
  --
  -- fzf-lua is a fzf-binary-backed picker for files, grep, buffers, LSP, git
  -- and many other sources. It ships with multiple profiles ("default",
  -- "fzf-native", "telescope", "ivy", "max-perf") — applied via the first
  -- argument to `setup()`. We use the default profile and override individual
  -- options below.
  --
  -- System requirement: a working `fzf` binary on PATH (`pacman -S fzf`).
  -- Recommended: `rg` (ripgrep) for live_grep, `bat` for previews,
  -- `fd` (fd-find) for files, `delta` for git diffs.

  local opts = {
    -- **winopts** (default: { height=0.85, width=0.80, row=0.35, col=0.55,
    -- border="rounded", backdrop=60, fullscreen=false }):
    -- Floating-window geometry for the picker. Adjust to taste.
    winopts = {
      height = 0.85,
      width = 0.80,
      row = 0.35,
      col = 0.55,
      border = "rounded",
      backdrop = 60, -- backdrop opacity (0..100); 60 = subtle dim of background
      fullscreen = false,
      -- **preview** sub-table: how the preview window is laid out.
      preview = {
        -- **default** (default: "builtin"): "builtin" (lua) | "bat" | "cat" | "head"
        default = "builtin",
        -- **border** (default: "rounded"): preview border style.
        border = "rounded",
        -- **wrap** (default: false): soft-wrap preview lines.
        wrap = false,
        -- **hidden** (default: false): start with preview hidden.
        hidden = false,
        -- **vertical** (default: "down:45%"): vertical split layout & ratio.
        vertical = "down:45%",
        -- **horizontal** (default: "right:60%"): horizontal split layout & ratio.
        horizontal = "right:60%",
        -- **layout** (default: "flex"): "flex" | "horizontal" | "vertical".
        -- "flex" picks horizontal/vertical based on terminal aspect ratio.
        layout = "flex",
        -- **flip_columns** (default: 100): swap to vertical below this width.
        flip_columns = 100,
        -- **scrollbar** (default: "border"): "float" | "border" | false.
        scrollbar = "float",
        -- **delay** (default: 100): ms before preview is rendered.
        delay = 100,
      },
    },

    -- **keymap** (default: see upstream): keys active inside the fzf prompt.
    keymap = {
      -- **builtin** (default: { ... }): keys handled by the builtin previewer
      -- (Lua-side, e.g. preview scrolling).
      builtin = {
        ["<F1>"] = "toggle-help",
        ["<F2>"] = "toggle-fullscreen",
        ["<F3>"] = "toggle-preview-wrap",
        ["<F4>"] = "toggle-preview",
        ["<F5>"] = "toggle-preview-ccw",
        ["<F6>"] = "toggle-preview-cw",
        ["<S-down>"] = "preview-page-down",
        ["<S-up>"] = "preview-page-up",
        ["<S-left>"] = "preview-page-reset",
      },
      -- **fzf** (default: see upstream): keys handled by fzf itself.
      fzf = {
        ["ctrl-z"] = "abort",
        ["ctrl-u"] = "unix-line-discard",
        ["ctrl-f"] = "half-page-down",
        ["ctrl-b"] = "half-page-up",
        ["ctrl-a"] = "beginning-of-line",
        ["ctrl-e"] = "end-of-line",
        ["alt-a"] = "toggle-all",
        ["f3"] = "toggle-preview-wrap",
        ["f4"] = "toggle-preview",
        ["shift-down"] = "preview-page-down",
        ["shift-up"] = "preview-page-up",
      },
    },

    -- **fzf_opts** (default: { ["--ansi"]=true, ["--info"]="inline-right",
    -- ["--height"]="100%", ["--layout"]="reverse", ["--border"]="none" }):
    -- Raw fzf command-line flags. Use `false` to disable a flag.
    fzf_opts = {
      ["--ansi"] = true,
      ["--info"] = "inline-right",
      ["--height"] = "100%",
      ["--layout"] = "reverse",
      ["--border"] = "none",
    },

    -- **previewers** (default: see upstream): named previewer configs.
    -- Override e.g. `previewers.builtin.syntax_limit_b` to change the byte
    -- threshold above which syntax highlighting is disabled for performance.
    previewers = {
      builtin = {
        syntax = true, -- treesitter/regex highlighting in preview
        syntax_limit_b = 1024 * 100, -- 100 KB cap for syntax highlighting
        treesitter = { enabled = true, disabled = {} },
      },
    },

    -- **files** (default: see upstream): files picker config.
    files = {
      -- **previewer** (default: builtin): override per picker.
      previewer = "builtin",
      -- **prompt** (default: "Files❯ "): prompt label.
      prompt = "Files❯ ",
      -- **multiprocess** (default: true): use background worker for big trees.
      multiprocess = true,
      -- **git_icons** (default: true): show git-status icons next to files.
      git_icons = true,
      -- **file_icons** (default: true): show devicons next to files.
      file_icons = true,
      -- **color_icons** (default: true): color the icons by filetype.
      color_icons = true,
      -- **find_opts** (default: see upstream): args passed to `find` fallback.
      find_opts = [[-type f \! -path '*/\.git/*']],
      -- **rg_opts** (default: see upstream): args passed to `rg --files`.
      rg_opts = "--color=never --files --hidden --follow -g '!.git'",
      -- **fd_opts** (default: see upstream): args passed to `fd`.
      fd_opts = "--color=never --type f --hidden --follow --exclude .git",
    },

    -- **grep** (default: see upstream): live_grep / grep_project config.
    grep = {
      -- **prompt** (default: "Rg❯ "): prompt label.
      prompt = "Rg❯ ",
      -- **input_prompt** (default: "Grep For❯ "): label for grep-with-prompt.
      input_prompt = "Grep For❯ ",
      -- **multiprocess** (default: true): use background worker.
      multiprocess = true,
      -- **git_icons** / **file_icons** (defaults: true).
      git_icons = true,
      file_icons = true,
      -- **rg_opts** (default: see upstream): ripgrep args. Set --max-columns
      -- to keep lines short enough for fzf to render fluidly.
      rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 -e",
      -- **grep_opts** (default: see upstream): plain grep fallback args.
      grep_opts = "--binary-files=without-match --line-number --recursive --color=auto --perl-regexp -e",
      -- **rg_glob** (default: false): allow inline `-- -g 'globs'` in the query.
      rg_glob = false,
      -- **glob_flag** (default: "--iglob"): flag inserted by rg_glob parser.
      glob_flag = "--iglob",
      -- **glob_separator** (default: "%s%-%-"): separator between query and globs.
      glob_separator = "%s%-%-",
    },

    -- **buffers** (default: see upstream): buffers picker config.
    buffers = {
      prompt = "Buffers❯ ",
      file_icons = true,
      color_icons = true,
      sort_lastused = true, -- most-recently-used first
      show_unloaded = true,
      ignore_current_buffer = false,
      no_action_set_cursor = true,
      current_tab_only = false,
      no_term_buffers = false,
      cwd_only = false,
    },

    -- **lsp** (default: see upstream): LSP pickers (references, definitions,
    -- document_symbols, workspace_symbols, code_actions, diagnostics).
    lsp = {
      prompt_postfix = "❯ ",
      -- **cwd_only** (default: false): restrict results to cwd.
      cwd_only = false,
      -- **async_or_timeout** (default: 5000): wait ms then fall back to async.
      async_or_timeout = 5000,
      -- **file_icons** / **git_icons** (defaults: true).
      file_icons = true,
      git_icons = false,
      -- **symbols** sub-table: document_symbols / workspace_symbols.
      symbols = {
        async_or_timeout = true,
        symbol_style = 1, -- 1 = icon+name, 2 = only icon, 3 = only name
        symbol_hl = function(s)
          return "TroubleSymbol" .. s
        end,
        symbol_fmt = function(s, _)
          return "[" .. s .. "]"
        end,
        child_prefix = true,
      },
      -- **code_actions** sub-table.
      code_actions = {
        prompt = "Code Actions❯ ",
        async_or_timeout = 5000,
      },
    },

    -- **git** (default: see upstream): per-sub-picker git options
    -- (files / status / commits / bcommits / branches / stash / blame).
    git = {
      files = {
        prompt = "GitFiles❯ ",
        cmd = "git ls-files --exclude-standard",
        multiprocess = true,
        git_icons = true,
        file_icons = true,
      },
      status = {
        prompt = "GitStatus❯ ",
        cmd = "git -c color.status=false --no-optional-locks status --porcelain=v1 -u",
        multiprocess = true,
        file_icons = true,
        git_icons = true,
        previewer = "git_diff",
      },
      commits = {
        prompt = "Commits❯ ",
        cmd = "git log --color --pretty=format:'%C(yellow)%h%Creset %Cgreen(%><(12)%cr%><|(12))%Creset %s %C(blue)<%an>%Creset'",
        preview = "git show --color {1}",
      },
      bcommits = {
        prompt = "BCommits❯ ",
        cmd = "git log --color --pretty=format:'%C(yellow)%h%Creset %Cgreen(%><(12)%cr%><|(12))%Creset %s %C(blue)<%an>%Creset' {file}",
        preview = "git show --color {1} -- {file}",
      },
      branches = {
        prompt = "Branches❯ ",
        cmd = "git branch --all --color",
        preview = "git log --graph --pretty=oneline --abbrev-commit --color {1}",
      },
    },
  }

  -- Local customization -------------------------------------------------------
  --
  -- DevOps tweaks: keep the picker compact on small terminals; raise the
  -- syntax-highlight byte cap so big Terraform plans / Helm manifests still
  -- get colorized in the preview.
  opts.winopts.height = 0.80
  opts.winopts.width = 0.85
  opts.previewers.builtin.syntax_limit_b = 1024 * 250 -- 250 KB
  opts.lsp.git_icons = true -- show git status alongside LSP refs

  -- Profile arg picks built-in keymap & UI defaults; we override after.
  fzf.setup({ "default", opts })
end

return M
