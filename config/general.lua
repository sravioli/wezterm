local warp = require "warp.api" ---@class Warp.Api
local fs = warp.filesystem ---@class Warp.FileSystem

local sigil = require "sigil.api" ---@class Sigil.Api

local Config = {}

---Whether the Windows program `name` is in a `PATH` folder. WezTerm has no
---fallback for a missing shell: the window only shows an error.
---@param name string
---@return boolean
local function on_path(name)
  for dir in (os.getenv "PATH" or ""):gmatch "[^;]+" do
    local path = dir:gsub('"', "") .. "\\" .. name
    local file, _, code = io.open(path, "rb")
    if file then
      file:close()
      return true
    end
    -- A Microsoft Store program is an alias that exists but cannot be opened
    -- (EINVAL, where a missing file gives ENOENT).
    if code == 22 and path:lower():find("windowsapps", 1, true) then
      return true
    end
  end
  return false
end

if fs.is_win then
  local pwsh =
    { "pwsh", "-NoLogo", "-ExecutionPolicy", "RemoteSigned", "-NoProfileLoadTime" }
  local has_pwsh = on_path "pwsh.exe"
  -- Every Windows has PowerShell 5; PowerShell 7 is a separate install.
  Config.default_prog = has_pwsh and pwsh or { "powershell.exe", "-NoLogo" }

  local menu = {
    {
      label = sigil.icon "pwsh.exe" .. " PowerShell V5",
      args = { "powershell.exe" },
      cwd = "~",
    },
    { label = "Command Prompt", args = { "cmd.exe" }, cwd = "~" },
  }
  if has_pwsh then
    table.insert(
      menu,
      1,
      { label = sigil.icon "pwsh.exe" .. " PowerShell V7", args = pwsh, cwd = "~" }
    )
  end
  -- Git's installer does not put its shell on PATH by default.
  local git_bash = (os.getenv "ProgramFiles" or "C:\\Program Files")
    .. "\\Git\\bin\\bash.exe"
  local file = io.open(git_bash, "rb")
  if file then
    file:close()
  end
  if file or on_path "sh.exe" then
    menu[#menu + 1] = {
      label = sigil.icon "git" .. " Git bash",
      args = { file and git_bash or "sh", "-l" },
      cwd = "~",
    }
  end
  Config.launch_menu = menu
end

Config.default_cwd = fs.home

-- ref: https://wezfurlong.org/wezterm/config/lua/SshDomain.html
Config.ssh_domains = {}

-- ref: https://wezfurlong.org/wezterm/multiplexing.html#unix-domains
Config.unix_domains = {}

return Config
