---@module "utils.program-name"

local fs = require("warp.api").filesystem ---@class Warp.FileSystem

---Program name without its folder, `.exe` or case: `C:\Tools\Pwsh.exe` -> `pwsh`.
---@param path string|nil
---@return string
return function(path)
  return (fs.basename(path or ""):lower():gsub("%.exe$", ""))
end
