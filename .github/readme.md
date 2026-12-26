# sravioli/wezterm

<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/showcase/light.png">
  <img alt="Configuration showcase" src="./assets/showcase/dark.png">
</picture>

A modular [WezTerm](https://wezfurlong.org/wezterm/) configuration built from
small plugins: a responsive status bar, Vim-style modal keybindings,
interactive pickers, and an override system for local changes.
[jetpack.wz](https://github.com/sravioli/jetpack.wz) installs the plugins and
pins each one to a release.

## Installation

> [!NOTE]
>
> **Requirements:**
>
> - [WezTerm **nightly**](https://wezfurlong.org/wezterm/installation.html)
> - `git` on `PATH`: the first launch clones the plugins
> - Optional, on Windows: [PowerShell 7](https://aka.ms/powershell) (`pwsh`), the
>   default shell when it is installed. Otherwise PowerShell 5 starts
> - [Fira Code NerdFont](https://www.nerdfonts.com)
> - [Monaspace Radon](https://github.com/githubnext/monaspace/releases/latest),
>   [Monaspace Argon](https://github.com/githubnext/monaspace/releases/latest),
>   and [Monaspace Krypton](https://github.com/githubnext/monaspace/releases/latest)

1. **Backup any old config:**

    ~~~sh
    # Linux / macOS
    mv ~/.config/wezterm ~/.config/wezterm.bak
    ~~~

    ~~~powershell
    # Windows (PowerShell)
    Move-Item $env:USERPROFILE/.config/wezterm $env:USERPROFILE/.config/wezterm.bak
    ~~~

2. **Clone the repo:**

    ~~~sh
    # Linux / macOS
    git clone https://github.com/sravioli/wezterm.git ~/.config/wezterm
    ~~~

    ~~~powershell
    # Windows (PowerShell)
    git clone https://github.com/sravioli/wezterm.git "$env:USERPROFILE/.config/wezterm"
    ~~~

3. **Launch WezTerm.** The first launch clones every plugin into
   `$XDG_DATA_HOME/wezterm/jetpack` (default `~/.local/share/wezterm/jetpack`),
   at the commits in `jetpack-lock.json`. Then press `Ctrl+Space` then `?` to
   see every keybinding, grouped by mode.

> [!TIP]
>
> See the [Platform Setup](https://github.com/sravioli/wezterm/wiki/Platform-Setup)
> wiki page for WSL, SSH, and GPU configuration details.

## Features

### Responsive status bar

[mosaic.wz](https://github.com/sravioli/mosaic.wz) draws the status and tab
bars with its powerline preset. The bar fits the window: as it narrows, each
module gives up detail before the bar gives up a module. Here is the same bar at
160, 110, 80 and 55 columns:

<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/widths/light.png">
  <img alt="The status bar at four window widths" src="./assets/widths/dark.png">
</picture>

The clock drops the weekday, then the date. At 80 columns the cwd shrinks to
its icon. At 55 the hostname does too, and the clock and battery make room.
Each module tries its full form, then its shorter variants, its text alone, its
icon alone and a truncated text. It hides only when it is allowed to. The
layout keeps the combination that shows the most. In a mode, the cwd and
hostname step aside for the mode's key hints.

On the left are the leader indicator, `ZOOM` while a pane is zoomed, the
workspace, the Harbor session and the active chord mode. On the right are the
key hints for the active mode, then cwd, hostname, clock and battery.

Change the layout, position or preset with `plugins.mosaic` in an override
file (see [Customization](#customization)).

For comparison, the image below shows the same tabs at 105 columns with a
fixed right status in place of mosaic's. This config had that status before
mosaic. WezTerm gives the tabs their room first, so each new tab cuts the status
off wherever they end.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/stock/light.png">
  <img alt="Four tabs at 105 columns with a fixed right status, cut off mid-segment" src="./assets/stock/dark.png">
</picture>

### Modal modes with guided prompts

<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/mode_leader/light.png">
  <img alt="Leader hints: every leader binding while the leader is held" src="./assets/mode_leader/dark.png">
</picture>

Six modal tables provide inline key hints through
[chord.wz](https://github.com/sravioli/chord.wz). The leader key is
`<C-Space>`. Use `<leader><Space>` to search every command and key binding,
and `<leader>?` for the key help overlay, grouped by mode.

| Leader combo | Mode | Description |
|-------------|------|-------------|
| `<leader>h` | Help | Hints for the global bindings, for one key |
| `<leader>w` | Window | Pane splits, navigation, resize |
| `<leader>f` | Font | Adjust font size interactively |
| `<leader>c` | Copy | Vim-style text selection |
| `<leader>s` | Search | Pattern matching and navigation |
| `<leader>p` | [Lantern](https://github.com/sravioli/lantern.wz) | Pickers for theme, font, GPU, window, cursor, and tab styling |

Other leader bindings:

| Leader combo | Action |
|-------------|--------|
| `<leader>o` | [Harbor](https://github.com/sravioli/harbor.wz) workspace and session picker |
| `<leader>b` | Previous workspace |
| `<leader>j` | [jetpack](https://github.com/sravioli/jetpack.wz) picker: sync, update, undo, clean plugins |

While the leader is held, the bar lists every leader binding, as above. Modes
come first as mnemonics, then the other bindings with as much of their
description as fits.

<details>
<summary>See the command, Harbor and jetpack pickers</summary>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/command/light.png">
  <img alt="Command picker" src="./assets/command/dark.png">
</picture>
<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/harbor/light.png">
  <img alt="Harbor picker" src="./assets/harbor/dark.png">
</picture>
<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/jetpack/light.png">
  <img alt="jetpack picker" src="./assets/jetpack/dark.png">
</picture>

</details>

The hints paginate when they do not fit. Window mode in a 100-column window
shows page 1 of 5:

<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/responsive/light.png">
  <img alt="Window mode hints in a narrow window, page 1 of 5" src="./assets/responsive/dark.png">
</picture>

<details>
<summary>See the hints of every mode</summary>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/mode_help/light.png">
  <img alt="Help mode hints, pages 1 and 2" src="./assets/mode_help/dark.png">
</picture>
<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/mode_window/light.png">
  <img alt="Window mode hints" src="./assets/mode_window/dark.png">
</picture>
<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/mode_search/light.png">
  <img alt="Search mode hints" src="./assets/mode_search/dark.png">
</picture>
<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/mode_copy/light.png">
  <img alt="Copy mode hints" src="./assets/mode_copy/dark.png">
</picture>
<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/mode_font/light.png">
  <img alt="Font mode hints" src="./assets/mode_font/dark.png">
</picture>
<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/mode_lantern/light.png">
  <img alt="Lantern mode hints" src="./assets/mode_lantern/dark.png">
</picture>
<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/mode_harbor/light.png">
  <img alt="Harbor picker hints" src="./assets/mode_harbor/dark.png">
</picture>

</details>

### Interactive pickers

Built-in pickers wrap WezTerm's `InputSelector` through
[lantern.wz](https://github.com/sravioli/lantern.wz):

1. Colorscheme: nearly 30 themes, with a palette preview
2. Font: 18 font families
3. Font size: preset sizes
4. Font leading: line spacing presets
5. GPU: adapters from `wezterm.gui.enumerate_gpus()`
6. Window opacity: background opacity presets
7. Window padding: presets from compact to wide
8. Cursor style: steady and blinking shapes
9. Inactive pane opacity: dimming presets for unfocused panes
10. Font ligatures: standard, discretionary or none
11. Tab bar style: native, retro or powerline

Startup uses WezTerm's automatic GPU selection unless Lantern restores a
saved selection. Adapter discovery runs when the GPU picker opens, not while
loading the base config. Legacy vendor-only selections require one discovery
pass to migrate to an adapter descriptor. To keep an explicit adapter, select
it in the GPU picker or set `webgpu_preferred_adapter` in a `config` function
in `overrides/` (see `overrides/README.md`).

<details>
<summary>See picker screenshots</summary>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/picker_colorscheme/light.png">
  <img alt="Colorscheme picker" src="./assets/picker_colorscheme/dark.png">
</picture>
<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/picker_font/light.png">
  <img alt="Font picker" src="./assets/picker_font/dark.png">
</picture>
<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/picker_font_size/light.png">
  <img alt="Font size picker" src="./assets/picker_font_size/dark.png">
</picture>
<picture>
  <source media="(prefers-color-scheme: light)" srcset="./assets/picker_font_leading/light.png">
  <img alt="Font leading picker" src="./assets/picker_font_leading/dark.png">
</picture>

</details>

### Vim-style keybindings

More than 50 keybindings use Vim notation and
[chord.wz](https://github.com/sravioli/chord.wz) translates them to WezTerm's
native format. Global bindings and modal tables live in
`mappings/modes.lua`.

```lua
-- Vim syntax is automatically translated:
"<C-S-a>"     -->  { key = "a", mods = "CTRL|SHIFT" }
"<leader>w"   -->  { key = "w", mods = "LEADER" }
"<M-CR>"      -->  { key = "Enter", mods = "ALT" }
```

## Plugins

`plugins.lua` is the jetpack spec: every plugin, the release range it may
update within, and its default setup options. `jetpack-lock.json` records the
exact commit of each one, so every machine loads the same code. Update from the
jetpack picker (`<leader>j`). Its `undo` action goes back to the previous commits.

A plugin update rewrites `jetpack-lock.json`, which git tracks. If `git pull`
then refuses to overwrite it, take this repository's version:

```sh
git checkout jetpack-lock.json
git pull
```

Restart WezTerm and run **sync** in the jetpack picker.

| Plugin | Role |
|--------|------|
| [jetpack.wz](https://github.com/sravioli/jetpack.wz) | Installs, pins and updates the plugins below |
| [warp.wz](https://github.com/sravioli/warp.wz) | Shared utilities: logging, status-bar text, paths, processes |
| [warden.wz](https://github.com/sravioli/warden.wz) | Validates plugin options |
| [chord.wz](https://github.com/sravioli/chord.wz) | Vim-notation keybindings and modal tables |
| [lantern.wz](https://github.com/sravioli/lantern.wz) | Appearance pickers, persisted across restarts |
| [harbor.wz](https://github.com/sravioli/harbor.wz) | Workspaces and saved sessions |
| [mosaic.wz](https://github.com/sravioli/mosaic.wz) | Status and tab bars |
| [memo.wz](https://github.com/sravioli/memo.wz) | Cache and persisted state |
| [sigil.wz](https://github.com/sravioli/sigil.wz) | Process and file icons |
| [stargaze.wz](https://github.com/sravioli/stargaze.wz) | Stars the plugins' GitHub repos. Off by default: see [Customization](#customization) |
| [kanagawa](https://github.com/kanagawa-community/wezterm) | Default colorscheme |

## Customization

Put local changes in `overrides/*.lua`, never in tracked files, so `git pull`
stays clean. One file can change this config's switches, any plugin's options,
the plugin list itself, key bindings, and the final WezTerm config. See
[`overrides/README.md`](../overrides/README.md) for the format.

stargaze.wz is off by default, because it stars the plugins' repos from your
own GitHub account. To turn it on:

```lua
-- overrides/stargaze.lua
return { spec = { { "sravioli/stargaze.wz", enabled = true } } }
```

## Upgrading from v6

v7 replaces most in-house code with plugins. If you only cloned and pulled,
`git pull` and a restart are enough: the first launch installs the plugins.

If you changed tracked files, use the migration script. It copies the config
folder to `wezterm.v6-backup` and saves your changes as
`overrides/v6-changes.patch`. It lists them in `overrides/v6.lua`, with where
each one goes. Then it moves the checkout to v7, and it asks before it discards
anything. It does not translate the changes: port them from `overrides/v6.lua`.

```sh
git -C ~/.config/wezterm fetch origin
bash <(git -C ~/.config/wezterm show origin/main:.github/scripts/migrate-v6.sh)
```

On Windows, run it from Git Bash. Where things moved:

- Local edits to `config/`, `mappings/` or `events/` will conflict. Move
  them into an `overrides/*.lua` file: plain options in `config`, keys in
  `mappings`, plugin options in `plugins`.
- Status bar: the in-house renderer and its module definitions are gone.
  Configure [mosaic.wz](https://github.com/sravioli/mosaic.wz) through
  `plugins.mosaic` instead.
- Helpers: `utils/class/*`, `utils/fn.lua`, `utils/gpu.lua` and the
  in-house picker, icon, logger and keymapper modules are gone. Require the
  plugin instead (`require "chord.api"`, `require "sigil.api"`, ...).
- GPU: startup uses WezTerm's own adapter selection instead of ranking
  adapters. To keep a specific one, pick it with `<leader>p` or set
  `webgpu_preferred_adapter` in an override's `config` function.
- Logging: set the level with `log = { threshold = "DEBUG" }` in an
  override file. The default is `INFO`.

## Learn more

| Page | Description |
|------|-------------|
| [Keybindings](https://github.com/sravioli/wezterm/wiki/Keybindings) | All modal tables and default keymaps |
| [Architecture](https://github.com/sravioli/wezterm/wiki/Architecture) | Project structure, load order, design patterns |
| [Customization](https://github.com/sravioli/wezterm/wiki/Customization) | Override system, custom pickers, themes, keybindings |
| [Recipes](https://github.com/sravioli/wezterm/wiki/Recipes) | Practical examples and tips |
| [Troubleshooting](https://github.com/sravioli/wezterm/wiki/Troubleshooting) | FAQ and common issues |
| [Platform Setup](https://github.com/sravioli/wezterm/wiki/Platform-Setup) | Windows, Linux, macOS specifics |
| [Contributing](https://github.com/sravioli/wezterm/wiki/Contributing) | How to contribute |

## License

- Code in this repository is licensed under [GNU GPL v2.0](../LICENSE).
- Documentation and other non-code assets are licensed under [CC BY-NC 4.0](../LICENSE-DOCS).

## Thanks

- [@Wez](https://www.github.com/wez) for the awesome terminal.
- [@twilsoft](https://github.com/twilsoft) for inspiring the modal prompts with [wezmode](https://github.com/twilsoft/wezmode).
- [@KevinSilvester](https://github.com/KevinSilvester) for the GPU adapter auto picker that v6 used.

And everyone who contributed to this config:

<a href="https://github.com/sravioli/wezterm/graphs/contributors">
  <img alt="Contributors" src="https://contrib.rocks/image?repo=sravioli/wezterm">
</a>
