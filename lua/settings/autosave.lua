require("auto-save").setup({
  enabled = true,
  trigger_events = {
    immediate_save = {},
    defer_save = { "InsertLeave" },
    cancel_deferred_save = { "InsertEnter" },
  },
  write_all_buffers = false,
})
