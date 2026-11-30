# sravioli/wezterm

![Configuration showcase](./imgs/showcase.png)

A modular [WezTerm](https://wezfurlong.org/wezterm/) configuration written in
Lua and built from small plugins: a responsive status bar, Vim-style modal
keybindings, interactive pickers, and an override system for local changes.
[jetpack.wz](https://github.com/sravioli/jetpack.wz) installs the plugins and
pins each one to a release.

## Installation

> [!NOTE]
>
> **Requirements:**
>
> - [WezTerm **nightly**](https://wezfurlong.org/wezterm/installation.html)
> - `git` on `PATH`: the first launch clones the plugins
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
   at the commits in `jetpack-lock.json`. Then press `Ctrl+Space` then `h` to
   enter **Help Mode** and see every keybinding at a glance.

> [!TIP]
>
> See the [Platform Setup](https://github.com/sravioli/wezterm/wiki/Platform-Setup)
> wiki page for WSL, SSH, and GPU configuration details.

## Features

### Responsive status bar

[mosaic.wz](https://github.com/sravioli/mosaic.wz) draws the status and tab
bars with its powerline preset. The bar adapts to the window width: each module
has shorter forms, down to icon-only, and the layout keeps the one that shows
the most.

- **Left:** leader indicator, `ZOOM` while a pane is zoomed, workspace,
  Harbor session, and the active chord mode.
- **Right:** key hints for the active mode, then cwd, hostname, clock and
  battery.

Change the layout, position or preset with `plugins.mosaic` in an override
file (see [Customization](#customization)).

> [!NOTE]
>
> Compare to the stock WezTerm status bar:
>
> ![Stock status bar](./imgs/showcase-stock-statusbar.png)

### Modal modes with guided prompts

![Help mode](./imgs/showcase-mode-help.png)

Six modal tables provide inline key hints through
[chord.wz](https://github.com/sravioli/chord.wz). The leader key is
`<C-Space>`. Use `<leader><Space>` for the command picker and `<leader>?` for
the searchable key help overlay.

| Leader combo | Mode | Description |
|-------------|------|-------------|
| `<leader>h` | Help | Reference overlay of all bindings |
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

Prompts are responsive - they paginate when the terminal is narrow.

<details>
<summary>See all mode screenshots</summary>

![Window mode](./imgs/showcase-mode-window.png)
![Search mode](./imgs/showcase-mode-search.png)
![Copy mode](./imgs/showcase-mode-copy.png)
![Font mode](./imgs/showcase-mode-font.png)
![Pick mode](./imgs/showcase-mode-pick.png)
![Responsive prompts](./imgs/showcase-modal-responsiveness.png)

</details>

### Interactive pickers

Built-in pickers wrap WezTerm's `InputSelector` through
[lantern.wz](https://github.com/sravioli/lantern.wz):

1. **Colorscheme** - nearly 30 themes with inline palette preview
2. **Font** - 19 NerdFont families
3. **Font size** - Preset sizes
4. **Font leading** - Line spacing presets
5. **GPU** - Adapter selection from `wezterm.gui.enumerate_gpus()`
6. **Window opacity** - Background opacity presets
7. **Window padding** - Compact through wide padding presets
8. **Cursor style** - Steady and blinking cursor shapes
9. **Inactive pane opacity** - Inactive pane dimming presets
10. **Font ligatures** - Standard, discretionary, or disabled ligatures
11. **Tab bar style** - Native, retro, or powerline tab styling

Startup uses WezTerm's automatic GPU selection unless Lantern restores a
saved selection. Adapter discovery runs when the GPU picker opens, not while
loading the base config. Legacy vendor-only selections require one discovery
pass to migrate to an adapter descriptor.
To keep an explicit adapter, select it in the GPU picker or set
`webgpu_preferred_adapter` in a `config` function in `overrides/` (see
`overrides/README.md`).

<details>
<summary>See picker screenshots</summary>

![Colorscheme picker](./imgs/showcase-picker-colorscheme.png)
![Font picker](./imgs/showcase-picker-font.png)
![Font size picker](./imgs/showcase-picker-font-size.png)
![Font leading picker](./imgs/showcase-picker-font-leading.png)

</details>

### Vim-style keybindings

More than 50 keybindings use Vim notation and
[chord.wz](https://github.com/sravioli/chord.wz) translates them to WezTerm's
native format.
Global bindings live in `mappings/default.lua`; modal tables live in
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
jetpack picker (`<leader>j`); `undo` there goes back to the previous commits.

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
| [stargaze.wz](https://github.com/sravioli/stargaze.wz) | Stars the plugins' GitHub repos |
| [kanagawa](https://github.com/kanagawa-community/wezterm) | Default colorscheme |

## Customization

Put local changes in `overrides/*.lua`, never in tracked files, so `git pull`
stays clean. One file can change this config's switches, any plugin's options,
the plugin list itself, key bindings, and the final WezTerm config. See
[`overrides/README.md`](../overrides/README.md) for the format.

## Upgrading from v6

v7 replaces most in-house code with plugins. If you only cloned and pulled,
`git pull` and a restart are enough: the first launch installs the plugins.
If you changed tracked files:

- **Local edits** to `config/`, `mappings/` or `events/` will conflict. Move
  them into an `overrides/*.lua` file: plain options in `config`, keys in
  `mappings`, plugin options in `plugins`.
- **Status bar:** the in-house renderer and its module definitions are gone.
  Configure [mosaic.wz](https://github.com/sravioli/mosaic.wz) through
  `plugins.mosaic` instead.
- **Helpers:** `utils/class/*`, `utils/fn.lua`, `utils/gpu.lua` and the
  in-house picker, icon, logger and keymapper modules are gone. Require the
  plugin instead (`require "chord.api"`, `require "sigil.api"`, ...).
- **GPU:** startup uses WezTerm's own adapter selection instead of ranking
  adapters. To keep a specific one, pick it with `<leader>p` or set
  `webgpu_preferred_adapter` in an override's `config` function.
- **Logging:** set the level with `log = { threshold = "DEBUG" }` in an
  override file. The default is `INFO`.

## Learn more

| Page | Description |
|------|-------------|
| **[Keybindings](https://github.com/sravioli/wezterm/wiki/Keybindings)** | All modal tables and default keymaps |
| **[Architecture](https://github.com/sravioli/wezterm/wiki/Architecture)** | Project structure, load order, design patterns |
| **[Customization](https://github.com/sravioli/wezterm/wiki/Customization)** | Override system, custom pickers, themes, keybindings |
| **[Recipes](https://github.com/sravioli/wezterm/wiki/Recipes)** | Practical examples and tips |
| **[Troubleshooting](https://github.com/sravioli/wezterm/wiki/Troubleshooting)** | FAQ and common issues |
| **[Platform Setup](https://github.com/sravioli/wezterm/wiki/Platform-Setup)** | Windows, Linux, macOS specifics |
| **[Contributing](https://github.com/sravioli/wezterm/wiki/Contributing)** | How to contribute |

## License

- **Code** in this repository is licensed under [GNU GPL v2.0](../LICENSE).
- **Documentation and other non-code assets** are licensed under [CC BY-NC 4.0](../LICENSE-DOCS).

## Thanks

- [@Wez](https://www.github.com/wez) for the awesome terminal.
- [@aperezdc](https://github.com/aperezdc/) for [lua-wcwidth](https://github.com/aperezdc/lua-wcwidth).
- [@KevinSilvester](https://github.com/KevinSilvester) for the GPU adapter auto picker.
- [@twilsoft](https://github.com/twilsoft) for inspiring the modal prompts with [wezmode](https://github.com/twilsoft/wezmode).
- [@akthe-at](https://github.com/akthe-at) for contributions to the project.
