return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  init = function()
    -- Avoid conflicts with mappings provided by Neovim's filetype plugins.
    vim.g.no_plugin_maps = true
  end,
  dependencies = {
    {
      "nvim-treesitter/nvim-treesitter-textobjects",
      branch = "main",
    },
  },
}
