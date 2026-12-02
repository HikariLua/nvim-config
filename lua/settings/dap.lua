local debug_adapter = require("dap")
local dap_ui = require("dapui")

require("mason-nvim-dap").setup({
  ensure_installed = { "delve", "python" },
  handlers = {},
})

dap_ui.setup({
  icons = {
    expanded = "▾",
    collapsed = "▸",
    current_frame = "*",
  },
  controls = {
    icons = {
      pause = "⏸",
      play = "▶",
      step_into = "⏎",
      step_over = "⏭",
      step_out = "⏮",
      step_back = "b",
      run_last = "▶▶",
      terminate = "⏹",
      disconnect = "⏏",
    },
  },
})

require("dap-go").setup()

require("nvim-dap-virtual-text").setup({
  display_callback = function(variable)
    local variable_name = string.lower(variable.name)
    local variable_value = string.lower(variable.value)

    if variable_name:match("secret")
      or variable_name:match("api")
      or variable_value:match("secret")
      or variable_value:match("api")
    then
      return "*****"
    end

    if #variable.value > 15 then
      return " " .. string.sub(variable.value, 1, 15) .. "... "
    end

    return " " .. variable.value
  end,
})

-- C, C++ and Rust use CodeLLDB.
debug_adapter.adapters.codelldb = {
  type = "server",
  port = "${port}",
  executable = {
    command = "codelldb",
    args = { "--port", "${port}" },
  },
}

-- Python uses debugpy, installed through Mason.
debug_adapter.adapters.python = function(callback, configuration)
  if configuration.request == "attach" then
    local connection = configuration.connect or configuration

    callback({
      type = "server",
      host = connection.host or "localhost",
      port = assert(connection.port, "connect.port is required for Python attach configurations"),
      options = {
        source_filetype = "python",
      },
    })
    return
  end

  local mason_registry = require("mason-registry")
  local debugpy_package = mason_registry.get_package("debugpy")

  callback({
    type = "executable",
    command = debugpy_package:get_install_path() .. "/venv/bin/python3",
    args = { "-m", "debugpy.adapter" },
    options = {
      source_filetype = "python",
    },
  })
end

-- JavaScript and TypeScript use the externally installed js-debug-adapter.
debug_adapter.adapters["pwa-node"] = {
  type = "server",
  host = "localhost",
  port = "${port}",
  executable = {
    command = "js-debug-adapter",
    args = { "${port}" },
  },
}

local codelldb_launch_configuration = {
  name = "Launch file",
  type = "codelldb",
  request = "launch",
  program = function()
    return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
  end,
  cwd = "${workspaceFolder}",
  stopOnEntry = false,
}

debug_adapter.configurations.c = { codelldb_launch_configuration }
debug_adapter.configurations.cpp = { codelldb_launch_configuration }
debug_adapter.configurations.rust = { codelldb_launch_configuration }

local breakpoint_signs = {
  "DapBreakpoint",
  "DapBreakpointCondition",
  "DapBreakpointRejected",
  "DapLogPoint",
}

for _, sign_name in ipairs(breakpoint_signs) do
  vim.fn.sign_define(sign_name, {
    text = "🌺",
    texthl = sign_name,
    linehl = sign_name == "DapBreakpoint" and "DapBreakpoint" or nil,
    numhl = sign_name == "DapBreakpoint" and "DapBreakpoint" or nil,
  })
end

vim.keymap.set("n", "<F1>", debug_adapter.step_into, { desc = "Debug: Step into" })
vim.keymap.set("n", "<F2>", debug_adapter.step_over, { desc = "Debug: Step over" })
vim.keymap.set("n", "<F3>", debug_adapter.step_out, { desc = "Debug: Step out" })
vim.keymap.set("n", "<F5>", debug_adapter.continue, { desc = "Debug: Continue" })
vim.keymap.set("n", "<F7>", dap_ui.toggle, { desc = "Debug: Toggle UI" })
vim.keymap.set("n", "<F13>", debug_adapter.restart, { desc = "Debug: Restart" })
vim.keymap.set("n", "<F4>", debug_adapter.step_back, { desc = "Debug: Step back" })

vim.keymap.set("n", "<leader>b", debug_adapter.toggle_breakpoint, { desc = "Debug: Toggle breakpoint" })
vim.keymap.set("n", "<leader>B", function()
  debug_adapter.set_breakpoint(vim.fn.input("Breakpoint condition: "))
end, { desc = "Debug: Set conditional breakpoint" })
vim.keymap.set("n", "<leader>gb", debug_adapter.run_to_cursor, { desc = "Debug: Run to cursor" })
vim.keymap.set("n", "<leader>de", function()
  dap_ui.eval(nil, { enter = true })
end, { desc = "Debug: Evaluate expression" })
vim.keymap.set("n", "<leader>dt", dap_ui.toggle, { desc = "Debug: Toggle UI" })
vim.keymap.set("n", "<leader>dq", debug_adapter.terminate, { desc = "Debug: Terminate session" })
vim.keymap.set("n", "<leader>dds", function()
  local debug_adapter_widgets = require("dap.ui.widgets")
  debug_adapter_widgets.centered_float(debug_adapter_widgets.scopes, { border = "rounded" })
end, { desc = "Debug: Show scopes" })
vim.keymap.set("n", "<F6>", function()
  require("dap.ui.widgets").hover(nil, { border = "rounded" })
end, { desc = "Debug: Hover variable" })
vim.keymap.set("n", "<F17>", debug_adapter.run_last, { desc = "Debug: Run last configuration" })
vim.keymap.set("n", "<F21>", function()
  vim.ui.input({ prompt = "Breakpoint condition: " }, function(condition)
    if condition ~= nil then
      debug_adapter.set_breakpoint(condition)
    end
  end)
end, { desc = "Debug: Set conditional breakpoint" })

debug_adapter.listeners.after.event_initialized["dapui_config"] = function()
  dap_ui.open()
end

debug_adapter.listeners.before.event_terminated["dapui_config"] = function()
  dap_ui.close()
end

debug_adapter.listeners.before.event_exited["dapui_config"] = function()
  dap_ui.close()
end
