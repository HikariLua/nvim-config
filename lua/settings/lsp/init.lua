local language_server_capabilities = require("cmp_nvim_lsp").default_capabilities(
  vim.lsp.protocol.make_client_capabilities()
)

local language_configuration_modules = {
  "bash",
  "c",
  "csharp",
  "css",
  "gdscript",
  "go",
  "html",
  "java",
  "json",
  "kotlin",
  "lua",
  "python",
  "rust",
  "sql",
  "svelte",
}

local configured_language_servers = {}

for _, language_configuration_name in ipairs(language_configuration_modules) do
  local language_server_configurations = require(
    "settings.lsp.servers." .. language_configuration_name
  )

  for language_server_name, language_server_configuration in pairs(language_server_configurations) do
    if configured_language_servers[language_server_name] then
      error("Language server configured more than once: " .. language_server_name)
    end

    configured_language_servers[language_server_name] = true
    language_server_configuration.capabilities = language_server_capabilities
    vim.lsp.config(language_server_name, language_server_configuration)
    vim.lsp.enable(language_server_name)
  end
end

require("settings.lsp.handlers")
