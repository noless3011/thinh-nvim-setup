local nvim_nvchad = require "nvchad.configs.lspconfig"

local on_attach = nvim_nvchad.on_attach
local on_init = nvim_nvchad.on_init
local capabilities = nvim_nvchad.capabilities

-- 1. Standard servers
local servers = {
  "html",
  "cssls",
  "ts_ls",
  "intelephense",
  "prismals",
  "jsonls",
  "tailwindcss",
}

for _, lsp in ipairs(servers) do
  vim.lsp.config(lsp, {
    on_attach = on_attach,
    on_init = on_init,
    capabilities = capabilities,
  })
  vim.lsp.enable(lsp)
end

-- 1.1 PowerShell Setup (Needs explicit bundle path on Windows)
local bundle_path = vim.fn.stdpath "data" .. "/mason/packages/powershell-editor-services"

-- Check if the directory exists before enabling
if vim.fn.isdirectory(bundle_path) == 1 then
  vim.lsp.config("powershell_es", {
    on_attach = on_attach,
    on_init = on_init,
    capabilities = capabilities,
    settings = {
      powershell = {
        scriptAnalysis = { enable = true },
      },
    },
    bundle_path = bundle_path,
  })
  vim.lsp.enable "powershell_es"
end

-- 2. Modern Basedpyright Setup
vim.lsp.config("basedpyright", {
  on_attach = on_attach,
  on_init = on_init,
  capabilities = capabilities,
  settings = {
    basedpyright = {
      analysis = {
        typeCheckingMode = "basic",
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        diagnosticMode = "openFilesOnly",
      },
    },
  },
})
vim.lsp.enable "basedpyright"

-- 3. clangd Setup (Modern API)
local clangd_driver = vim.fn.has("win32") == 1 and "C:\\ProgramData\\mingw64\\mingw64\\bin\\gcc.exe" or "/usr/bin/gcc,/usr/bin/g++"

vim.lsp.config("clangd", {
  on_attach = on_attach,
  on_init = on_init,
  capabilities = capabilities,
  cmd = {
    "clangd",
    "--query-driver=" .. clangd_driver,
    "--background-index",
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
    "--function-arg-placeholders",
    "--fallback-style={BasedOnStyle: LLVM, IndentWidth: 4}",
  },
})
vim.lsp.enable "clangd"
