local treesitter = require("nvim-treesitter")

local parser_names = {
  "bash",
  "bibtex",
  "c",
  "cmake",
  "comment",
  "commonlisp",
  "cpp",
  "css",
  "c_sharp",
  "dart",
  "diff",
  "dockerfile",
  "dot",
  "elixir",
  "elm",
  "erlang",
  "fennel",
  "fish",
  "git_config",
  "git_rebase",
  "gitattributes",
  "gitcommit",
  "gitignore",
  "gdscript",
  "glsl",
  "go",
  "godot_resource",
  "gomod",
  "gowork",
  "graphql",
  "haskell",
  "html",
  "http",
  "java",
  "javascript",
  "jq",
  "jsdoc",
  "json",
  "json5",
  "julia",
  "kotlin",
  "llvm",
  "lua",
  "make",
  "markdown",
  "markdown_inline",
  "meson",
  "mermaid",
  "nix",
  "ninja",
  "objc",
  "ocaml",
  "ocaml_interface",
  "pascal",
  "passwd",
  "perl",
  "php",
  "pioasm",
  "prisma",
  "proto",
  "pug",
  "python",
  "ql",
  "query",
  "r",
  "regex",
  "rnoweb",
  "rst",
  "ruby",
  "rust",
  "scala",
  "scheme",
  "scss",
  "slint",
  "solidity",
  "sparql",
  "sql",
  "supercollider",
  "surface",
  "svelte",
  "terraform",
  "tlaplus",
  "todotxt",
  "toml",
  "tsx",
  "turtle",
  "twig",
  "typescript",
  "v",
  "vala",
  "systemverilog",
  "vhdl",
  "vim",
  "vue",
  "xml",
  "yaml",
  "yang",
  "yuck",
  "zig",
}

local indentation_disabled_filetypes = {
  gdscript = true,
  python = true,
}

treesitter.setup({
  install_dir = vim.fn.stdpath("data") .. "/site",
})

-- The new nvim-treesitter API installs an explicit parser list instead of
-- using the old ensure_installed / auto_install options.
treesitter.install(parser_names)

-- JSONC uses JSON5, which supports comments and trailing commas.
vim.treesitter.language.register("json5", { "jsonc" })
vim.treesitter.language.register("systemverilog", { "verilog" })

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("UserTreeSitter", { clear = true }),
  pattern = "*",
  callback = function(event)
    local parser_started = pcall(vim.treesitter.start, event.buf)

    if parser_started and not indentation_disabled_filetypes[vim.bo[event.buf].filetype] then
      vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

require("settings.treesitter.textobjects")
require("settings.treesitter.incremental_selection")
