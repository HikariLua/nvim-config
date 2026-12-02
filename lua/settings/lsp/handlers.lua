local telescope_builtin = require("telescope.builtin")

local language_server_keymap_group = vim.api.nvim_create_augroup("UserLspKeymaps", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
  group = language_server_keymap_group,
  callback = function(event)
    local buffer_number = event.buf

    local function set_buffer_keymap(key, callback, description)
      vim.keymap.set("n", key, callback, {
        buffer = buffer_number,
        desc = "LSP: " .. description,
      })
    end

    set_buffer_keymap("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    set_buffer_keymap("<leader>ca", vim.lsp.buf.code_action, "Code action")
    set_buffer_keymap("gd", vim.lsp.buf.definition, "Go to definition")
    set_buffer_keymap("gr", telescope_builtin.lsp_references, "Go to references")
    set_buffer_keymap("gI", vim.lsp.buf.implementation, "Go to implementation")
    set_buffer_keymap("<leader>D", vim.lsp.buf.type_definition, "Go to type definition")
    set_buffer_keymap("<leader>ds", telescope_builtin.lsp_document_symbols, "Document symbols")
    set_buffer_keymap("<leader>ws", telescope_builtin.lsp_dynamic_workspace_symbols, "Workspace symbols")
    set_buffer_keymap("K", vim.lsp.buf.hover, "Hover documentation")
    set_buffer_keymap("<C-k>", vim.lsp.buf.signature_help, "Signature documentation")
    set_buffer_keymap("gD", vim.lsp.buf.declaration, "Go to declaration")
    set_buffer_keymap("<leader>wa", vim.lsp.buf.add_workspace_folder, "Add workspace folder")
    set_buffer_keymap("<leader>wr", vim.lsp.buf.remove_workspace_folder, "Remove workspace folder")
    set_buffer_keymap("<leader>wl", function()
      print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, "List workspace folders")
  end,
})
