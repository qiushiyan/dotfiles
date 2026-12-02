-- Wrapped rows of a list item, task item or quote line up under its text: the
-- width of the match of 'formatlistpat' is the hanging indent. After the
-- runtime ftplugin, which sets the list pattern this extends.
vim.opt_local.breakindentopt = "list:-1"
vim.opt_local.formatlistpat = [[^\s*[-*+]\s\+\[[ xX]\]\s\+\|]] .. vim.bo.formatlistpat .. [[\|^\s*>\s*]]
