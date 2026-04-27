local cmp = require "cmp"
local types = require "cmp.types"

local options = require("nvchad.configs.cmp")

-- Mapping for internal Kind IDs
local kind_map = {
  class = types.lsp.CompletionItemKind.Class,
  ["function"] = types.lsp.CompletionItemKind.Function,
  variable = types.lsp.CompletionItemKind.Variable,
  text = types.lsp.CompletionItemKind.Text,
}

-- Re-define sources with global filtering and priority
options.sources = cmp.config.sources({
  { 
    name = "nvim_lsp", 
    priority = 1000,
    entry_filter = function(entry)
      if not _G.cmp_filter_kind then return true end
      local kind = entry:get_kind()
      local target = kind_map[_G.cmp_filter_kind]
      
      if _G.cmp_filter_kind == "function" then
        return kind == types.lsp.CompletionItemKind.Function or kind == types.lsp.CompletionItemKind.Method
      end
      return kind == target
    end
  },
  { 
    name = "luasnip", 
    priority = 750,
    -- Hide snippets if we are specifically filtering for Class/Func
    entry_filter = function()
      return not _G.cmp_filter_kind
    end
  },
  { 
    name = "buffer", 
    priority = 500,
    -- Hide buffer text if a specific filter is active
    entry_filter = function()
      return not _G.cmp_filter_kind
    end
  },
})

return options
