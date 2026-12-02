local textobjects = require("nvim-treesitter-textobjects")
local select = require("nvim-treesitter-textobjects.select")
local move = require("nvim-treesitter-textobjects.move")
local swap = require("nvim-treesitter-textobjects.swap")

textobjects.setup({
  select = {
    lookahead = true,
  },
  move = {
    set_jumps = true,
  },
})

local function set_textobject_selection_keymap(key, query, description)
  vim.keymap.set({ "x", "o" }, key, function()
    select.select_textobject(query, "textobjects")
  end, {
    desc = description,
  })
end

local function set_textobject_move_keymap(key, movement, query, description)
  vim.keymap.set({ "n", "x", "o" }, key, function()
    movement(query, "textobjects")
  end, {
    desc = description,
  })
end

set_textobject_selection_keymap("aa", "@parameter.outer", "Select outer parameter")
set_textobject_selection_keymap("ia", "@parameter.inner", "Select inner parameter")
set_textobject_selection_keymap("af", "@function.outer", "Select outer function")
set_textobject_selection_keymap("if", "@function.inner", "Select inner function")
set_textobject_selection_keymap("ac", "@class.outer", "Select outer class")
set_textobject_selection_keymap("ic", "@class.inner", "Select inner class")

set_textobject_move_keymap(
  "]m",
  move.goto_next_start,
  "@function.outer",
  "Go to next function start"
)
set_textobject_move_keymap(
  "]]",
  move.goto_next_start,
  "@class.outer",
  "Go to next class start"
)
set_textobject_move_keymap(
  "]M",
  move.goto_next_end,
  "@function.outer",
  "Go to next function end"
)
set_textobject_move_keymap(
  "][",
  move.goto_next_end,
  "@class.outer",
  "Go to next class end"
)
set_textobject_move_keymap(
  "[m",
  move.goto_previous_start,
  "@function.outer",
  "Go to previous function start"
)
set_textobject_move_keymap(
  "[[",
  move.goto_previous_start,
  "@class.outer",
  "Go to previous class start"
)
set_textobject_move_keymap(
  "[M",
  move.goto_previous_end,
  "@function.outer",
  "Go to previous function end"
)
set_textobject_move_keymap(
  "[]",
  move.goto_previous_end,
  "@class.outer",
  "Go to previous class end"
)

vim.keymap.set("n", "<leader>a", function()
  swap.swap_next("@parameter.inner")
end, {
  desc = "Swap with next parameter",
})

vim.keymap.set("n", "<leader>A", function()
  swap.swap_previous("@parameter.inner")
end, {
  desc = "Swap with previous parameter",
})
