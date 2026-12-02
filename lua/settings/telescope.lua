local telescope = require("telescope")
local telescope_actions = require("telescope.actions")


telescope.setup({
  defaults = {
    mappings = {
      i = {
        ["<C-u>"] = false,
        ["<C-d>"] = false,
        ["<C-j>"] = telescope_actions.move_selection_next,
        ["<C-k>"] = telescope_actions.move_selection_previous,
        ["<C-l>"] = telescope_actions.file_edit,
      },
      n = {
        ["<C-j>"] = telescope_actions.move_selection_next,
        ["<C-k>"] = telescope_actions.move_selection_previous,
      },
    },
  },
})

-- Enable the native FZF extension when its compiled module is available.
pcall(telescope.load_extension, "fzf")

local telescope_builtin = require("telescope.builtin")

vim.keymap.set("n", "<leader>?", telescope_builtin.oldfiles, {
  desc = "[?] Find recently opened files",
})

vim.keymap.set("n", "<leader><space>", telescope_builtin.buffers, {
  desc = "[ ] Find existing buffers",
})

vim.keymap.set("n", "<leader>/", function()
  telescope_builtin.current_buffer_fuzzy_find(require("telescope.themes").get_dropdown({
    winblend = 10,
    previewer = false,
  }))
end, {
  desc = "[/] Fuzzily search in current buffer",
})

vim.keymap.set("n", "<leader>gf", telescope_builtin.git_files, {
  desc = "Search [G]it [F]iles",
})

vim.keymap.set("n", "<leader>sf", telescope_builtin.find_files, {
  desc = "[S]earch [F]iles",
})

vim.keymap.set("n", "<leader>sh", telescope_builtin.help_tags, {
  desc = "[S]earch [H]elp",
})

vim.keymap.set("n", "<leader>sw", telescope_builtin.grep_string, {
  desc = "[S]earch current [W]ord",
})

vim.keymap.set("n", "<leader>sg", telescope_builtin.live_grep, {
  desc = "[S]earch by [G]rep",
})

vim.keymap.set("n", "<leader>sd", telescope_builtin.diagnostics, {
  desc = "[S]earch [D]iagnostics",
})
