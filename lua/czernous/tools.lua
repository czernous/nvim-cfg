-- Finding programs on $PATH without ever making the editor wait.
--
-- Asking Neovim (`executable()`) costs ~100 ms per program that isn't there when
-- $PATH has slow entries (network or Windows mounts), so programs are located
-- ONCE per $PATH value, by a background shell, and remembered. A new $PATH
-- (e.g. direnv entering a devshell) is looked up afresh.

local M = {}

-- $PATH value -> { program = absolute path | false }
local located = {}

-- How long the lookup may take before it is stopped (a field so a check can shorten it).
M.timeout_ms = 10000

--- Find `programs`; calls back with { program = path | false }, never blocking.
--- A lookup that runs out of time or cannot start answers with what is already
--- known and remembers nothing else, so the next request asks again.
function M.locate(programs, callback)
  local path = vim.env.PATH or ''
  located[path] = located[path] or {}
  local known, unknown = located[path], {}
  for _, program in ipairs(programs) do
    if known[program] == nil then unknown[#unknown + 1] = program end
  end
  if #unknown == 0 then return callback(known) end
  local script = 'for p in "$@"; do printf "%s=%s\\n" "$p" "$(command -v "$p" 2>/dev/null)"; done'
  local function gave_up(why)
    vim.notify('Looking for ' .. table.concat(unknown, ', ') .. ' ' .. why, vim.log.levels.WARN)
    callback(known)
  end
  local started = pcall(vim.system, vim.list_extend({ 'sh', '-c', script, 'sh' }, unknown),
    { text = true, timeout = M.timeout_ms }, function(r)
      vim.schedule(function()
        if r.code == 124 then
          return gave_up(('did not finish within %g s (a folder on $PATH may not answer).'):format(M.timeout_ms / 1000))
        end
        for line in (r.stdout or ''):gmatch('[^\n]+') do
          local program, where = line:match('^([^=]+)=(.*)$')
          if program then known[program] = where ~= '' and where or false end
        end
        for _, program in ipairs(unknown) do
          if known[program] == nil then known[program] = false end
        end
        callback(known)
      end)
    end)
  if not started then gave_up('failed: `sh` could not be started.') end
end

return M
