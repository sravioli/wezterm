---@module "events.format-window-title"

local warp = require "warp.api" ---@class Warp.Api
local fs = warp.filesystem ---@class Warp.FileSystem
local wt = require "wezterm" ---@class Wezterm

---Program name when `title` is a program's path, else `title` itself: a slash
---in a sentence (`Fix client/server sync`) does not make it a path. Windows
---program paths may hold spaces.
---@param title string
---@return string
local function program_name(title)
  local windows_exe = title:lower():match "^%a:[/\\].*%.exe%s?$"
  if windows_exe or not title:find "%s" then
    title = fs.basename(title)
  end
  return (title:gsub("%.exe%s?$", ""))
end

---@param tab TabInformation
---@param pane PaneInformation
---@param tabs MuxTabObj[]
---@param _panes Pane[]
---@param _config Config
---@return string
---@diagnostic disable-next-line: unused-local
wt.on("format-window-title", function(tab, pane, tabs, _panes, _config)
  local zoomed = ""
  if tab.active_pane.is_zoomed then
    zoomed = "[Z] "
  end

  local index = ""
  if #tabs > 1 then
    index = ("[%d/%d] "):format(tab.tab_index + 1, #tabs)
  end

  ---tab title
  local title = program_name(pane.title)

  -- Same check as utils/tab-title.lua: the process itself is nvim(.exe).
  local proc = fs.basename(pane.foreground_process_name or ""):lower():gsub("%.exe$", "")
  if proc == "nvim" then
    local cwd_uri = pane.current_working_dir
    local cwd = cwd_uri and fs.basename(cwd_uri.file_path) or ""
    title = ("Neovim (dir: %s)"):format(cwd)
  end

  return zoomed .. index .. title
end)
