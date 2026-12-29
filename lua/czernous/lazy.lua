-- Plugin manager setup.
--
-- Plugins normally live under Neovim's data folder and are fetched from the
-- lockfile. They may instead be supplied from outside (e.g. a read-only Nix
-- store path) by setting $NVIM_PLUGIN_ROOT: then nothing is installed or
-- written there.
local external = vim.env.NVIM_PLUGIN_ROOT
-- The config itself normally is ~/.config/nvim. It may instead live anywhere
-- (the Nix package carries its own copy) and say where with $NVIM_CONFIG_ROOT:
-- that folder is then kept on the runtime path, so its Lua modules and its
-- language-server settings (after/lsp) are found. (lazy.nvim rebuilds the
-- runtime path from Neovim's standard folders; `rtp.paths` adds to it.)
local config_root = vim.env.NVIM_CONFIG_ROOT
if config_root == '' then config_root = nil end
local plugin_root = external or (vim.fn.stdpath('data') .. '/lazy')
local lazypath = plugin_root .. '/lazy.nvim'
-- First start only: fetch the plugin manager, at the commit lazy-lock.json names.
-- Blocking is right here: nothing else can run before it exists.
--- Run git; returns nil, or what went wrong.
local function git(args)
  local started, process = pcall(vim.system, vim.list_extend({ 'git' }, args), { text = true })
  if not started then return 'git could not be started' end
  local result = process:wait(60000)
  if result.code == 124 then return 'git did not finish within 60 s' end
  if result.code ~= 0 then return 'git failed: ' .. vim.trim(result.stderr or '') end
end

local function locked_commit()
  local ok, commit = pcall(function()
    local lock = (config_root or vim.fn.stdpath('config')) .. '/lazy-lock.json'
    return vim.json.decode(table.concat(vim.fn.readfile(lock), '\n'))['lazy.nvim'].commit
  end)
  if ok and type(commit) == 'string' and #commit == 40 and commit:match('^%x+$') then return commit end
end

if not external and not vim.uv.fs_stat(lazypath) then
  local why = git({ 'clone', '--filter=blob:none', '--branch=stable', 'https://github.com/folke/lazy.nvim.git', lazypath })
  local commit = locked_commit()
  if not why and commit then why = git({ '-C', lazypath, 'checkout', '--quiet', commit }) end
  if why then
    vim.fn.delete(lazypath, 'rf') -- it did not exist before: the next start tries again
    vim.api.nvim_echo({ { 'Cannot fetch the plugin manager: ' .. why
      .. '\nCheck that git is installed and the network is up, then start Neovim again.' } }, true, { err = true })
    return false
  end
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup('czernous.plugins', {
  root = plugin_root,
  lockfile = external and (vim.fn.stdpath('state') .. '/lazy-lock.json') or nil,
  install = { missing = not external },
  -- Nothing loads at startup unless a spec says `lazy = false` (only the theme
  -- does). Every other plugin names what loads it: a key, a command, a file
  -- opening, insert mode... See each spec in lua/czernous/plugins/.
  defaults = { lazy = true },
  -- No plugin here uses luarocks; disabling it avoids health errors and a bootstrap.
  rocks = { enabled = false },
  -- Nor do we read other package formats' spec files (saves a scan at startup).
  pkg = { enabled = false },
  change_detection = { notify = false },
  performance = {
    rtp = {
      paths = config_root and { config_root, config_root .. '/after' } or {},
      -- Built-in plugins this config never uses at startup. (osc52 stays on: it
      -- lets <leader>y copy through the terminal itself when no clipboard tool is
      -- installed. matchit is loaded with the first file: see init.lua.)
      disabled_plugins = { 'gzip', 'tarPlugin', 'tohtml', 'tutor', 'zipPlugin', 'rplugin', 'spellfile', 'netrwPlugin', 'matchit' },
    },
  },
})
