---@module "utils.tab-title"

-- Tab title rules (Copilot, shells, Neovim) used as mosaic's `tabs.title`
-- hook: `fun(tab, max_cells): string`. mosaic draws the rest of the tab.

local sigil = require "sigil.api" ---@class Sigil.Api
local warp = require "warp.api" ---@class Warp.Api
local fs = warp.filesystem ---@class Warp.FileSystem
local str = warp.string ---@class Warp.String
local program_name = require "utils.program-name"

local Icon = sigil.symbols()

local SHELLS = {
  fish = true,
  bash = true,
  zsh = true,
  sh = true,
  nu = true,
  pwsh = true,
  powershell = true,
  cmd = true,
}

-- Hoisted to module scope - the home directory never changes during a session.
local HOME = fs.home:gsub("/+$", "")
local HOME_BASENAME = HOME ~= "" and fs.basename(HOME) or nil
local HOME_ICON = "󰋜 "

---`text` with the home folder collapsed to `~` wherever it starts a whole path
---word: `fish in /home/me/src` -> `fish in ~/src`; `/home/media` is left alone.
---shortcut: case-sensitive, so a Windows title whose drive letter case differs
---from USERPROFILE keeps its full path.
---@param text string
---@return string
local function tilde_words(text)
  if HOME == "" then
    return text
  end
  for _, home in ipairs { HOME, (HOME:gsub("/", "\\")) } do
    local out, i = {}, 1
    while true do
      local s, e = text:find(home, i, true)
      if not s then
        break
      end
      local starts = s == 1 or text:sub(s - 1, s - 1):match "%s"
      local after = text:sub(e + 1, e + 1)
      local ends = after == "" or after == "/" or after == "\\" or after:match "%s"
      out[#out + 1] = text:sub(i, s - 1) .. ((starts and ends) and "~" or home)
      i = e + 1
    end
    out[#out + 1] = text:sub(i)
    text = table.concat(out)
  end
  return text
end

---The pane's cwd as a path with `~` for home, or nil when WezTerm has none.
---`pane` is a PaneInformation snapshot: fields only, no methods.
---@return string|nil
local function pane_cwd(pane)
  local url = pane.current_working_dir
  return url and url.file_path and fs.tilde(url.file_path) or nil
end

local function has_process_icon(process)
  return sigil.get(process, { fallback = false }) ~= nil
end

local function process_icon(process)
  return sigil.icon(process, { fallback = false }) or ""
end

---`text` cut to `max_cells`; `mode` "left" keeps the end, for paths.
local function truncate(text, max_cells, mode)
  if str.fits(text, max_cells) then
    return text
  end
  if max_cells <= 1 then
    return ""
  end
  return str.truncate(mode or "right", text, max_cells)
end

local function format_copilot_idle(pane, title_budget)
  local cwd = pane_cwd(pane) or "~"

  local icon = process_icon "GitHub Copilot"
  local prefix = icon .. " (" .. Icon.Folder .. " "
  local suffix = ")"
  local decoration_width = str.width(prefix .. suffix)

  cwd = truncate(cwd, title_budget - decoration_width, "left")
  return prefix .. cwd .. suffix
end

local function format_copilot_chat(title, title_budget)
  local chat_title =
    title:gsub("^🤖%s*[-:]*%s*", ""):gsub("^GitHub Copilot%s*[-:]*%s*", "")

  if chat_title == "" then
    chat_title = "GitHub Copilot"
  end

  local icon = process_icon "GitHub Copilot"
  local prefix = icon .. " "

  chat_title = truncate(chat_title, title_budget - str.width(prefix))
  return prefix .. chat_title
end

local function parse_title(title)
  local rest_candidate, proc_candidate = title:match "^(.-)%s*%-%s*(%S+)$"
  if proc_candidate and has_process_icon(proc_candidate) then
    return proc_candidate, rest_candidate
  else
    local proc_candidate2, rest_candidate2 = title:match "^(%S+)%s*%-?%s*(.*)$"
    if proc_candidate2 and has_process_icon(proc_candidate2) then
      return proc_candidate2, rest_candidate2
    end
  end
end

---Whether `rest`, the text beside a shell's name, names the folder it is in and
---not a script it runs (`bash deploy.sh`, `bash ~/deploy.sh`).
---@param rest string
---@return boolean
local function names_folder(rest)
  if rest == "" or rest == HOME_BASENAME or rest:match "^in%s" then
    return true
  end
  local is_path = rest:match "^[~/]" or rest:match "^%a:[/\\]"
  return is_path ~= nil and not rest:match "[^/\\]%.%a*sh%f[%W]"
end

local function format_shell(pane, process, rest, title_budget)
  local cwd = (rest or ""):gsub("^in%s+", "")
  local at = pane_cwd(pane)
  if cwd == "" then
    -- A bare `fish` title names no folder: ask the pane, not guess `~`.
    cwd = at or ""
  end
  -- A shell titles the home folder by its bare name (`fish in srv`): the
  -- whole word, and only at home when the pane says where it is.
  if cwd == HOME_BASENAME and (at == nil or at == "~") then
    cwd = HOME_ICON
  end

  local prefix = process_icon(process) .. (cwd == "" and "" or " in ")
  local prefix_width = str.width(prefix)

  cwd = truncate(cwd, title_budget - prefix_width, "left")
  return prefix .. cwd
end

local function format_neovim(pane, title_budget)
  local path = pane_cwd(pane)
  local cwd = path == "~" and HOME_ICON or (path and fs.basename(path) or "")

  local prefix = process_icon "nvim" .. " (" .. Icon.Folder .. " "
  local suffix = ")"
  local decoration_width = str.width(prefix .. suffix)

  cwd = truncate(cwd, title_budget - decoration_width)
  return prefix .. cwd .. suffix
end

--- Convert a raw pane/tab title into a display string.
---@param pane        table    active pane object
---@param raw_title   string   title of the active pane
---@param title_budget integer maximum cells available for the title text alone
---@return string
local function resolve_title(pane, raw_title, title_budget)
  local title = tilde_words((raw_title:gsub("^Copy mode: ", "")))

  -- GitHub Copilot idle pane title.
  if title == "GitHub Copilot" then
    return format_copilot_idle(pane, title_budget)
  end

  -- GitHub Copilot job/session title (usually starts with the robot emoji).
  if title:match "^🤖" or title:match "^GitHub Copilot%s*[-:]" then
    return format_copilot_chat(title, title_budget)
  end

  local process, rest = parse_title(title)

  -- Shell special treatment
  if process and SHELLS[program_name(process)] and names_folder(rest) then
    return format_shell(pane, process, rest, title_budget)
  end

  -- Neovim special treatment
  if program_name(pane.foreground_process_name) == "nvim" then
    return format_neovim(pane, title_budget)
  end

  -- Default treatment
  if process then
    title = process_icon(process) .. " " .. title
  end

  return truncate(title, title_budget)
end

---@param  tab       table   TabInformation
---@param  max_cells integer columns available for the title
---@return string
return function(tab, max_cells)
  local pane = tab.active_pane
  -- Like mosaic's default title: no control characters reach the bar.
  if tab.tab_title and #tab.tab_title > 0 then
    -- A name the user gave the tab: shown as typed.
    return truncate((tab.tab_title:gsub("%c", "")), max_cells)
  end
  return resolve_title(pane, (pane.title:gsub("%c", "")), max_cells)
end
