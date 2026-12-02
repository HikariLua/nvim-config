local on_attach = function(client, bufnr)
  -- Your existing on_attach function remains the same
  local nmap = function(keys, func, desc)
    if desc then
      desc = 'LSP: ' .. desc
    end
    vim.keymap.set('n', keys, func, { buffer = bufnr, desc = desc })
  end

  nmap('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
  nmap('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction')
  nmap('gd', vim.lsp.buf.definition, '[G]oto [D]efinition')
  nmap('gr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')
  nmap('gI', vim.lsp.buf.implementation, '[G]oto [I]mplementation')
  nmap('<leader>D', vim.lsp.buf.type_definition, 'Type [D]efinition')
  nmap('<leader>ds', require('telescope.builtin').lsp_document_symbols, '[D]ocument [S]ymbols')
  nmap('<leader>ws', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')
  nmap('K', vim.lsp.buf.hover, 'Hover Documentation')
  nmap('<C-k>', vim.lsp.buf.signature_help, 'Signature Documentation')
  nmap('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
  nmap('<leader>wa', vim.lsp.buf.add_workspace_folder, '[W]orkspace [A]dd Folder')
  nmap('<leader>wr', vim.lsp.buf.remove_workspace_folder, '[W]orkspace [R]emove Folder')
  nmap('<leader>wl', function()
    print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
  end, '[W]orkspace [L]ist Folders')

  vim.api.nvim_buf_create_user_command(bufnr, 'Format', function(_)
    vim.lsp.buf.format()
  end, { desc = 'Format current buffer with LSP' })

  if client.server_capabilities.documentFormattingProvider then
    vim.api.nvim_create_autocmd("BufWritePre", {
      buffer = bufnr,
      callback = function() vim.lsp.buf.format({ bufnr = bufnr }) end,
    })
  end
end

-- Attach keymaps and commands using LspAttach autocommand
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local bufnr = args.buf
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    on_attach(client, bufnr)
  end,
})

local servers = {
  bashls = {},
  clangd = {},
  csharp_ls = {},
  cssls = {},
  cssmodules_ls = {},
  efm = {},
  gopls = {},
  html = {},
  jsonls = {},
  rust_analyzer = {},
  sqlls = {},
  svelte = {},
  pyright = {},

  lua_ls = {
    Lua = {
      workspace = { checkThirdParty = false },
      telemetry = { enable = false },
    },
  },
}

-- Setup neovim lua configuration
require('neodev').setup()

-- nvim-cmp supports additional completion capabilities
local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities = require('cmp_nvim_lsp').default_capabilities(capabilities)

-- Ensure the servers above are installed
local mason_lspconfig = require 'mason-lspconfig'

mason_lspconfig.setup {
  ensure_installed = vim.tbl_keys(servers),
}

-- TEMPORARY FIX: Use the old API until the new API is stable
local lspconfig = require('lspconfig')
local util = require('lspconfig/util')

-- Setup servers using the old API (which still works)
for server_name, server_config in pairs(servers) do
  local config = {
    capabilities = capabilities,
    on_attach = on_attach,
    settings = server_config,
  }

  -- Add gopls specific configuration
  if server_name == 'gopls' then
    config = vim.tbl_deep_extend('force', config, {
      cmd = { "gopls", "serve" },
      filetypes = { "go", "gomod" },
      root_dir = util.root_pattern("go.work", "go.mod", ".git"),
      settings = {
        gopls = {
          analyses = {
            unusedparams = true,
          },
          staticcheck = true,
        },
      },
    })
  end

  lspconfig[server_name].setup(config)
end

-- Configure individual servers using the old API
lspconfig.gdscript.setup({
  capabilities = capabilities,
  on_attach = on_attach,
  flags = {
    debounce_text_changes = 150,
  }
})

lspconfig.efm.setup({
  on_attach = on_attach,
  flags = {
    debounce_text_changes = 150,
  },
  init_options = { documentFormatting = true },
  settings = {
    rootMarkers = { ".git/" },
    languages = {
      gdscript = {
        { formatCommand = "gdformat -l 80 -", formatStdin = true }
      },
    },
  }
})

-- For lombok on java
local mason_share = vim.fn.stdpath('data') .. '/mason/share'

lspconfig.jdtls.setup({
  cmd = {
    "jdtls",
    "--jvm-arg=" .. string.format("-javaagent:%s", mason_share .. "/jdtls/lombok.jar"),
  },
  capabilities = capabilities,
  on_attach = on_attach,
})

lspconfig.kotlin_language_server.setup({
  capabilities = capabilities,
  on_attach = on_attach,
  settings = {
    kotlin = {
      compiler = {
        jvm = {
          target = "21"
        },
        formatter = {
          settings = {
            style = {
              insertSpaces = true,
              tabSize = 4,
              continuationIndentSize = 4
            },
            text = {
              maxLineLength = 80
            },
            wrapping = {
              methodAnnotationParameters = "chop_down",
              methodParameters = "chop_down",
              methodCallArguments = "chop_down"
            }
          }
        }
      }
    }
  }
})

-- Define a function to run eslint --fix on save
local function eslint_fix()
  vim.cmd([[
    augroup EslintFix
      autocmd!
      autocmd BufWritePre *.js,*.jsx,*.ts,*.tsx,*.vue silent! :EslintFixAll
    augroup END
  ]])
end

local function run_csharpier()
  local bufnr = vim.api.nvim_get_current_buf()
  local filepath = vim.api.nvim_buf_get_name(bufnr)

  vim.loop.spawn("dotnet", {
    args = { "csharpier", filepath },
  }, function(code, signal)
    if code == 0 then
      vim.schedule(function()
        vim.api.nvim_command("checktime")
      end)
    end
  end)
end

-- Create an autocmd to run CSharpier asynchronously on save
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*.cs",
  callback = run_csharpier,
})

eslint_fix()
