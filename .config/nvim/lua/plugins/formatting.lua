-- extend LazyVim's conform setup through opts; a custom `config` function would replace it
return {
  "stevearc/conform.nvim",
  opts = {
    formatters_by_ft = {
      json = { "prettier" },
    },
  },
}
