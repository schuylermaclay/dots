return {
  {
    "max397574/better-escape.nvim",
    config = function()
      require("better_escape").setup({
        timeout = vim.o.timeoutlen, -- the time in which the keys must be hit in ms
        default_mappings = false, -- only the mapping below, not the plugin's jj/jk set in every mode
        mappings = {
          i = { j = { k = "<Esc>" } },
        },
      })
    end,
  },
}
