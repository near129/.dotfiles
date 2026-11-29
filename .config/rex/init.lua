rex.set('resume.trust.nvim', {
  command = { 'nvim' },
  detect = true,
})

local home = assert(os.getenv('HOME'))
local config = os.getenv('XDG_CONFIG_HOME') or (home .. '/.config')

require('project_session').setup({
  keybind = 'cmd+n',
  repositories = { config .. '/dotfiles', config .. '/systems' },
  search_dirs = { home .. '/dev' },
  search_depth = 4,
  exclude_dirs = { 'node_modules', '.claude', '.worktree', '.worktrees' },
})
