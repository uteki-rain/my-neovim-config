return {
  {"neovim/nvim-lspconfig",
    -- this is just data since Neovim v0.11+, but nevertheless...
    branch = "master",
    lazy = false,
    config = function()
      -- https://gpanders.com/blog/whats-new-in-neovim-0-11/#lspa
      local lspconfig = require "lspconfig"
      vim.lsp.config("clangd", {
        cmd = {
          '/usr/bin/clangd-21',
          '--background-index',
          '--query-driver=/usr/bin/clang-21,/usr/bin/clang++-21,/usr/local/cuda-13.3/bin/nvcc',
        },
        root_dir = lspconfig.util.root_pattern(".git", "compile_commands.json"),
      })
      vim.lsp.config("rust_analyzer", {
        settings = {
          ["rust-analyzer"] = {
            cargo = {
              allFeatures = true,
            },
            diagnostics = {
              disabled = { "inactive-code" },
            },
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
      vim.lsp.enable({
        "clangd",
        "csharp_ls",
        "pyright",
        "rust_analyzer",
        "superhtml",
      })
    end,
  },
  {"nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require "nvim-treesitter"
      local parsers = {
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
        "json", "json5",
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
        -- "tmux",
        "vim", "vimdoc",
        "xml",
      }
      ts.setup()
      ts.install(parsers)
      vim.api.nvim_create_autocmd('FileType', {
        pattern = parsers,
        callback = function()
          -- highlight
          vim.treesitter.start()

          -- folds
          vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
          vim.wo[0][0].foldmethod = 'expr'
          vim.wo[0][0].foldenable = false

          -- indents
          vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })
    end,
  },
  {"mfussenegger/nvim-jdtls",
    branch = "master",
    lazy = false,
  },
  {"nvim-orgmode/orgmode",
    branch = "master",
    config = function()
      require"orgmode".setup {
        org_agenda_files = "~/orgfiles/**/*",
        org_default_notes_file = "~/orgfiles/refile.org",
      }
      vim.lsp.enable"org"
    end,
  },
}
