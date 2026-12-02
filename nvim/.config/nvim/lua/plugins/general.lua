-- General plugin configurations
-- For specialized configs, see: fff.lua, snacks.lua, yanky.lua

return {
  -- Auto-create directories when saving files
  { "jghauser/mkdir.nvim" },

  -- Diagnostics
  {
    "folke/trouble.nvim",
    opts = { use_diagnostic_signs = true },
  },

  -- Treesitter parsers: highlighting for viewing files; LSPs are only
  -- configured for typescript, markdown, and config formats
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "bash",
        "html",
        "javascript",
        "json",
        "lua",
        "markdown",
        "markdown_inline",
        "python",
        "query",
        "regex",
        "tsx",
        "typescript",
        "vim",
        "yaml",
      },
    },
  },

  -- left hand line numbers. It sets every window's 'statuscolumn' again on
  -- BufEnter, InsertEnter/Leave and more, so a window that hides its gutter
  -- has to win after it or set buftype=nofile, which it leaves alone.
  {
    "mluders/comfy-line-numbers.nvim",
    opts = {},
  },

  -- Mason tool installer
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "stylua",
        "shellcheck",
        "shfmt",
        "harper-ls",
        "oxfmt", -- conform's markdown formatter (lua/plugins/formatter.lua)
      },
    },
  },
}
