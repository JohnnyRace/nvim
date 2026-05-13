local M = {}

-- Filetype detection overrides.
--
-- Several LSPs in this config advertise filetypes that Neovim's default
-- detection doesn't produce:
--   - helm_ls           : `helm`, `yaml.helm-values`
--   - yamlls            : `yaml.docker-compose`, `yaml.gitlab`, `yaml.helm-values`
--   - gopls             : `gotmpl`
--
-- Without these mappings, `:checkhealth vim.lsp` complains
-- "Unknown filetype '<name>'" and the LSP never attaches to the file
-- (because the buffer filetype stays as plain `yaml` / nothing).
--
-- We use `vim.filetype.add` (Neovim 0.7+) — pattern matches use Lua patterns,
-- NOT shell globs. `.` matches any char so escape literal dots as `%.`.

function M.setup()
  vim.filetype.add({
    extension = {
      -- Go templates (consumed by gopls for `text/template` syntax).
      gotmpl = "gotmpl",
      gotpl = "gotmpl",
      -- Helm helper templates (e.g. `_helpers.tpl`).
      tpl = "helm",
    },

    filename = {
      -- Docker Compose at the project root.
      ["docker-compose.yml"] = "yaml.docker-compose",
      ["docker-compose.yaml"] = "yaml.docker-compose",
      ["compose.yml"] = "yaml.docker-compose",
      ["compose.yaml"] = "yaml.docker-compose",

      -- GitLab CI at the project root.
      [".gitlab-ci.yml"] = "yaml.gitlab",
      [".gitlab-ci.yaml"] = "yaml.gitlab",
    },

    pattern = {
      -- Helm chart templates: any *.yaml / *.yml under a `templates/` dir
      -- inside a Helm chart. We don't require the Chart.yaml sibling at
      -- detection time — yamlls/helm_ls handles the actual chart-vs-not
      -- distinction once attached.
      [".*/templates/.*%.tpl"] = "helm",
      [".*/templates/.*%.ya?ml"] = "helm",
      [".*/templates/.*/.*%.ya?ml"] = "helm",

      -- Helm chart values files. Matches `values.yaml`, `values-prod.yaml`,
      -- `values.prod.yaml`, etc.
      [".*/values%.ya?ml"] = "yaml.helm-values",
      [".*/values%-.*%.ya?ml"] = "yaml.helm-values",
      [".*/values%..*%.ya?ml"] = "yaml.helm-values",

      -- Docker Compose anywhere (override of stock detection).
      ["docker%-compose.*%.ya?ml"] = "yaml.docker-compose",
      ["compose%..*%.ya?ml"] = "yaml.docker-compose",

      -- GitLab CI sub-files (e.g. `.gitlab/templates/foo.gitlab-ci.yml`).
      [".*%.gitlab%-ci%.ya?ml"] = "yaml.gitlab",
    },
  })
end

return M
