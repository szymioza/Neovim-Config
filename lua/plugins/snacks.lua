return {
  "folke/snacks.nvim",
  init = function()
    local function hide_cursor()
      vim.api.nvim_set_hl(0, "InvisibleCursor", { reverse = true, blend = 100 })
      vim.opt.guicursor:append("a:InvisibleCursor")
    end

    local function show_cursor()
      vim.opt.guicursor:remove("a:InvisibleCursor")
    end

    vim.api.nvim_create_autocmd("User", {
      pattern = "SnacksDashboardOpened",
      callback = hide_cursor,
    })

    vim.api.nvim_create_autocmd("User", {
      pattern = "SnacksDashboardClosed",
      callback = show_cursor
    })
  end,
  opts = {
    dashboard = {
      preset = {
        keys = {
          { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
          { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.picker.files()" },
          { icon = "󰒲 ", key = "L", desc = "Lazy", action = ":Lazy" },
          { icon = " ", key = "q", desc = "Quit", action = ":qa" }
        }
      },
      sections = {
        { section = "header" },
        { section = "keys", indent = 2, padding = 1 , gap = 1 }
      }
    }
  }
}
