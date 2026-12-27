return {
  {
    -- nvim-treesitter `main` branch: no more `nvim-treesitter.configs`.
    -- It only installs parsers; highlighting/indent are enabled per buffer below.
    -- Needs the `tree-sitter` CLI (0.26.1+) and a C compiler to build parsers.
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      local ts = require('nvim-treesitter')

      ts.install {
        'bash', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'vim', 'vimdoc', 'gitcommit',
      }

      local no_indent = { ruby = true }
      local available -- cached list of installable parsers (for auto-install)

      local function attach(buf, lang)
        if not vim.api.nvim_buf_is_valid(buf) then return end
        if not pcall(vim.treesitter.start, buf, lang) then return false end
        if not no_indent[lang] then
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
        return true
      end

      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(args.match)
          if not lang or attach(args.buf, lang) ~= false then return end

          -- auto_install: parser missing, install it if nvim-treesitter knows it
          available = available or ts.get_available()
          if vim.tbl_contains(available, lang) then
            ts.install(lang):await(function(err)
              if not err then
                vim.schedule(function() attach(args.buf, lang) end)
              end
            end)
          end
        end,
      })
    end,
  },
  {
    'nvim-treesitter/nvim-treesitter-context',
    opts = {
      enable = true,
      mode = 'topline',
      max_lines = 3,
      trim_scope = 'outer',
    },
  },
}
