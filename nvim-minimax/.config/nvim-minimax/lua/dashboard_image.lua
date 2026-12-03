-- Draw 'assets/luffy.png' over blank lines on the 'snacks.nvim' dashboard.
--
-- Zellij rejects the Kitty "Unicode placeholders" that 'snacks.image' uses, but
-- it does accept direct placements. Neovim knows nothing about those, so the
-- image has to be drawn and deleted by hand: a timer, running only while a
-- dashboard exists, compares what should be on screen with what is.
--
-- Terminals without image support (or a missing file) get the braille `header`.
local M = {}

local path = vim.fn.stdpath('config') .. '/assets/luffy.png'
local ratio = 1161 / 1650 -- height / width, in pixels
local id = 7731 -- arbitrary Kitty image id

local function in_zellij()
  if not vim.env.ZELLIJ then return false end
  return vim.env.TERM_PROGRAM == 'ghostty' or vim.env.TERM_PROGRAM == 'kitty' or vim.env.KITTY_WINDOW_ID ~= nil
end

-- Size in cells, or nil if no image can be shown in a window this size
local function size(win)
  if not vim.uv.fs_stat(path) then return end
  if not (in_zellij() or Snacks.image.supports_terminal()) then return end
  -- Based on the screen, not the window: the dashboard starts without tabline and
  -- statusline, which come back (shrinking it) once the explorer is entered
  local rows = vim.o.lines - 4
  local width = math.min(80, vim.api.nvim_win_get_width(win), math.floor(rows * 2 / ratio))
  local height = math.floor(width * ratio / 2 + 0.5)
  if width > 0 and height > 0 then return width, height end
end

--- Dashboard section: blank lines for the image, otherwise the braille header
function M.section()
  local _, height = size(0)
  if not height then return { section = 'header' } end
  return { text = '', padding = height - 1 }
end

-- Direct placement (Zellij) ---------------------------------------------------

local encoded ---@type string?
local shown, seen ---@type string?, string?
local timer

local delete_sequence = ('\27_Ga=d,d=I,i=%d,q=2\27\\'):format(id)

local function delete()
  if not shown then return end
  vim.api.nvim_ui_send(delete_sequence)
  shown = nil
end

local function draw(pos)
  if not encoded then
    local file = assert(io.open(path, 'rb'))
    encoded = vim.base64.encode(file:read('*a'))
    file:close()
  end
  -- A move deletes the old image in the same write, so it doesn't blink
  local out = { shown and delete_sequence or '', ('\0277\27[%d;%dH'):format(pos.row, pos.col) }
  for i = 1, #encoded, 4096 do
    local head = i == 1 and ('a=T,f=100,i=%d,c=%d,r=%d,C=1,q=2,'):format(id, pos.width, pos.height) or ''
    local more = i + 4096 <= #encoded and 1 or 0
    out[#out + 1] = ('\27_G%sm=%d;%s\27\\'):format(head, more, encoded:sub(i, i + 4095))
  end
  out[#out + 1] = '\0278'
  vim.api.nvim_ui_send(table.concat(out))
end

-- Images are drawn above all text, so hide while a float covers the area
local function covered(pos, dashboard)
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local config = vim.api.nvim_win_get_config(win)
    if win ~= dashboard and config.relative ~= '' and not config.hide then
      local at = vim.api.nvim_win_get_position(win)
      local border = (config.border and config.border ~= 'none') and 2 or 0
      local top, left = at[1] + 1, at[2] + 1
      local bottom = top + vim.api.nvim_win_get_height(win) + border
      local right = left + vim.api.nvim_win_get_width(win) + border
      if top < pos.row + pos.height and bottom > pos.row and left < pos.col + pos.width and right > pos.col then
        return true
      end
    end
  end
  return false
end

-- Where the image belongs right now (1-based screen cells), if anywhere
local function target()
  if vim.fn.mode() == 'c' then return end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype == 'snacks_dashboard' then
      local width, height = size(win)
      if not height then return end
      -- Likewise centered on the screen rather than on the blank lines, which move
      local top = vim.api.nvim_win_get_position(win)[1] + 1
      local bottom = top + vim.api.nvim_win_get_height(win) - height
      local row = math.max(top, math.min(math.floor((vim.o.lines - height) / 2) + 1, bottom))
      -- Center on the whole screen, so that opening a sidebar (explorer) doesn't
      -- move the image. It only shifts if it wouldn't fit in the window there.
      local left = vim.api.nvim_win_get_position(win)[2] + 1
      local right = left + vim.api.nvim_win_get_width(win) - width
      local col = math.max(left, math.min(math.floor((vim.o.columns - width) / 2) + 1, right))
      local pos = { row = row, col = col, width = width, height = height }
      if not covered(pos, win) then return pos end
      return
    end
  end
end

local function dashboard_exists()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == 'snacks_dashboard' then return true end
  end
  return false
end

local function stop()
  delete()
  seen = nil
  if timer then
    timer:stop()
    timer:close()
    timer = nil
  end
end

local function tick()
  if not timer then return end
  if not dashboard_exists() then return stop() end
  local pos = target()
  -- The screen size is part of the key: resizing needs a redraw
  local key = pos and table.concat({ pos.row, pos.col, pos.width, pos.height, vim.o.columns, vim.o.lines }, ',')
  -- Act only once the layout held still for a tick: while windows are being
  -- opened it passes through states that would make the image flash
  if key ~= shown and key == seen then
    if key then
      draw(pos)
      shown = key
    else
      delete()
    end
  end
  seen = key
end

-- Whether a dashboard is in a window of the current tabpage
local function dashboard_visible()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == 'snacks_dashboard' then return true end
  end
  return false
end

local function start()
  if timer then return end
  timer = assert(vim.uv.new_timer())
  timer:start(50, 120, vim.schedule_wrap(tick))
end

-- Unicode placeholders (terminal without a multiplexer) -----------------------

local placement
local function place()
  if placement then placement:close() end
  placement = nil
  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].filetype ~= 'snacks_dashboard' then return end
  local width, height = size(0)
  if not height then return end
  local row = math.max(vim.api.nvim_buf_line_count(buf) - height, 0) + 1
  local col = math.max(math.floor((vim.api.nvim_win_get_width(0) - width) / 2), 0)
  placement = Snacks.image.placement.new(buf, path, {
    pos = { row, col },
    range = { row, col, row + height - 1, col },
    inline = true,
    conceal = true,
    width = width,
    height = height,
  })
end

--- Call before the dashboard is first opened
function M.setup()
  Config.new_autocmd('User', 'SnacksDashboardUpdatePost', function()
    if in_zellij() then return start() end
    place()
  end, 'Draw dashboard image')
  -- Remove the image right away instead of waiting for the next tick
  Config.new_autocmd({ 'CmdlineEnter', 'TabLeave' }, '*', delete, 'Hide dashboard image')
  -- Merely focusing another window (e.g. the explorer) must not remove it
  Config.new_autocmd('BufEnter', '*', function()
    vim.schedule(function()
      if shown and not dashboard_visible() then delete() end
    end)
  end, 'Remove dashboard image once the dashboard is gone')
  Config.new_autocmd({ 'VimLeavePre', 'VimSuspend' }, '*', delete, 'Remove dashboard image')
end

return M
