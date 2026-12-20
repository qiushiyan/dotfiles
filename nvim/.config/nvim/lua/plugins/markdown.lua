return {
  -- lang.markdown's browser preview; markdown is read in the buffer
  -- (render-markdown, reader-view.lua) instead.
  { "iamcco/markdown-preview.nvim", enabled = false },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ---@module 'render-markdown'
    ---@type render.md.UserConfigopts
    opts = {
      code = {
        sign = true,
        width = "block",
        min_width = 45,
        left_pad = 2,
        language_pad = 2,
      },
      heading = {
        sign = true,
        icons = {},
      },
    },
  },
}
