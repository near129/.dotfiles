local helpers = require('rex_helpers')

local M = {}

local function directory(options, path)
  return helpers.exec({ 'test', '-d', path }, options.path).ok
end

local function discover(options, dir, roots)
  -- The .git directory is one level below the repository root.
  -- --hidden and --no-ignore keep hidden and gitignored repositories, and --prune stops at each .git.
  local argv = {
    'fd',
    '--hidden',
    '--no-ignore',
    '--type',
    'd',
    '--prune',
    '--absolute-path',
    '--print0',
    '--max-depth',
    tostring(options.search_depth + 1),
    '--glob',
  }
  for _, name in ipairs(options.exclude_dirs) do
    table.insert(argv, '--exclude')
    table.insert(argv, name)
  end
  table.insert(argv, '.git')
  table.insert(argv, dir)
  local result = helpers.exec(argv, options.path)
  assert(result.ok, result.stderr)

  -- fd prints directories with a trailing slash.
  for path in result.stdout:gmatch('([^%z]+)%z') do
    roots[assert(path:match('^(.*)/%.git/$'), 'Unexpected fd output: ' .. path)] = true
  end
end

local function repositories(options)
  local roots = {}
  for _, path in ipairs(options.repositories) do
    if directory(options, path .. '/.git') then
      roots[path] = true
    end
  end
  for _, dir in ipairs(options.search_dirs) do
    if directory(options, dir) then
      discover(options, dir, roots)
    end
  end

  local items = {}
  for path in pairs(roots) do
    table.insert(items, { id = path, title = helpers.basename(path), subtitle = path, icon = 'folder' })
  end
  table.sort(items, function(a, b)
    return a.id < b.id
  end)
  return items
end

local function worktrees(options, repo)
  local result = helpers.exec({ 'git', '-C', repo, 'worktree', 'list', '--porcelain', '-z' }, options.path)
  assert(result.ok, result.stderr)

  local items = {}
  for record in result.stdout:gmatch('(.-)%z%z') do
    local path = record:match('^worktree ([^%z]+)')
    if path and not record:match('%zbare$') and not record:match('%zprunable') and directory(options, path) then
      local main = #items == 0 and path == repo
      table.insert(items, {
        id = path,
        title = main and 'Repository directory' or helpers.basename(path),
        subtitle = path,
        detail = record:match('%zbranch refs/heads/([^%z]+)') or 'detached HEAD',
        icon = main and 'folder' or 'branch',
      })
    end
  end
  return items
end

function M.setup(options)
  assert(type(options.path) == 'string' and options.path ~= '', 'path must be a non-empty string')
  local depth = options.search_depth
  assert(type(depth) == 'number' and depth >= 0 and depth % 1 == 0, 'search_depth must be a non-negative integer')
  local action = 'project_session'
  rex.action({
    name = action,
    title = 'New Project Session…',
    keywords = 'repository git worktree',
    run = function(ctx)
      local repo = helpers.pick('Choose a Git repository', repositories(options))
      if not repo then
        return
      end

      local label = helpers.basename(repo)
      local cwd = helpers.pick('Choose a directory for ' .. label, worktrees(options, repo))
      if not cwd then
        return
      end
      assert(directory(options, cwd), 'Directory no longer exists: ' .. cwd)

      if cwd ~= repo then
        label = label .. '/' .. helpers.basename(cwd)
      end
      local session = assert(rex.call('session.create', {
        label = label,
        initial_windows = { { window_label = 'Terminal', layout = helpers.shell_layout(cwd) } },
      }))
      if ctx.client_id then
        rex.client.queue('session.select', { session_id = session.session_id })
      end
      return session
    end,
  })
  rex.bind(options.keybind, action)
end

return M
