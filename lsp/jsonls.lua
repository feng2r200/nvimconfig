return {
  before_init = function(_, new_config)
    local ok, schemastore = pcall(require, "schemastore")
    if ok then
      new_config.settings = new_config.settings or {}
      new_config.settings.json = new_config.settings.json or {}
      new_config.settings.json.schemas = new_config.settings.json.schemas or {}
      vim.list_extend(new_config.settings.json.schemas, schemastore.json.schemas())
    end
  end,
  settings = {
    json = {
      format = {
        enable = true,
      },
      validate = {
        enable = true,
      },
    },
  },
}
