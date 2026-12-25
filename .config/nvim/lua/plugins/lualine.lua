return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-web-devicons" },
  event = "VimEnter",
  config = function()
    -- vim の lightline (~/.vim/autoload/lightline/colorscheme/dotfiles.vim) と同じ配色
    local c = {
      fg_dark = "#1e1e1e",
      fg_light = "#d4d4d4",
      bg_dark = "#1e1e1e",
      bg_mid = "#2d2d2d",
      blue = "#569cd6",
      red = "#f44747",
      orange = "#ce9178",
      gray = "#888888",
      green = "#98c379",
    }
    local function mode(color)
      return {
        a = { fg = c.fg_dark, bg = color, gui = "bold" },
        b = { fg = c.fg_light, bg = c.bg_mid },
        c = { fg = c.fg_light, bg = c.bg_dark },
      }
    end
    local theme = {
      normal = mode(c.blue),
      insert = mode(c.red),
      replace = mode(c.red),
      visual = mode(c.orange),
      command = mode(c.green),
      inactive = {
        a = { fg = c.gray, bg = c.bg_mid },
        b = { fg = c.gray, bg = c.bg_mid },
        c = { fg = c.gray, bg = c.bg_dark },
      },
    }

    require("lualine").setup({
      options = {
        component_separators = { left = "", right = "" },
        section_separators = { left = "", right = "" },
        theme = theme,
      },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { { "filename", path = 1 }, "branch" },
        lualine_c = {
          {
            "diff",
            symbols = { added = " ", modified = " ", removed = " " },
            separator = "  |  ",
          },
          {
            "diagnostics",
            symbols = { error = " ", warn = " ", info = " ", hint = " " },
          },
        },
        lualine_x = { { "encoding", "fileformat" }, { "filetype", "searchcount" } },
        lualine_y = { "location" },
        lualine_z = { os.date("%H:%M") },
      },
      inactive_sections = {
        lualine_a = {},
        lualine_b = {},
        lualine_c = {},
        lualine_x = {},
        lualine_y = {},
        lualine_z = {},
      },
    })
  end,
}
