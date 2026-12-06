-- Draws a thin vertical guide line at a fixed column (like 'colorcolumn', but
-- a character instead of a shaded block).
--
-- The guide is skipped on any line whose content reaches the column. That
-- includes virtual text: inline text such as inlay hints is already counted by
-- virtcol(), and text after the end of the line (e.g. diagnostic messages) is
-- measured here, so the guide never draws over it.

local M = {}

local ns = vim.api.nvim_create_namespace 'guide'

local config = {
  column = 80,
  char = '│',
  highlight = 'VirtColumn',
  exclude_filetypes = { help = true, man = true, gitcommit = true, checkhealth = true },
}

-- Width of text drawn after the end of `row` (0-based), including the gap
-- Neovim leaves before it.
local function eol_virt_text_width(buf, row)
  local width = 0
  local marks = vim.api.nvim_buf_get_extmarks(buf, -1, { row, 0 }, { row, -1 }, { details = true, type = 'virt_text' })
  for _, mark in ipairs(marks) do
    local details = mark[4]
    local pos = details.virt_text_pos or 'eol'
    if (pos == 'eol' or pos == 'eol_right_align') and details.virt_text then
      width = width + 1
      for _, chunk in ipairs(details.virt_text) do
        width = width + vim.fn.strdisplaywidth(chunk[1])
      end
    end
  end
  return width
end

local leftcol = {}

function M.setup(opts)
  config = vim.tbl_extend('force', config, opts or {})

  vim.api.nvim_set_decoration_provider(ns, {
    on_win = function(_, win, buf)
      if vim.bo[buf].buftype ~= '' or config.exclude_filetypes[vim.bo[buf].filetype] then return false end
      if vim.api.nvim_win_get_config(win).relative ~= '' then return false end
      leftcol[win] = vim.api.nvim_win_call(win, vim.fn.winsaveview).leftcol or 0
    end,

    on_line = function(_, win, buf, row)
      local text_width = vim.api.nvim_win_call(win, function()
        if vim.fn.foldclosed(row + 1) ~= -1 then return math.huge end
        return vim.fn.virtcol { row + 1, '$' } - 1
      end)
      if text_width + eol_virt_text_width(buf, row) >= config.column then return end

      local win_col = config.column - 1 - leftcol[win]
      if win_col < 0 then return end
      vim.api.nvim_buf_set_extmark(buf, ns, row, 0, {
        virt_text = { { config.char, config.highlight } },
        virt_text_pos = 'overlay',
        virt_text_win_col = win_col,
        hl_mode = 'combine',
        ephemeral = true,
      })
    end,
  })
end

return M
