return {
  "nvim-lualine/lualine.nvim",
  event = "VeryLazy",
  opts = {
    options = {
      component_separators = "",
      section_separators = { left = "", right = "" },
    },
    sections = {
      lualine_a = { { "mode", separator = { left = "" }, right_padding = 2 } },
      lualine_b = {
        "branch",
      },
      lualine_c = {
        "filename",
        {
          "diff",
          -- separator = { right = "", right_padding = 2 },
          symbols = { added = " ", modified = " ", removed = " " },
          diff_color = {
            added = { fg = require("catppuccin.palettes").get_palette("mocha").green },
            modified = { fg = require("catppuccin.palettes").get_palette("mocha").yellow },
            removed = { fg = require("catppuccin.palettes").get_palette("mocha").red },
          },
        },
      },
      lualine_x = {
        { "filetype", separator = "", padding = { left = 1, right = 1 } },
      },
      lualine_y = {
        { "progress", separator = "|", padding = { left = 1, right = 1 } },
      },
      lualine_z = {
        { "location", separator = { right = "" }, padding = { left = 0, right = 0 } },
      },
    },
  },

  specs = {
    {
      "rebelot/heirline.nvim",
      optional = true,
      opts = function(_, opts)
        opts.statusline = nil
        opts.winbar = nil
      end,
    },
  },
}
