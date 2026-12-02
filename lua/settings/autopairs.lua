require("nvim-autopairs").setup({})

local autopairs_completion = require("nvim-autopairs.completion.cmp")
local completion = require("cmp")

completion.event:on("confirm_done", autopairs_completion.on_confirm_done())
