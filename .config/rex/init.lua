rex.set('resume.trust.nvim', {
  command = { 'nvim' },
  detect = true,
})

local home = assert(os.getenv('HOME'))
local config = os.getenv('XDG_CONFIG_HOME') or (home .. '/.config')

-- Search path for commands run through rex.exec.
local path = table.concat({
  home .. '/.nix-profile/bin',
  '/run/current-system/sw/bin',
  '/nix/var/nix/profiles/default/bin',
  '/opt/homebrew/bin',
  '/usr/bin',
  '/bin',
  '/usr/sbin',
  '/sbin',
}, ':')

require('project_session').setup({
  path = path,
  keybind = 'cmd+n',
  repositories = { config .. '/dotfiles', config .. '/systems' },
  search_dirs = { home .. '/dev' },
  search_depth = 2,
  exclude_dirs = { 'node_modules', '.claude', '.worktree', '.worktrees' },
})
