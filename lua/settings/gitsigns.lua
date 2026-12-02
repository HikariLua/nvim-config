require("gitsigns").setup({
  signs = {
    add = { text = "+" },
    change = { text = "~" },
    delete = { text = "_" },
    topdelete = { text = "‾" },
    changedelete = { text = "~" },
  },
  on_attach = function(buffer_number)
    local gitsigns = require("gitsigns")

    vim.keymap.set("n", "[c", gitsigns.prev_hunk, {
      buffer = buffer_number,
      desc = "Go to previous Git hunk",
    })
    vim.keymap.set("n", "]c", gitsigns.next_hunk, {
      buffer = buffer_number,
      desc = "Go to next Git hunk",
    })
    vim.keymap.set("n", "<leader>ph", gitsigns.preview_hunk, {
      buffer = buffer_number,
      desc = "Preview Git hunk",
    })
  end,
})
