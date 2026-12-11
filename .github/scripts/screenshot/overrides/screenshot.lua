-- Screenshot override, loaded instead of the repository's overrides/: keeps the
-- machine's state out of the shots and opens the scene named by $SHOT_SCENE.
-- Settings come from the environment, so screenshots.sh stays the only place
-- that knows the defaults.
local wezterm = require "wezterm" ---@class Wezterm

local repo = assert(os.getenv "SHOT_REPO", "SHOT_REPO is not set")
local scene = assert(os.getenv "SHOT_SCENE", "SHOT_SCENE is not set")
local tmp = assert(os.getenv "SHOT_TMP", "SHOT_TMP is not set")
local projects = assert(os.getenv "SHOT_PROJECTS", "SHOT_PROJECTS is not set")
-- Bar-only scenes, as mosaic.wz shoots its presets: an undecorated window of
-- the bar plus one row, which the script crops to the bar.
local bar_only = scene:match "^mode_" ~= nil
  or scene == "responsive"
  or scene == "widths"
  or scene == "stock"
-- Hint page to show in a mode_* scene.
local page = tonumber(os.getenv "SHOT_PAGE") or 1

-- scene -> the binding that opens it: { key table or nil for the leader, key }.
-- The shots use the config's own bindings, so they show what a user gets.
local SCENES = {
  showcase = false,
  stock = false,
  widths = false,
  responsive = { nil, "w" },
  mode_leader = false, -- the script holds the leader key itself
  mode_harbor = { nil, "o" },
  mode_help = { nil, "h" },
  mode_window = { nil, "w" },
  mode_font = { nil, "f" },
  mode_copy = { nil, "c" },
  mode_search = { nil, "s" },
  mode_lantern = { nil, "p" },
  command = { nil, " " },
  harbor = { nil, "o" },
  jetpack = { nil, "j" },
  picker_colorscheme = { "lantern_mode", "c" },
  picker_font = { "lantern_mode", "f" },
  picker_font_size = { "lantern_mode", "s" },
  picker_font_leading = { "lantern_mode", "l" },
}
assert(SCENES[scene] ~= nil, "unknown scene: " .. scene)

---Action bound to `key` in `key_table`, or to `<leader>key` when it is nil.
local function bound(config, key_table, key)
  local keys = key_table and config.key_tables[key_table] or config.keys
  for _, k in ipairs(keys) do
    if k.key == key and (key_table or tostring(k.mods):find "LEADER") then
      return k.action
    end
  end
  error(("no binding for %s in %s"):format(key, key_table or "leader"))
end

---Neovim, with the user's own Neovim config, on `file` of this config with
---`line` at the top of the window. No swap file and no shada: the shot leaves
---nothing behind. $NVIM_SCREENSHOT asks that config to drop its notifications,
---LSP progress and lenses.
local function nvim(file, line)
  return {
    args = { "nvim", "-n", "-i", "NONE", "+" .. line, "-c", "normal! zt", file },
    cwd = repo,
    set_environment_variables = { NVIM_SCREENSHOT = "1" },
  }
end

---@type Override
return {
  opts = {
    events = {
      format_window_title = { enabled = false },
      update_status = { enabled = scene ~= "stock" },
    },
  },
  plugins = {
    -- The config_dir is this folder: point jetpack at the real lockfile.
    jetpack = { lockfile = repo .. "/jetpack-lock.json", auto_check = false },
    -- Kept on, so jetpack does not list its clone as unused, but starring nothing.
    stargaze = { dry_run = true, state_file = tmp .. "/stargaze.json" },
    kanagawa = { scheme = os.getenv "SHOT_KANAGAWA" or "wave" },
    -- A fresh state file: no saved theme, font or GPU picks.
    lantern = { persistence = { path = tmp .. "/lantern-state.json" } },
    -- Demo data only: no zoxide history, projects or saved sessions.
    harbor = {
      sessions = { dir = tmp .. "/sessions" },
      sources = {
        zoxide = { enabled = false },
        projects = { roots = { projects } },
        dirs = { paths = { "/usr/share", "/usr/lib", "/etc" } },
      },
    },
  },
  config = function(config)
    config.enable_wayland = false -- XWayland: KDE draws the title bar spectacle captures
    config.window_decorations = bar_only and "NONE" or "TITLE | RESIZE"
    config.initial_cols = tonumber(os.getenv "SHOT_COLS") or 120
    config.initial_rows = bar_only and 1 or tonumber(os.getenv "SHOT_ROWS") or 36
    config.check_for_updates = false
    if bar_only then
      config.window_padding = { left = 0, right = 0, top = 0, bottom = 0 }
    end
    if scene == "mode_leader" then
      -- The script presses the leader once; keep it held until the capture.
      config.leader.timeout_milliseconds = 60000
    end

    local binding = SCENES[scene] and bound(config, SCENES[scene][1], SCENES[scene][2])

    -- The title bar names the feature on show.
    wezterm.on("format-window-title", function()
      return "wezterm: " .. scene
    end)

    wezterm.on("gui-startup", function()
      -- How the leader hints fit the bar: every binding gets its key, then the
      -- space left upgrades them to a word, then to the full description.
      local tab, pane, window = wezterm.mux.spawn_window(nvim("utils/chord.lua", 250))
      -- The login shell in the home directory, as a new tab opens it.
      window:spawn_tab { cwd = wezterm.home_dir }
      tab:activate()
      -- The GUI window exists only after startup returns. spectacle captures
      -- the focused window, so take the focus before the scene opens.
      wezterm.time.call_after(1, function()
        local gui = window:gui_window()
        if scene:match "^mode_" then
          -- As wide as the screen, like mosaic.wz's shots: room for every hint.
          local width = wezterm.gui.screens().active.width
          gui:set_inner_size(width, gui:get_dimensions().pixel_height)
        end
        gui:focus()
        if binding then
          gui:perform_action(binding, pane)
        end
        if page > 1 then
          -- Once the bar has drawn the hints, page forward to this shot's page.
          wezterm.time.call_after(1, function()
            local chord = require "chord.api"
            for _ = 2, page do
              gui:perform_action(chord.hint_action(nil, 1), gui:active_pane())
            end
          end)
        end
      end)
    end)
  end,
}
