return {
  capabilities = {
    textDocument = {
      foldingRange = {
        dynamicRegistration = false,
        lineFoldingOnly = true,
      },
    },
  },
  before_init = function(_, new_config)
    local ok, schemastore = pcall(require, "schemastore")
    if ok then
      new_config.settings = new_config.settings or {}
      new_config.settings.yaml = new_config.settings.yaml or {}
      new_config.settings.yaml.schemas =
        vim.tbl_deep_extend("force", new_config.settings.yaml.schemas or {}, schemastore.yaml.schemas())
    end
  end,
  settings = {
    redhat = {
      telemetry = {
        enabled = false,
      },
    },
    yaml = {
      completion = true,
      hover = true,
      keyOrdering = false,
      validate = true,
      format = {
        enable = true,
      },
      schemaStore = {
        enable = false,
        url = "",
      },
      schemas = {
        kubernetes = { "k8s**.yaml", "kube*/*.yaml", "manifests/*.yaml", "deploy*.yaml" },
      },
    },
  },
}
