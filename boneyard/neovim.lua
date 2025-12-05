local customColors = {
  bg = "#16181a",
  bgAlt = "#1e2124",
  bgHighlight = "#3c4048",
  fg = "#E0E0E0",
  grey = "#6c757d",
  blue = "#4a90e2",
  green = "#50c878",
  cyan = "#40e0d0",
  red = "#cd5c5c",
  yellow = "#f0e68c",
  magenta = "#d87093",
  pink = "#ff69b4",
  orange = "#e9967a",
  navajo = "#ffdead",
  purple = "#9370db",
}

return {
  "scottmckendry/cyberdream.nvim",
  lazy = false,
  priority = 1000,
  config = function()
    require("cyberdream").setup({
      transparent = true,
      italic_comments = true,
      terminal_colors = false,
      hide_fillchars = true,
      borderless_telescope = false,
      theme = {
        variant = "default",
        colors = customColors,
      },
      overrides = function()
        return {
          Number = { fg = customColors.orange },
          Boolean = { fg = customColors.navajo },
          Constant = { fg = customColors.navajo },

          ["@boolean"] = { fg = customColors.navajo },
          ["@constant"] = { fg = customColors.navajo },
          ["@constant.builtin"] = { fg = customColors.navajo },
          ["@number"] = { fg = customColors.orange },
        }
      end,


    })

    vim.cmd("colorscheme cyberdream")
  end,
}
