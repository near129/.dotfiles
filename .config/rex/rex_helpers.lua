local M = {
  terminal_creator = 'com.superlogical.terminal',
}

-- The Rex server runs with a minimal PATH, so callers pass the search path explicitly.
-- rex.exec resolves argv[1] with env.PATH and keeps the rest of the environment.
function M.exec(argv, path)
  assert(type(path) == 'string' and path ~= '', 'exec requires a non-empty PATH')
  return assert(rex.exec(argv, { timeout = 10, env = { PATH = path } }))
end

function M.basename(path)
  return assert(path:match('([^/]+)/*$'), 'Directory has no name: ' .. path)
end

function M.pick(title, items)
  assert(#items > 0, 'No directories available for ' .. title)
  local selected, reason, detail = rex.ui.pick({ title = title, items = items })
  if not selected and reason ~= 'cancelled' then
    error(title .. ': ' .. (detail or reason or 'picker failed'))
  end
  return selected
end

function M.shell_layout(cwd)
  return rex.layout.block({ flavor = M.terminal_creator .. '.shell', options = { cwd = cwd } })
end

return M
