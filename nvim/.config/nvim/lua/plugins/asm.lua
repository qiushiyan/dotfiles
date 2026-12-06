-- Assembly, kept minimal (matching rust.lua): asm-lsp through nvim-lspconfig
-- and the asm treesitter parser, no extra plugins.
--
-- Primary use case is reading compiler-generated and textbook assembly (CS:APP
-- x86-64 AT&T / GAS and Apple Silicon ARM64): press `gh` on any instruction or
-- register to pull up ISA docs inline. Per-repo architecture and assembler
-- flavor live in `.asm-lsp.toml` (defaults to host arch arm64 when absent).
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        asm_lsp = {
          -- Installed via Homebrew (`brew install asm-lsp`).
          mason = false,
          filetypes = { "asm", "gas", "vmasm" },
        },
      },
    },
  },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "asm" } },
  },
}
