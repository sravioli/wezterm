-- Config for `.github/scripts/screenshots.sh`: the real wezterm.lua, loaded from
-- the repository root. WezTerm's config_dir is this folder, so the overrides
-- that load are the ones in ./overrides, never the repository's own: local
-- changes stay out of the shots.
-- `--[[@as]]`: LuaLS resolves "wezterm" to the repository's wezterm.lua.
local here = (require "wezterm" --[[@as Wezterm]]).config_dir
local repo = assert(os.getenv "SHOT_REPO", "SHOT_REPO is not set")
-- This folder first, for `overrides.<name>`; the repository for everything else.
package.path = ("%s/?.lua;%s/?/init.lua;%s/?.lua;%s/?/init.lua;"):format(
  here,
  here,
  repo,
  repo
) .. package.path

return dofile(repo .. "/wezterm.lua")
