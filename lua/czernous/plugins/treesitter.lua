-- Syntax highlighting, indentation and code-structure text objects.
-- Setup lives in lua/czernous/treesitter.lua; keys are in keymaps.lua.
return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main', -- required for Neovim 0.12; master is archived
    -- Loaded for the first buffer whose filetype is a language. Not for Neovim's own
    -- folder listing (0.13: filetype "directory"), which `nvim <folder>` shows before
    -- the start screen replaces it.
    event = 'User CzernousSyntaxWanted',
    init = function()
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('czernous_treesitter_load', { clear = true }),
        callback = function(ev)
          if ev.match == 'directory' then return end
          vim.api.nvim_exec_autocmds('User', { pattern = 'CzernousSyntaxWanted', modeline = false })
          -- The plugin is set up now, after this buffer's FileType event: start it here.
          require('czernous.treesitter').attach(ev.buf, ev.match)
          return true -- once: from here on the plugin's own FileType handler does it
        end,
      })
    end,
    build = ':TSUpdate',
    dependencies = {
      { 'nvim-treesitter/nvim-treesitter-textobjects', branch = 'main' },
    },
    config = function()
      require('czernous.treesitter').setup() -- parsers, highlighting, text objects
    end,
  },
  -- Shows the enclosing function/class at the top of the window.
  { 'nvim-treesitter/nvim-treesitter-context', event = { 'BufReadPre', 'BufNewFile' } },
  -- To look at the syntax tree: the built-in :InspectTree / :Inspect.
}
