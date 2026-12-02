return {
  "stevearc/oil.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },

  -- Oil must be available during startup to replace netrw when Neovim opens
  -- a directory argument (for example, `nvim .`).
  lazy = false,

  config = function()
    require("settings.oil")
  end,
}
