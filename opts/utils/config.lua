---@module "opts.utils.config"

---@class Opts.Utils.Config
---@field public builder? Opts.Utils.Config.Builder
---
---@class Opts.Utils.Config.Builder
---@field public enabled?     boolean Whether to use the WezTerm config builder (default: only when `WEZTERM_STRICT=1`).
---@field public strict_mode? boolean Whether to enable strict mode for the config builder.

return {
  -- Each `config_builder` assignment rebuilds a full Config (~2.5 ms per key,
  -- ~160 ms per load), so strict validation runs only on demand:
  -- `WEZTERM_STRICT=1 wezterm ls-fonts --text a`.
  builder = {
    enabled = os.getenv "WEZTERM_STRICT" == "1",
    strict_mode = true,
  },
}
