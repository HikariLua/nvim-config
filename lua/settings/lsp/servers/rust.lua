return {
  rust_analyzer = {
    settings = {
      ["rust-analyzer"] = {
        checkOnSave = true,
        check = {
          command = "clippy",
          allTargets = true,
        },
        procMacro = {
          enable = true,
        },
      },
    },
  },
}
