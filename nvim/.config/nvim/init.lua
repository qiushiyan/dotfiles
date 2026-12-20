-- Needs Neovim 0.13+: the config calls its APIs (vim.uri, nvim_win_resize,
-- the autocmd `buf` key). `make brew` installs but never upgrades, so a new
-- Neovim release means `brew upgrade neovim` on every machine together.

-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
-- enable custom plugins
require("custom")
