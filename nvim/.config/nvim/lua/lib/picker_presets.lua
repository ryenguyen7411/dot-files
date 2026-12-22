--- Shared Snacks picker chrome (vscode layout + input keys) for fd/rg and fff backends.
local M = {}

M.vscode_chrome = function()
  return {
    layout = { preset = 'vscode', layout = { width = 0.5 } },
    win = {
      input = {
        keys = {
          ['<Esc>'] = { 'close', mode = { 'n', 'i' } },
          ['<C-f>'] = { 'toggle_focus', mode = { 'n', 'i' } },
        },
      },
      list = {
        keys = {
          ['<C-f>'] = 'toggle_focus',
        },
      },
    },
  }
end

-- A transform rather than `exclude`: smart's buffers and recent sources ignore `exclude`.
local function hide_tests(item, ctx)
  if not ctx.picker.opts.tests and item.file and ('/' .. item.file):find('/__tests__/', 1, true) then
    return false
  end
end

--- Hide `__tests__` folders by default; <C-x> shows them (badge `t` in the title).
local function tests_toggle()
  return {
    tests = false,
    toggles = { tests = 't' },
    transform = hide_tests,
    win = {
      input = { keys = { ['<C-x>'] = { 'toggle_tests', mode = { 'n', 'i' } } } },
      list = { keys = { ['<C-x>'] = 'toggle_tests' } },
    },
  }
end

-- Leave `src/components/` out of the displayed path: it is on nearly every row. Only below the
-- picker's cwd, and on a copy of the item, so opening the file still uses the real path.
local function short_path(item, picker)
  local cwd = picker:cwd() .. '/'
  local path = Snacks.picker.util.path(item)
  if path and vim.startswith(path, cwd) then
    local shown = ('/' .. path:sub(#cwd + 1)):gsub('/src/components/', '/', 1)
    item = setmetatable({ _path = cwd .. shown:sub(2) }, { __index = item })
  end
  return Snacks.picker.format.file(item, picker)
end

M.snacks_files = function()
  return vim.tbl_deep_extend('force', M.vscode_chrome(), tests_toggle(), {
    format = short_path,
    hidden = true,
    ignored = true,
    args = {
      '-FHIL',
      '--type=f',
      '--color=never',
      '--strip-cwd-prefix',
      '--no-ignore',
      '--ignore-file',
      vim.fn.expand '~/.config/fd/.fdignore',
    },
    filter = { cwd = true },
    formatters = {
      file = {
        filename_first = true,
      },
    },
  })
end

M.snacks_smart = function()
  return vim.tbl_deep_extend('force', M.snacks_files(), {
    transform = function(item, ctx)
      if hide_tests(item, ctx) == false then
        return false
      end
      -- smart's default transform, which this one replaces
      return require('snacks.picker.transform').unique_file(item, ctx)
    end,
  })
end

M.snacks_grep = function()
  return vim.tbl_deep_extend('force', M.vscode_chrome(), tests_toggle(), {
    format = short_path,
    hidden = true,
    ignored = true,
    args = {
      '-FHLSn.',
      '--color=never',
      '--column',
      '--no-heading',
      '--trim',
      '--no-ignore',
      '--ignore-file',
      vim.fn.expand '~/.config/rg/.rgignore',
    },
    formatters = {
      file = {
        filename_first = true,
        min_width = 50, -- keep the path readable, cut the matched line instead
      },
    },
  })
end

M.fff_files = function()
  return vim.tbl_deep_extend('force', M.vscode_chrome(), {
    formatters = {
      file = {
        filename_first = true,
      },
    },
  })
end

M.fff_grep = function()
  return vim.tbl_deep_extend('force', M.vscode_chrome(), {
    formatters = {
      file = {
        filename_first = true,
      },
    },
  })
end

return M
