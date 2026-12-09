return {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      style = "night",
      transparent = false,
      terminal_colors = true,
      on_colors = function(colors)
        -- Match Ghostty's background, foreground, and ANSI accent colors.
        colors.bg = "#00111E"
        colors.bg_dark = "#00111E"
        colors.bg_float = "#011423"
        colors.bg_popup = "#011423"
        colors.bg_highlight = "#033259"
        colors.bg_visual = "#033259"
        colors.fg = "#CBE0F0"
        colors.fg_dark = "#9BB8CC"
        colors.fg_gutter = "#214969"
        colors.comment = "#7C9BB5"
        colors.blue = "#0FC5ED"
        colors.cyan = "#24EAF7"
        colors.green = "#44FFB1"
        colors.yellow = "#FFE073"
        colors.red = "#E52E2E"
        colors.magenta = "#A277FF"
        colors.purple = "#A277FF"
        colors.orange = "#FFE073"
        colors.border = "#214969"
      end,
      on_highlights = function(highlights, colors)
        highlights.Normal = { fg = colors.fg, bg = colors.bg }
        highlights.NormalNC = { fg = colors.fg, bg = colors.bg }
        highlights.SignColumn = { bg = colors.bg }
        highlights.EndOfBuffer = { fg = colors.bg_highlight, bg = colors.bg }
        highlights.LineNr = { fg = colors.fg_gutter, bg = colors.bg }
        highlights.CursorLineNr = { fg = colors.yellow, bg = colors.bg, bold = true }
        highlights.CursorLine = { bg = "#011A2B" }
        highlights.Visual = { bg = colors.bg_highlight }
        highlights.Comment = { fg = colors.comment, italic = true }
        highlights.String = { fg = colors.green }
        highlights.Character = { fg = colors.green }
        highlights.Number = { fg = colors.yellow }
        highlights.Boolean = { fg = colors.yellow }
        highlights.Constant = { fg = colors.yellow }
        highlights.Function = { fg = colors.cyan }
        highlights.Identifier = { fg = colors.fg }
        highlights.Statement = { fg = colors.magenta }
        highlights.Keyword = { fg = colors.magenta }
        highlights.Type = { fg = colors.blue }
        highlights.Special = { fg = colors.cyan }
        highlights.Error = { fg = colors.red }
        highlights.FloatBorder = { fg = colors.border, bg = colors.bg_float }
        highlights.NormalFloat = { fg = colors.fg, bg = colors.bg_float }
        highlights.StatusLine = { fg = colors.fg, bg = colors.bg_highlight }
        highlights.StatusLineNC = { fg = colors.fg_gutter, bg = colors.bg_dark }
      end,
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "tokyonight-night",
    },
  },
}
