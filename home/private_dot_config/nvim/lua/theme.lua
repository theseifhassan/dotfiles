vim.pack.add { 'https://github.com/folke/tokyonight.nvim' }
require('tokyonight').setup {
  style = 'night',
  light_style = 'day',
  transparent = true,
  styles = {
    comments = { italic = false },
    sidebars = 'transparent',
    floats = 'transparent',
  },
}
vim.cmd.colorscheme 'tokyonight'

local function sync_background_from_macos_appearance()
  vim.system({ 'defaults', 'read', '-g', 'AppleInterfaceStyle' }, { text = true }, function(res)
    local bg = (res.stdout or ''):match 'Dark' and 'dark' or 'light'
    vim.schedule(function()
      if vim.o.background ~= bg then vim.o.background = bg end
    end)
  end)
end

if vim.fn.has 'mac' == 1 then
  vim.api.nvim_create_autocmd('FocusGained', {
    group = vim.api.nvim_create_augroup('auto-background', { clear = true }),
    callback = sync_background_from_macos_appearance,
  })
end
