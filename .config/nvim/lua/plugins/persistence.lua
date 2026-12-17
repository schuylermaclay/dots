-- lua/plugins/persistence.lua
return {
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = {
      -- directory where session files are saved
      -- dir = vim.fn.expand(vim.fn.stdpath("state") .. "/sessions/"),

      -- save session files per directory
      options = { "buffers", "curdir", "tabpages", "winsize", "help", "globals" },
      pre_save = nil,
      save_empty = false,
      -- automatically save session on leaving Neovim
      -- save_empty = false,

      -- need = 1,

      -- branch = true,

      -- automatically restore the last session when opening Neovim
      -- autoload = true,
    },
    -- keys config for manual control
    keys = {
      {
        "<leader>qs",
        function()
          require("persistence").load()
        end,
        desc = "Restore Session",
      },
      {
        "<leader>ql",
        function()
          require("persistence").load({ last = true })
        end,
        desc = "Restore Last Session",
      },
      {
        "<leader>qd",
        function()
          require("persistence").stop()
        end,
        desc = "Don't Save Current Session",
      },
    },
  },
}
