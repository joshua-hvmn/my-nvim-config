return {
  'nvim-treesitter/nvim-treesitter',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    -- pcall acts as a shock absorber. It prevents a crash if the file is missing.
    local status_ok, ts = pcall(require, 'nvim-treesitter')

    if not status_ok then
      vim.notify('Treesitter failed to load! Check :Lazy to see if it installed.', vim.log.levels.ERROR)
      return
    end

    -- On the `main` branch, install() replaces ensure_installed.
    -- Async, and silently skips parsers that are already installed.
    -- Needs `tree-sitter-cli` and a C compiler on PATH.
    ts.install {
      'lua',
      'python',
      'javascript',
      'typescript',
      'tsx',
      'html',
      'css',
      'bash',
      'markdown',
      'markdown_inline',
      'regex',
      'vim',
      'vimdoc',
      'toml',
      'json',
      'yaml',
      'dockerfile',
      'terraform',
      'sql',
      'make',
      'cmake',
      'go',
      'gomod',
      'gosum',
      'gowork',
      'java',
      'groovy',
      'graphql',
      'gitignore',
    }

    -- On `main`, setup() no longer turns on highlighting or indent: start them per buffer.
    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
        -- Skip filetypes with no parser installed (plugin buffers, plain text, ...)
        if not lang or not vim.treesitter.language.add(lang) then
          return
        end
        -- A parser exists, so let failures show (a stale query after an update, say)
        vim.treesitter.start(args.buf, lang)
        -- Only languages with indent rules: without them, indentexpr puts every line at column 0
        if vim.treesitter.query.get(lang, 'indents') then
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
