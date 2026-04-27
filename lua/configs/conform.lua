local options = {
  formatters_by_ft = {
    lua = { "stylua" },
    python = { "black" },
    cpp = { "clang-format" },
    c = { "clang-format" },
    javascript = { "prettier" },
    typescript = { "prettier" },
    javascriptreact = { "prettier" },
    typescriptreact = { "prettier" },
    php = { "php_cs_fixer" },
    html = { "prettier" },
    css = { "prettier" },
    json = { "prettier" },
  },

  formatters = {
    ["clang-format"] = {
      args = { "--style={BasedOnStyle: LLVM, IndentWidth: 4}", "-assume-filename=$FILENAME" },
    },
    prettier = {
      args = { "--tab-width", "4", "$FILENAME" },
    },
    stylua = {
      args = { "--indent-width", "4", "--indent-type", "Spaces", "-" },
    },
  },

  format_on_save = {
    timeout_ms = 1000,
    lsp_fallback = true,
  },
}

return options
