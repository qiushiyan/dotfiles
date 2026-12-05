-- Rust, kept minimal: rust-analyzer through nvim-lspconfig and the treesitter
-- parser, no extra plugins. Formatting needs no conform entry: with no
-- formatter for rust, LazyVim's conform falls back to the LSP, which runs
-- rustfmt.
--
-- Inlay hints are off globally (lsp.lua) but on for Rust buffers: inferred
-- types and parameter names are much of what there is to read in Rust.
-- `<leader>uh` still toggles them per buffer.
--
-- LazyVim's `lang.rust` extra was left out on purpose: it adds rustaceanvim,
-- crates.nvim and a ~100 MB codelldb for runnables, macro expansion and
-- debugging. If those are wanted later, enable the extra as a whole rather
-- than adding rustaceanvim here: the extra turns this rust_analyzer entry off,
-- so the two never run side by side.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("rust_inlay_hints", { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client.name == "rust_analyzer" then
      vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
    end
  end,
})

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        rust_analyzer = {
          -- rustup's rust-analyzer ships with the toolchain, so its version
          -- always matches the compiler; Mason's copy would drift from it.
          mason = false,
          settings = {
            ["rust-analyzer"] = {
              -- clippy on save instead of plain `cargo check`
              check = { command = "clippy" },
            },
          },
        },
      },
    },
  },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "rust" } },
  },
}
