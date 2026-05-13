local M = {}

function M.setup()
  local ok, markdown_preview = pcall(require, "markdown_preview")
  if not ok then
    vim.notify("markdown-preview.nvim not available (run :PlugInstall)", vim.log.levels.WARN)
    return
  end

  -- markdown-preview.nvim configuration
  --
  -- Upstream docs:
  -- - https://github.com/selimacerbas/markdown-preview.nvim
  -- - Tag: v1.7.0
  -- - Defaults source: lua/markdown_preview/init.lua (M.config)
  -- - `:checkhealth markdown-preview` (if exposed by upstream)
  --
  -- NOT A FORK TRAP: `selimacerbas/markdown-preview.nvim` is NOT a fork of
  -- `iamcco/markdown-preview.nvim`. It is a completely independent pure-Lua
  -- rewrite (originally named `mermaid-playground.nvim`) that happens to
  -- reuse the plugin name and most Ex-command names. It shares NO git
  -- ancestry, NO `vim.g.mkdp_*` globals, and NO Node.js `app/` directory.
  -- Config surface is `require("markdown_preview").setup({...})` -- note
  -- the module name uses an UNDERSCORE (`markdown_preview`), not a hyphen.
  --
  -- Required runtime dependency:
  -- - `selimacerbas/live-server.nvim` (pure-Lua HTTP server). Must be
  --   `Plug()`-loaded BEFORE this plugin in `init.lua`. No setup() call
  --   needed for it -- markdown-preview consumes it as a library.
  --
  -- Commands exposed by this plugin (verified from plugin/markdown-preview.lua):
  -- - `:MarkdownPreview`        -- start server + open browser tab
  -- - `:MarkdownPreviewRefresh` -- force-push current buffer to browser
  -- - `:MarkdownPreviewStop`    -- stop server, free port
  --
  -- Notable absence: there is NO `:MarkdownPreviewToggle` (unlike iamcco).
  --
  -- Mermaid renderer: default is `"js"` (mermaid.js loaded from CDN in the
  -- browser). No system mermaid CLI required. The optional `"rust"` mode
  -- needs `cargo install mermaid-rs-renderer` and is NOT used here.

  local opts = {
    -- Server / networking ---------------------------------------------------

    -- **port** (default: 0): TCP port for the local preview server.
    -- 0 = auto-assign. Under `instance_mode = "takeover"` the effective
    -- port is 8421 (single shared instance); under `"multi"` the OS
    -- assigns a free port per nvim instance.
    port = 0,

    -- **open_browser** (default: true): auto-open a browser tab on
    -- `:MarkdownPreview`. Set false to copy the URL manually.
    open_browser = true,

    -- **browser** (default: nil): override the system default browser.
    -- - nil          -> use OS default (honors $BROWSER on Linux)
    -- - string       -> browser binary/name, e.g. "firefox"
    -- - string[]     -> full argv, e.g. { "firefox", "--new-window" }
    browser = nil,

    -- Instance / workspace --------------------------------------------------

    -- **instance_mode** (default: "takeover"): how multiple nvim instances
    -- share the browser tab.
    -- - "takeover" : a single browser tab is shared across ALL open
    --                Neovim instances; the most recent `:MarkdownPreview`
    --                takes ownership of that tab.
    -- - "multi"    : every nvim instance gets its own port + browser tab.
    instance_mode = "takeover",

    -- **content_name** (default: "content.md"): name of the markdown
    -- file written into the workspace dir on each refresh.
    content_name = "content.md",

    -- **index_name** (default: "index.html"): name of the HTML host file
    -- served to the browser.
    index_name = "index.html",

    -- **workspace_dir** (default: nil): directory where `content.md` and
    -- `index.html` live. nil = auto-create under `vim.fn.stdpath("data")`.
    workspace_dir = nil,

    -- **overwrite_index_on_start** (default: true): on `:MarkdownPreview`,
    -- overwrite the workspace's `index.html` with the plugin's bundled
    -- copy. Set false if you've customized the HTML and want it preserved.
    overwrite_index_on_start = true,

    -- Refresh / live reload -------------------------------------------------

    -- **auto_refresh** (default: true): auto-push updates to the browser
    -- when the markdown buffer changes.
    auto_refresh = true,

    -- **auto_refresh_events** (default: { "InsertLeave", "TextChanged",
    -- "TextChangedI", "BufWritePost" }): buffer-local autocmd events
    -- that trigger a debounced refresh.
    auto_refresh_events = { "InsertLeave", "TextChanged", "TextChangedI", "BufWritePost" },

    -- **debounce_ms** (default: 300): debounce window (ms) between
    -- refresh triggers and the actual SSE push. Increase if typing
    -- feels laggy on huge files.
    debounce_ms = 300,

    -- **notify_on_refresh** (default: false): emit a `vim.notify` on
    -- each refresh push. Useful for debugging the auto-refresh chain.
    notify_on_refresh = false,

    -- Rendering -------------------------------------------------------------

    -- **mermaid_renderer** (default: "js"): how mermaid fenced code
    -- blocks are rendered.
    -- - "js"   : pre-served as-is and rendered in-browser by mermaid.js
    --            loaded from CDN. No extra system dependency.
    -- - "rust" : pre-rendered to SVG before write via mermaid-rs-renderer
    --            CLI (~400x faster, with auto-fallback to JS on errors).
    --            Requires `cargo install mermaid-rs-renderer`.
    mermaid_renderer = "js",

    -- **scroll_sync** (default: true): browser viewport follows cursor
    -- position in Neovim (heading + line-based).
    scroll_sync = true,

    -- **bottom_padding** (default: 0.5): fraction of viewport reserved
    -- as padding when scrolling near end-of-document. Clamped to [0, 1].
    bottom_padding = 0.5,
  }

  -- Local customization -------------------------------------------------------
  --
  -- All upstream defaults satisfy the user's stated need (browser-based
  -- mermaid preview with live reload). No overrides applied:
  -- - `mermaid_renderer` left at "js" -- no system mermaid CLI required;
  --   first preview will fetch mermaid.js from CDN (needs internet).
  -- - `browser` left at nil -- uses the OS default ($BROWSER on Linux).
  -- - `instance_mode` left at "takeover" -- single shared browser tab
  --   across nvim instances is the recommended UX.
  --
  -- Browser-side libraries (markdown-it, KaTeX, Mermaid, highlight.js,
  -- morphdom) are loaded from CDNs on first preview. Offline use would
  -- require vendoring them into the workspace `index.html`.

  markdown_preview.setup(opts)
end

return M
