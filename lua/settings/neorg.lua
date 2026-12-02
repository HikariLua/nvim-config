local luarocks_directory = vim.fn.stdpath("data") .. "/lazy-rocks"

-- Neorg's parsers are LuaRocks modules. Add their parser directories before
-- loading Neorg so its norg and norg_meta parsers are discoverable.
vim.opt.rtp:prepend(luarocks_directory .. "/tree-sitter-norg/lib/lua/5.1")
vim.opt.rtp:prepend(luarocks_directory .. "/tree-sitter-norg-meta/lib/lua/5.1")

require("neorg").setup({
  load = {
    ["core.defaults"] = {},
    ["core.concealer"] = {
      config = {
        icons = {
          heading = {
            icons = { "🌺", "🌸", "🌹", "💞", "🌼", "💓", "💘", "🌒" },
          },
          list = {
            icons = { "♥️" },
          },
        },
      },
    },
    ["core.keybinds"] = {
      config = {
        hook = function(keybinds)
          keybinds.remap("norg", "n", "<Leader>a", "za")
        end,
      },
    },
    ["core.dirman"] = {
      config = {
        workspaces = {
          notes = "~/hikari.d/notes/hikari-norg",
        },
        default_workspace = "notes",
      },
    },
  },
})

vim.wo.foldlevel = 0
vim.wo.conceallevel = 2
