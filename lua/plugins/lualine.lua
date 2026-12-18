return {
  "nvim-lualine/lualine.nvim",
  dependencies = { {"nvim-tree/nvim-web-devicons"} },
  init = function()
    vim.opt.ruler = false
  end,
  opts = {
    options = { section_separators = { left = "", right = "" } },
    sections = {
      lualine_a = { { "mode", separator = { left = "", right = "" } } },
      lualine_b = { 
        {"filename",
        fmt = function(name)
          if vim.bo.buftype == "terminal" then
            return "Spawned task"
          end
          return name
        end
        },
        "branch"},
      lualine_c = {
          {"filetype",
          colored = false,
          icon_only = true,
          icon = { align = "left" }}
      },
      lualine_x = {},
      lualine_y = { "progress" },
      lualine_z = { { "location", separator = { left = "", right = "" } } }
    }
  },
  config = function(_, opts)
    local theme = require("lualine.themes.moonfly")
    for _, mode in pairs(theme) do
      if type(mode) == "table" and mode.c then
        mode.c.bg = "NONE"
      end
    end
    opts.options.theme = theme
    require("lualine").setup(opts)
  end
}
