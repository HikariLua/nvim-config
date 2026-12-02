return {
  require('plugins.core.lsp'),
  require('plugins.core.autocompletion'),
  require('plugins.core.telescope'),
  require('plugins.core.telescope-fzf-native'),
  require('plugins.core.treesitter'),
  require('plugins.core.autopairs'),
  require('plugins.core.comment'),
  require('plugins.core.oil'),
  require('plugins.core.autosave'),
  --require('plugins.core.rustaceanvim'),
  require('plugins.core.sleuth'),
  require('plugins.core.debug'),
  require('plugins.core.lua-snip'),
  require('plugins.core.vscode-snippets'),
  require('plugins.core.nio'),

  require('plugins.extra.fugitve'),
  require('plugins.extra.rhubarb'),
  require('plugins.extra.which-key'),
  require('plugins.extra.gitsigns'),
  require('plugins.extra.lualine'),
  require('plugins.extra.ident-blankline'),
  require('plugins.extra.comment'),
  require('plugins.extra.themes'),
  require('plugins.extra.luarocks'),
  require('plugins.extra.neorg'),
  require('plugins.extra.autoformat'),
  require('plugins.extra.vim-godot'),
  require('plugins.extra.surround'),
  require('plugins.extra.dap'),

  {
    'stevearc/conform.nvim',
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local conform = require("conform")
      conform.setup({
        formatters_by_ft = {
          lua = { "stylua" },
          kotlin = { "ktint" },
        },
      })

      vim.keymap.set({ "n", "v" }, "<leader>l", function()
        conform.format({
          lsp_fallback = true,
          async = false,
          timeout_ms = 1000,
        })
      end, { desc = "Format file or range (in visual mode)" })
    end,
  },
}
