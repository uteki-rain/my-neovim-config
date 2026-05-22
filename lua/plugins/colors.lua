local vv = require"vv"
local vvc = vv.colo

return {
  {"Shatur/neovim-ayu", lazy = false,
    config = function()
      require"ayu".setup {
        mirage = true,
        overrides = function()
          local cs = require"ayu.colors"
          local c_nu = vvc.hexhash.hsvllerp(0.6, {cs.entity, cs.constant})
          c_nu = vvc.hexhash.hsvllerp(0.3, {cs.comment, c_nu})
          c_nu = vvc.hexhash.hsvllerp(0.5, {cs.line, c_nu})
          return {
            LineNr = { fg = c_nu },
          }
        end,
      }
      -- vim.cmd.colorscheme "ayu"
    end,
  },
  {"catppuccin/nvim", name="catppuccin.nvim", lazy = false,
    -- config = function() vim.cmd.colorscheme "catppuccin-macchiato" end,
  },
  {"folke/tokyonight.nvim"},
  {"loctvl842/monokai-pro.nvim"},
  {"rebelot/kanagawa.nvim", lazy = false,
    config = function()
      require"kanagawa".setup {
        background = {
          dark = "dragon",
          light = "lotus",
        },
      }
      vim.cmd.colorscheme "kanagawa"
    end,
  },
}
