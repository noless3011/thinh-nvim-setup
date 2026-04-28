_G.cmp_filter_kind = nil
return {
  {
    "neovim/nvim-lspconfig",
    config = function()
      -- Loads NvChad's base LSP defaults
      require("nvchad.configs.lspconfig").defaults()
      -- Loads the custom lspconfig.lua file we just edited
      require "configs.lspconfig"
    end,
  },
  -- Your conform config
  {
    "stevearc/conform.nvim",
    event = "BufWritePre", -- format on save
    config = function()
      require "conform".setup(require "configs.conform")
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "vim", "lua", "vimdoc", "html", "css",
        "cpp",                 -- C++
        "javascript", "tsx",   -- JS and React
        "typescript",          -- TS
        "python",              -- Python
        "php",                 -- PHP
        "powershell",          -- PowerShell
        "markdown",            -- Markdown
        "markdown_inline",     -- Markdown Inline
      },
    },
  },
  {
    "hiphish/rainbow-delimiters.nvim",
    event = "BufReadPost",
    config = function()
      local rainbow_delimiters = require "rainbow-delimiters"

      vim.g.rainbow_delimiters = {
        strategy = {
          [""] = rainbow_delimiters.strategy["global"],
          vim = rainbow_delimiters.strategy["local"],
        },
        query = {
          [""] = "rainbow-delimiters",
          lua = "rainbow-blocks",
        },
        highlight = {
          "RainbowDelimiterRed",
          "RainbowDelimiterYellow",
          "RainbowDelimiterBlue",
          "RainbowDelimiterOrange",
          "RainbowDelimiterGreen",
          "RainbowDelimiterViolet",
          "RainbowDelimiterCyan",
        },
      }
    end,
  },
 -- 1. Plugin nvim-hlslens
  {
    "kevinhwang91/nvim-hlslens",
    event = { "BufReadPost", "BufNewFile" }, -- Khởi động khi mở file hoặc tạo file mới
    config = function()
      require("hlslens").setup()
    end,
  },

  -- 2. Plugin nvim-scrollbar
  {
    "petertriho/nvim-scrollbar",
    event = { "BufReadPost", "BufNewFile" }, -- Khởi động khi mở file
    dependencies = {
      "kevinhwang91/nvim-hlslens",
      -- "lewis6991/gitsigns.nvim", -- Đảm bảo gitsigns cũng đã được cài đặt
    },
    config = function()
      local scrollbar = require("scrollbar")
      scrollbar.setup({
        show = true,
        handle = {
          text = " ",
          color = "#555555",
          hide_if_all_visible = true,
        },
        marks = {
          Cursor = {
            text = "•",
            priority = 0,
            color = "#d3869b", -- Màu tím nhạt cho con trỏ
          },
          Search = {
            text = { "s", "S" },        -- Đã đổi thành chữ s
            priority = 1,
            color = "#fe8019", -- Màu cam rực rỡ cho tìm kiếm
          },
          Error = {
            text = { "-", "=" },
            priority = 2,
            color = "#fb4934", -- Màu đỏ cho lỗi
          },
          Warn = {
            text = { "-", "=" },
            priority = 3,
            color = "#fabd2f", -- Màu vàng cho cảnh báo
          },
          Info = {
            text = { "-", "=" },
            priority = 4,
            color = "#83a598", -- Màu xanh biển cho thông tin
          },
          Hint = {
            text = { "-", "=" },
            priority = 5,
            color = "#8ec07c", -- Màu xanh lá cho gợi ý
          },
          Misc = {
            text = { "-", "=" },
            priority = 6,
            color = "#7c6f64",
          },
          GitAdd = {
            text = "┆",
            priority = 7,
            color = "#b8bb26", -- Màu xanh lá cây (Git Add)
          },
          GitChange = {
            text = "┆",
            priority = 7,
            color = "#458588", -- Màu xanh dương (Git Change)
          },
          GitDelete = {
            text = "▁",
            priority = 7,
            color = "#cc241d", -- Màu đỏ đậm (Git Delete)
          },
        },
        handlers = {
          search = true,
          gitsigns = true,
        },
      })
    end,
  },
  {
    "max397574/better-escape.nvim",
    event = "InsertEnter",
    config = function()
      require("better_escape").setup({
        default_mappings = false,
        mappings = {
          i = {
            i = {
              j = "<Esc>",
            },
          },
        },
      })
    end,
  },
  {
    "yuttie/comfortable-motion.vim",
    event = "VeryLazy",
    config = function()
      -- Optional: Configure friction (default is 80.0)
      vim.g.comfortable_motion_friction = 80.0
      vim.g.comfortable_motion_air_drag = 2.0
    end,
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "quarto", "codecompanion" }, -- Use ft to lazy load on markdown files
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons"
    },
    config = function()
      require("render-markdown").setup({
        -- NvChad specific: adjust highlight groups if they clash with your theme
        heading = {
          icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
        },
        checkbox = {
          enabled = true,
        },
        -- Since you use CopilotChat, you might want it enabled there too
        file_types = { "markdown", "copilot-chat" },
      })
    end,
  },
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    opts = function()
      -- This loads your lua/configs/cmp.lua file
      return require "configs.cmp"
    end,
  },
  {
    "nvim-zh/colorful-winsep.nvim",
    event = { "WinLeave" },
    config = function()
      require "configs.winsep"
    end,
  },
  {
    "olimorris/codecompanion.nvim",
    cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions" },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    opts = {
      -- NOTE: The log_level is in `opts.opts`
      opts = {
        log_level = "DEBUG", -- or "TRACE"
      },
    },
  },
  {
    "akinsho/git-conflict.nvim",
    version = "*",
    event = "VeryLazy",
    config = function()
      require("git-conflict").setup(require "configs.git-conflict")
    end,
  },
  {
    "kdheepak/lazygit.nvim",
    lazy = false,
    cmd = {
      "LazyGit",
      "LazyGitConfig",
      "LazyGitCurrentFile",
      "LazyGitFilter",
      "LazyGitFilterCurrentFile",
    },
    -- optional for floating window border decoration
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
  },
  {
    "linux-cultist/venv-selector.nvim",
    dependencies = {
      "nvim-telescope/telescope.nvim",
      "nvim-lua/plenary.nvim",
      "neovim/nvim-lspconfig",
    },
    opts = {
      options = {
        notify_user_on_venv_activation = true,
      },
    },
    ft = "python",
    cmd = { "Venv", "VenvSelect" },
    config = function(_, opts)
      require("venv-selector").setup(opts)
      vim.api.nvim_create_user_command("Venv", "VenvSelect", {})
    end,
  },

  {
    "nvim-tree/nvim-tree.lua",
    opts = {
      filters = {
        git_ignored = false,
      },
    },
  },
}
