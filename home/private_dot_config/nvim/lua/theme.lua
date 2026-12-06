vim.pack.add { { src = 'https://github.com/rose-pine/neovim', name = 'rose-pine' } }
require('rose-pine').setup {
  -- 'auto' follows vim.o.background: `dark_variant` when dark, dawn when light.
  variant = 'auto',
  dark_variant = 'main',
  styles = {
    italic = false,
    transparency = true,
  },
  highlight_groups = {
    -- Colour of the column-80 guide line (lua/guide.lua).
    VirtColumn = { fg = 'highlight_med' },
  },
}

if vim.fn.has 'mac' == 1 then
  local cmd = { 'defaults', 'read', '-g', 'AppleInterfaceStyle' }
  local function parse(res) return (res.stdout or ''):match 'Dark' and 'dark' or 'light' end

  -- Set the right variant before the first paint.
  vim.o.background = parse(vim.system(cmd, { text = true }):wait())

  -- Changing 'background' makes Neovim reload the active colorscheme, so
  -- rose-pine swaps variants by itself.
  local function sync()
    vim.system(cmd, { text = true }, function(res)
      local bg = parse(res)
      vim.schedule(function()
        if vim.o.background ~= bg then vim.o.background = bg end
      end)
    end)
  end

  -- Poll instead of relying on FocusGained: toggling the system appearance
  -- doesn't move focus away from the terminal, and not every terminal reports
  -- focus changes.
  local timer = assert(vim.uv.new_timer())
  timer:start(2000, 2000, sync)
  vim.api.nvim_create_autocmd('FocusGained', {
    group = vim.api.nvim_create_augroup('auto-background', { clear = true }),
    callback = sync,
  })
end

vim.cmd.colorscheme 'rose-pine'

-- Guide at column 80, drawn as a thin line instead of a shaded column
-- (lua/guide.lua). Its colour is the VirtColumn group above.
require('guide').setup { column = 80 }
