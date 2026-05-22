return {
  {"neovim/nvim-lspconfig",
    -- this is just data since Neovim v0.11+, but nevertheless...
    branch = "master",
    lazy = false,
    config = function()
      -- https://gpanders.com/blog/whats-new-in-neovim-0-11/#lspa
      vim.lsp.config("rust_analyzer", {
        settings = {
          ["rust-analyzer.diagnostics.disabled"] = {
            "inactive-code",
          },
        },
      })
      vim.lsp.config("superhtml", {
        filetypes = {"superhtml", "html"},
      })
      vim.api.nvim_create_autocmd('LspAttach', {
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if client:supports_method('textDocument/completion') then
            vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = false })
          end
        end,
      })
      vim.lsp.enable({"clangd", "pyright", "rust_analyzer", "superhtml"})
    end,
  },
  {"nvim-treesitter/nvim-treesitter",
    branch = "master",
    lazy = false,
    build = ":TSUpdateSync",
    dependencies = {
      -- idk if this is the right way to do this but let's try
      {"nvim-treesitter/nvim-treesitter-refactor",
        branch = "master",
      },
    },
    config = function()
      require("nvim-treesitter.configs").setup {
        ensure_installed = {
          "asm",
          "bash", "powershell",
          "c", "cpp", "cuda", "doxygen", "fortran", "llvm", "make", "cmake", "ninja",
          "css", "scss",
          "diff",
          "dockerfile", "yaml",
          "git_config", "git_rebase", "gitattributes", "gitcommit", "gitignore",
          "glsl", "hlsl",
          "haskell", "haskell_persistent",
          "html", "htmldjango", "vue", "tera",
          "java", "kotlin",
          "javascript", "typescript", "tsx",
          "json", "json5", "jsonc",
          "julia",
          "latex", "bibtex",
          "lua", "luadoc",
          "markdown", "markdown_inline",
          "nim",
          "nix",
          "nu",
          "passwd",
          "python", "rst",
          "regex",
          "rust", "toml", "wgsl", "wgsl_bevy",
          "sql", "prisma",
          "ssh_config",
          "tmux",
          "vim", "vimdoc",
          "xml",
        },
        sync_install = true,
        highlight = { enable = true },
        refactor = {
          navigation = {
            enable = true,
            keymaps = { list_definitions_toc = "gxO" }, -- clashes with LSP
          },
          smart_rename = {
            enable = true,
            keymaps = { smart_rename = "gxr" }, -- clashes with LSP
          },
          incremental_selection = { enable = true },
          indent = { enable = true }, -- apparently I didn't like this. why?
        },
      }
    end,
  },
}
