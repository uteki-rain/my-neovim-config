return {
  {"Aasim-A/scrollEOF.nvim"},
  {"vyfor/cord.nvim",
    build = ":Cord update",
    opts = {
      enabled = true,
      editor = { tooltip = "The Lua Interpreter" },
      display = {
        theme = "catppuccin",
        flavor = "accent",
      },
      timestamp = {
        reset_on_idle = true,
        reset_on_change = true,
      },
    },
  },
  {"akinsho/git-conflict.nvim",
    opts = {
      default_mappings = {
        prev = "[x", -- swapped
        next = "]x",
      },
    },
  },
  {"f-person/git-blame.nvim",
    opts = {
      enabled = true,
      date_format = "%Y-%m-%d %H:%M",
      highlight_group = "LineNr",
    },
  },
  {"nvim-mini/mini.surround",
    version = "*",
    opts = {
      mappings = {
        -- keeping consistent with tpope/vim-surround
        add = "ys", delete = "ds", replace = "cs",
        -- disable the rest
        find = "", find_left = "", highlight = "", update_n_lines = "",
        suffix_last = "", suffix_next = "", -- suffix to search with prev/next
      },
    },
  },
  {"nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons", },
    opts = {
      sections = {
        lualine_c = {{"filename",
          path = 1, -- relative path
        }},
      },
    },
  },
}
