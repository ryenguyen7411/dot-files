--- Shared Snacks picker chrome (vscode layout + input keys) for fd/rg and fff backends.
local M = {}

M.vscode_chrome = function()
  return {
    layout = { preset = 'vscode' },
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

M.snacks_files = function()
  return vim.tbl_deep_extend('force', M.vscode_chrome(), tests_toggle(), {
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
        truncate = 100,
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
        truncate = 40,
      },
    },
  })
end

M.fff_files = function()
  return vim.tbl_deep_extend('force', M.vscode_chrome(), {
    formatters = {
      file = {
        filename_first = true,
        truncate = 100,
      },
    },
  })
end

M.fff_grep = function()
  return vim.tbl_deep_extend('force', M.vscode_chrome(), {
    formatters = {
      file = {
        filename_first = true,
        truncate = 40,
      },
    },
  })
end

return M
