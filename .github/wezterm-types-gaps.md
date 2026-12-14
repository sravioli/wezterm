# wezterm-types gaps

This page lists places where
[DrKJeff16/wezterm-types](https://github.com/DrKJeff16/wezterm-types) does not
match the WezTerm API that this config and the `.wz` plugins use. The check used
`bba4eac`, upstream `main` as of 2025-06-19. Each entry is a candidate upstream
contribution. Remove an entry once the fix ships in wezterm-types.

The search diffed every `wezterm.*` access in this repository and in the plugins
against the declarations in wezterm-types. It also diffed every window, pane and
tab method call. Each hit was then checked by hand.

## Missing

| API | In WezTerm | Used by | Workaround today |
| --- | --- | --- | --- |
| `wezterm.serde` (`json_encode`, `json_decode`, also `json_encode_pretty`, `toml_*`, `yaml_*`) | Module for (de)serialising JSON, TOML and YAML. No `SerdeMod` class and no `serde` field on `Wezterm`. | harbor, memo, mosaic, stargaze, warp | none: `undefined-field` |
| `wezterm.procinfo` | Field missing on `Wezterm`, although the `ProcInfoMod` class exists in `types/wezterm/procinfo`. | none yet | — |
| `wezterm.to_string(value)` | Renders any Lua value as a string, like the debug overlay does. | chord, warp | `---@diagnostic disable-line: undefined-field` in `chord.wz/plugin/chord/logger.lua` |
| `pane:get_progress()` | Progress a program reported with OSC `9;4` (nightly). | mosaic (`modules/progress.lua`) | none: `undefined-field` |
| `PaneInformation.progress` | Same progress, on the snapshot passed to tab and status events (nightly). | mosaic (`engine/progress.lua`) | none |

## Wrong

| API | Declared | Should be | Hit in | Workaround today |
| --- | --- | --- | --- | --- |
| `PaneInformation.current_working_dir` | `string` | `Url?` on current WezTerm (the method next to it already allows `Url`) | `events/format-window-title.lua:34` (`cwd_uri.file_path`) | none: `undefined-field` |
| `Pane:get_current_working_dir()` | `string \| Url` | `Url?`: nil when unknown ("if known" in its own description). `string` only on old builds | `warp.wz/plugin/warp/filesystem.lua:173,210` | `---@diagnostic disable-line: undefined-field` after a `type(...) == "userdata"` check |

## Not wezterm-types gaps

These items were checked and ruled out, so nobody needs to check them again:

- `require "wezterm"` typed as this config: LuaLS resolves the module to the
  repository's own `wezterm.lua`. The files cast it (`---@class Wezterm`,
  `--[[@as Wezterm]]`), and `config/font.lua` and `mappings/*.lua` disable
  `undefined-field` for it.
- `wezterm.plugin._bootstrap_plugins`: the plugins' own convention in
  `plugin/init.lua`, not WezTerm API.
- `Mosaic.Options` fields (`config/tab-bar.lua:13`): mosaic declares the class
  only as casts, with no `@field` lines. Fix in mosaic.wz.
- The plugins' APIs (`chord.command`, `lantern.light`, ...): LuaLS needs the
  jetpack clones in its library. In Neovim, lazydev loads them.
