return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false,
  build = ':TSUpdate',
  dependencies = { { 'williamboman/mason.nvim', opts = {} } },
  config = function()
    local treesitter = require 'nvim-treesitter'
    local can_install = vim.fn.executable 'tree-sitter' == 1

    if can_install then
      treesitter.install { 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc' }
    end

    local function start(buf, lang)
      if not vim.api.nvim_buf_is_valid(buf) or not pcall(vim.treesitter.start, buf, lang) then
        return
      end
      if lang == 'ruby' then
        vim.bo[buf].syntax = 'ON'
      elseif vim.treesitter.query.get(lang, 'indents') then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('custom-treesitter', { clear = true }),
      callback = function(event)
        local lang = vim.treesitter.language.get_lang(event.match)
        if not lang then
          return
        end
        if vim.treesitter.language.add(lang) then
          start(event.buf, lang)
        elseif can_install and vim.tbl_contains(treesitter.get_available(), lang) then
          treesitter.install(lang):await(vim.schedule_wrap(function()
            start(event.buf, lang)
          end))
        end
      end,
    })
  end,
}
