return {
  src = "https://github.com/folke/tokyonight.nvim",
  data = {
    setup = function()
      ---@diagnostic disable-next-line: missing-fields
      require("tokyonight").setup {
        transparent = true,

        on_highlights = function(highlights, colors)
          highlights.Folded = { fg = colors.blue0 }
          highlights.WinSeparator = { fg = colors.bg_visual }
          highlights.SnacksIndentScope = { fg = colors.blue0 }
          highlights["@variant"] = "@constructor"
        end,
      }

      vim.cmd.colorscheme "tokyonight-night"
    end,
  },
}
