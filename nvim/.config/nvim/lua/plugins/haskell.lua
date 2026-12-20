-- Haskell, kept minimal: haskell-language-server through nvim-lspconfig and
-- the treesitter parser, no extra plugins.
--
-- The toolchain comes from ghcup (Brewfile, desk machines), which installs
-- nothing by itself; on a new machine:
--   ghcup install ghc 9.12.4 --set
--   ghcup install cabal 3.14.2.0 --set
--   ghcup install hls latest --set
-- GHC 9.12 because HLS's hlint plugin is unsupported on 9.10 and 9.14.1 (avoid
-- 9.12.1 and 9.12.3, which no HLS supports). cabal 3.14, not 3.16: 3.16's
-- `cabal init` writes `cabal-version: 3.16`, which the ormolu inside HLS
-- 2.15 cannot parse, so formatting fails in every new project. Move cabal
-- up once an HLS release formats a 3.16 project.
--
-- HLS does the rest itself:
-- formatting (ormolu, lspconfig's default; with no conform formatter for
-- haskell, LazyVim's conform falls back to the LSP), hlint hints with their
-- quick fixes, and Eval.
--
-- Code lenses are off globally (LazyVim's default) but on for Haskell
-- buffers: Eval runs through them. Write `-- >>> expr` in a comment and
-- `<leader>cc` writes the result below it, so examples stay as rerunnable
-- checks.
--
-- LazyVim's `lang.haskell` extra was left out on purpose: it adds
-- haskell-tools.nvim (REPL toggle, Hoogle), haskell-snippets with LuaSnip
-- beside blink, and fourmolu and hlint as separate Mason tools. If those are
-- wanted later, enable the extra as a whole: it turns this hls entry off, so
-- haskell-tools and lspconfig never both start HLS.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("haskell_codelens", { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client.name == "hls" then
      vim.lsp.codelens.enable(true, { bufnr = ev.buf })
    end
  end,
})

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        hls = {
          -- ghcup's HLS is built for the exact GHC it installed beside it;
          -- Mason's copy would not track the compiler.
          mason = false,
        },
      },
    },
  },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "haskell" } },
  },
}
