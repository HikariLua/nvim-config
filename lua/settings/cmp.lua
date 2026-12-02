local completion = require("cmp")
local luasnip = require("luasnip")

require("luasnip.loaders.from_vscode").lazy_load()
require("luasnip.loaders.from_vscode").lazy_load({
  paths = { vim.fn.stdpath("config") .. "/lua/settings/snippets" },
})

luasnip.config.setup({})

completion.setup({
  mapping = completion.mapping.preset.insert({
    ["<C-j>"] = completion.mapping.select_next_item(),
    ["<C-k>"] = completion.mapping.select_prev_item(),
    ["<C-d>"] = completion.mapping.scroll_docs(-4),
    ["<C-f>"] = completion.mapping.scroll_docs(4),
    ["<C-Space>"] = completion.mapping.complete({}),
    ["<Tab>"] = completion.mapping.confirm({
      behavior = completion.ConfirmBehavior.Replace,
      select = true,
    }),
    ["<C-l>"] = completion.mapping(function(fallback)
      if completion.visible() then
        completion.select_next_item()
      elseif luasnip.expand_or_locally_jumpable() then
        luasnip.expand_or_jump()
      else
        fallback()
      end
    end, { "i", "s" }),
    ["<C-L>"] = completion.mapping(function(fallback)
      if completion.visible() then
        completion.select_prev_item()
      elseif luasnip.locally_jumpable(-1) then
        luasnip.jump(-1)
      else
        fallback()
      end
    end, { "i", "s" }),
  }),
  snippet = {
    expand = function(arguments)
      luasnip.lsp_expand(arguments.body)
    end,
  },
  sources = completion.config.sources({
    { name = "nvim_lsp" },
    { name = "luasnip" },
  }, {
    { name = "buffer" },
  }),
})
