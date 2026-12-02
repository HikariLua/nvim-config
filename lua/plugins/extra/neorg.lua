return {
  "nvim-neorg/neorg",
  version = "*",
  lazy = false,
  dependencies = {
    "nvim-neorg/tree-sitter-norg",
    "nvim-neorg/tree-sitter-norg-meta",
  },
  config = function()
    require("settings.neorg")
  end,
}
