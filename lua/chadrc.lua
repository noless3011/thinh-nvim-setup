-- This file needs to have same structure as nvconfig.lua 
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua

---@type ChadrcConfig
local M = {}

M.base46 = {
  theme = "kanagawa",
}

-- Create the :Mp command here if you still want the command itself
vim.api.nvim_create_user_command("Mp", function()
  require("render-markdown").toggle()
end, { desc = "Toggle Markdown Render" })

return M
