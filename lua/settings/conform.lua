local conform = require("conform")

vim.g.autoformat_enabled = true

conform.setup({
  formatters_by_ft = {
    lua = { "stylua" },
    rust = { "rustfmt" },
    kotlin = { "ktlint" },
    gdscript = { "gdformat" },
    cs = { "csharpier" },
    javascript = { "eslint_d" },
    javascriptreact = { "eslint_d" },
    typescript = { "eslint_d" },
    typescriptreact = { "eslint_d" },
    vue = { "eslint_d" },
  },
  formatters = {
    gdformat = {
      prepend_args = { "-l", "80" },
    },
  },
  format_on_save = function()
    if not vim.g.autoformat_enabled then
      return
    end

    return {
      timeout_ms = 1000,
      lsp_format = "fallback",
    }
  end,
})

local function format_current_buffer()
  conform.format({
    async = false,
    timeout_ms = 1000,
    lsp_format = "fallback",
  })
end

vim.api.nvim_create_user_command("Format", format_current_buffer, {
  desc = "Format the current buffer or visual selection",
})

local function toggle_autoformat()
  vim.g.autoformat_enabled = not vim.g.autoformat_enabled
  local status_message = vim.g.autoformat_enabled and "enabled" or "disabled"
  vim.notify("Automatic formatting " .. status_message)
end

vim.api.nvim_create_user_command("FormatToggle", toggle_autoformat, {
  desc = "Toggle automatic formatting on save",
})

-- Keep the previous command name working for existing muscle memory.
vim.api.nvim_create_user_command("KickstartFormatToggle", toggle_autoformat, {
  desc = "Toggle automatic formatting on save",
})

vim.keymap.set({ "n", "v" }, "<leader>l", format_current_buffer, {
  desc = "Format buffer or selection",
})
