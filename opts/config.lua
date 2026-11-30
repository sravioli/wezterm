---@module "opts.config"

---@class Opts.Config
---@field public color? Opts.Config.Color
---
---@class Opts.Config.Color
---@field public opacity?         number                           Window background opacity.
---@field public default_schemes? Opts.Config.Color.DefaultSchemes Default colorscheme names.
---
---@class Opts.Config.Color.DefaultSchemes
---@field public dark?  string Colorscheme name for dark appearance.
---@field public light? string Colorscheme name for light appearance.

return {
  color = {
    opacity = 1,
    default_schemes = {
      dark = "kanagawa-wave",
      light = "kanagawa-lotus",
    },
  },
}
