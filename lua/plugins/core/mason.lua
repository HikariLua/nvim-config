return {
  "mason-org/mason-lspconfig.nvim",
  dependencies = {
    { "mason-org/mason.nvim", opts = {} },
    "neovim/nvim-lspconfig",
  },
  opts = {
    ensure_installed = {
      "bashls",
      "clangd",
      "csharp_ls",
      "cssls",
      "cssmodules_ls",
      "gopls",
      "html",
      "jsonls",
      "lua_ls",
      "pyright",
      "rust_analyzer",
      "sqlls",
      "svelte",
    },
    -- Language servers are enabled explicitly in settings/lsp/servers/.
    automatic_enable = false,
  },
}
