return {
  "okuuva/auto-save.nvim",
  version = "^1.0.0",
  cmd = "ASToggle",
  event = { "InsertLeave" },
  config = function()
    require("settings.autosave")
  end,
}
