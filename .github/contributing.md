<!-- omit in toc -->
# Contributing to sravioli/wezterm

Thanks for taking the time to contribute.

This guide explains how to ask questions, report bugs, suggest changes, and
submit code or documentation updates. Read the section that matches the work you
want to do before you open an issue or pull request.

> If you like the project but do not have time to contribute, you can still help:
> - Star the project
> - Tweet about it
> - Refer this project in your project's readme
> - Mention the project at local meetups and tell your friends/colleagues

<!-- omit in toc -->
## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [I Have a Question](#i-have-a-question)
- [I Want To Contribute](#i-want-to-contribute)
- [Reporting Bugs](#reporting-bugs)
- [Suggesting Enhancements](#suggesting-enhancements)
- [Your First Code Contribution](#your-first-code-contribution)
- [Improving The Documentation](#improving-the-documentation)
- [Styleguides](#styleguides)
- [Commit Messages](#commit-messages)
- [Code Style](#code-style)
- [Join The Project Team](#join-the-project-team)


## Code of Conduct

The [sravioli/wezterm Code of Conduct](https://github.com/sravioli/wezterm/blob/main/.github/code_of_conduct.md)
applies to this project and to everyone who participates in it. If you
participate, we expect you to uphold this code. Please report unacceptable behavior
privately through [GitHub's security advisories](https://github.com/sravioli/wezterm/security/advisories/new).


## I Have a Question

> If you want to ask a question, we assume that you have read the available [Documentation](https://github.com/sravioli/wezterm/wiki).

Before you ask a question, search existing
[issues](https://github.com/sravioli/wezterm/issues). If an issue already
covers the topic but needs more detail, add your question there. It also helps
to check the WezTerm documentation and search results first.

If you still need help:

- Open an [Issue](https://github.com/sravioli/wezterm/issues/new).
- Provide as much context as you can about the problem.
- Provide your WezTerm version (`wezterm --version`), OS, and any relevant details about your environment.

Someone will follow up when they can.

## I Want To Contribute

> ### Legal Notice <!-- omit in toc -->
> When contributing to this project, you must agree that you have authored 100% of the content, that you have the necessary rights to the content and that the content you contribute may be provided under the project licence.

### Reporting Bugs

<!-- omit in toc -->
#### Before Submitting a Bug Report

A good bug report includes enough detail for someone else to reproduce the
problem. Before you open one:

- Make sure that you are using the latest version.
- Check whether the issue comes from an unsupported WezTerm version,
  platform-specific setup, or local override.
- Search the [bug tracker](https://github.com/sravioli/wezterm/issues?q=label%3Abug)
  for the same error.
- Search the web as well, including Stack Overflow, in case the behavior comes
  from WezTerm or the terminal environment.
- Collect information about the bug:
  - WezTerm version (`wezterm --version`)
  - OS, Platform and Version (Windows, Linux, macOS, x86, ARM)
  - Error output from WezTerm's debug overlay (`Ctrl+Shift+L`)
  - GPU information if the issue is rendering-related (`wezterm.gui.enumerate_gpus()` in the debug overlay, or the Lantern GPU picker)
  - Any relevant files in your `overrides/` directory
  - Your input and the output
  - Whether you can reproduce the issue reliably, and whether older versions
    behave the same way.

<!-- omit in toc -->
#### How Do I Submit a Good Bug Report?

> You must never report security related issues, vulnerabilities or bugs including sensitive information to the issue tracker, or elsewhere in public. Instead report them privately through [GitHub's security advisories](https://github.com/sravioli/wezterm/security/advisories/new).
<!-- You may add a PGP key to allow the messages to be sent encrypted as well. -->

We use GitHub issues to track bugs and errors. If you find a problem with the project:

- Open an [issue](https://github.com/sravioli/wezterm/issues/new).
- Explain the behavior you would expect and the actual behavior.
- Provide the *reproduction steps* that someone else can follow. Include the
  relevant config snippet or a reduced test case when possible.
- Provide the information you collected in the previous section.

After you file the issue:

- The project team will label the issue.
- A maintainer will try to reproduce it. If the issue does not include enough
  detail, it may be marked `needs-repro`.
- When the issue is reproducible, it can be marked `needs-fix`, and then a
  contributor can take it.

### Suggesting Enhancements

Use this section for new feature ideas and smaller improvements to existing
behavior.

<!-- omit in toc -->
#### Before Submitting an Enhancement

- Make sure that you are using the latest version.
- Read the [documentation](https://github.com/sravioli/wezterm/wiki) and check
  whether the behavior is already possible through configuration or overrides.
- Search existing [issues](https://github.com/sravioli/wezterm/issues). If the
  idea already exists, add context there instead of opening a duplicate.
- Make sure the idea fits the project. Narrow personal workflows may be better
  as an override or standalone plugin.

<!-- omit in toc -->
#### How Do I Submit a Good Enhancement Suggestion?

We track enhancement suggestions as [GitHub issues](https://github.com/sravioli/wezterm/issues).

- Use a clear title.
- Describe the change in concrete steps.
- Explain the current behavior, the behavior you expected, and any alternatives
  that do not work for you.
- Include screenshots or recordings when they make the request easier to
  understand.
- Explain why the change belongs in this config rather than in a personal
  override.

### Your First Code Contribution

#### Prerequisites

- [WezTerm](https://wezfurlong.org/wezterm/) installed
- [Git](https://git-scm.com/)
- [StyLua](https://github.com/JohnnyMorganz/StyLua) formatter (`cargo install stylua` or grab a binary from the [releases page](https://github.com/JohnnyMorganz/StyLua/releases))

#### Setup

1. **Fork** the repository on GitHub, through the GitHub web UI or with the [GitHub CLI](https://cli.github.com/):

   ```sh
   gh repo fork sravioli/wezterm --clone=false
   ```

2. **Backup your existing WezTerm config** (if you have one):

   Linux / macOS:
   ```sh
   cp -r ~/.config/wezterm ~/.config/wezterm.bak
   ```

   Windows (PowerShell):
   ```powershell
   Copy-Item -Recurse "$env:USERPROFILE\.config\wezterm" "$env:USERPROFILE\.config\wezterm.bak"
   ```

3. **Clone your fork** into the WezTerm config directory:

   Linux / macOS:
   ```sh
   gh repo clone <your-username>/wezterm ~/.config/wezterm
   # or without gh:
   git clone https://github.com/<your-username>/wezterm.git ~/.config/wezterm
   ```

   Windows (PowerShell):
   ```powershell
   gh repo clone <your-username>/wezterm "$env:USERPROFILE\.config\wezterm"
   # or without gh:
   git clone https://github.com/<your-username>/wezterm.git "$env:USERPROFILE\.config\wezterm"
   ```

   > [!NOTE]
   > `gh repo clone` automatically sets the `upstream` remote for you. If you used `gh`, you can skip step 4.

4. **Add the upstream remote** (only needed if you cloned with `git clone`):
   ```sh
   cd ~/.config/wezterm   # or $env:USERPROFILE\.config\wezterm on Windows
   git remote add upstream https://github.com/sravioli/wezterm.git
   ```

#### Restoring your original config

When you're done contributing and want to restore your original config, run:

Linux / macOS:
```sh
rm -rf ~/.config/wezterm && mv ~/.config/wezterm.bak ~/.config/wezterm
```

Windows (PowerShell):
```powershell
Remove-Item -Recurse -Force "$env:USERPROFILE\.config\wezterm"
Rename-Item "$env:USERPROFILE\.config\wezterm.bak" "wezterm"
```

#### Architecture overview

This is a modular WezTerm configuration written in Lua. The main pieces are:

- **`wezterm.lua`**: Entry point. Reads `overrides/`, pins plugins with jetpack, loads events (side-effect), builds the config via `Config:add()` chaining, applies the override files' `mappings` through Chord, then runs their `config` functions.
- **`config/`**: Config modules (appearance, font, GPU, tab bar, general). Each returns a table of WezTerm options.
- **`events/`**: WezTerm event handlers for command palette entries, window title and the new-tab button. mosaic.wz draws the status and tab bars. The handlers load conditionally, based on `Opts`.
- **`mappings/`**: Keybindings in Vim-style notation (`<C-S-a>`, `<leader>w`). They are split into `default.lua` (global keys) and `modes.lua` (modal key tables).
- **`opts/`**: Central configuration registry. It controls feature flags and local config-builder options. Optional features check `Opts.X.enabled` before they load. `opts/statusbar.lua` holds mosaic's default options. It is not part of `Opts`.
- **`plugins.lua`**: The jetpack spec: every plugin, its default `opts` (merged with the `plugins.<name>` overrides), `init` and `config`. jetpack runs `opts`/`init` in `jetpack.setup` and `config` in `jetpack.apply_to_config`.
- **`utils/`**: Shared utilities that remain local to this config: config builder, override loader, tab titles, and `utils/chord.lua` (chord.wz plus this config's chord helpers).
- **`overrides/`**: **User customization layer.** `utils/overrides.lua` loads every `overrides/*.lua` file, in byte order of name, before any plugin. Each file returns any of `spec`, `log`, `opts`, `plugins`, `mappings` and `config`. See `overrides/README.md`.

> [!IMPORTANT]
> Never change core files for personal tweaks. Use the `overrides/` directory
> instead. It lets you customize the config and keep upstream files unchanged.

#### Key conventions

- **Plugins load as `require "<name>.api"`.** jetpack puts each pinned clone on `package.path`, and every plugin's `plugin/init.lua` returns its `<name>.api` module, so this loads the pinned copy. Require `utils.chord` instead of `chord.api` to get this config's chord helpers too.
- **Modules return tables.** Config modules return a table of WezTerm options. Event modules register handlers as a side effect.
- **Opts-driven feature flags.** Every optional feature checks `Opts.X.enabled` before loading.
- **Vim-style key notation.** All keybindings use human-readable Vim notation (e.g. `<C-S-c>` for Ctrl+Shift+C).
- **Deep merge strategy.** `require("utils.overrides").merge(base, ...)` deep-merges into a new table. It replaces lists whole.

#### Testing changes

Run the specs with `busted` (Lua 5.4) from the repository root. They load warp.wz
from its jetpack clone, so launch WezTerm with this config once first.

Load the actual configuration with `wezterm --config-file wezterm.lua show-keys
--lua` after integration changes. Each plugin checkout documents its own test
suites and lint commands.

Normal loads return a plain config table. WezTerm still rejects values of the
wrong type, but a misspelled key is not reported as an error. The strict
`config_builder` catches it and suggests the right name. It costs about 160 ms
per load, because every assignment rebuilds the whole config. Thus it runs only
when `WEZTERM_STRICT=1` is set. Run the strict check after you edit `config/` or
a `config` function in `overrides/`:

```sh
! WEZTERM_STRICT=1 wezterm ls-fonts --text a 2>&1 >/dev/null | grep ERROR
```

WezTerm exits 0 even when the config is invalid, so the command checks for an
`ERROR` line. When it finds one, it prints the problem and fails.

WezTerm **live-reloads** the configuration whenever a file changes. To debug:

1. Press `Ctrl+Shift+L` to open the **debug overlay**. It shows logs, errors, and Lua print output.
2. Check the WezTerm error window. It opens on config parse errors.
3. Use the logger to add debug output to your modules. Raise the level with `log = { threshold = "DEBUG" }` in an override file.

### Improving The Documentation

Documentation lives on the
[GitHub wiki](https://github.com/sravioli/wezterm/wiki). Fixes, clearer
explanations, and focused examples are welcome.

When you work on documentation, keep in mind:

- **Documentation license.** All documentation is licensed under [CC BY-NC 4.0](../LICENSE-DOCS).
- **LuaCATS annotations.** All Lua files use [LuaCATS annotations](https://luals.github.io/wiki/annotations/) (`---@class`, `---@param`, `---@return`, `---@module`, etc.). Please keep these annotations current when you change code.
- **Changelog.** [Cocogitto](https://docs.cocogitto.io/) generates `CHANGELOG.md` from commit messages. Do not edit it manually.

## Styleguides
### Commit Messages

This project uses [Conventional Commits](https://www.conventionalcommits.org/) enforced by [Cocogitto](https://docs.cocogitto.io/). The full configuration is in [`cog.toml`](../cog.toml).

#### Format

```
type(scope): description
```

Examples:
```
feat(lantern): add Gruvbox colorscheme
fix(statusbar): correct padding calculation on resize
docs(readme): update installation instructions
refactor(chord): simplify modifier parsing
```

#### Commit types

| Type       | Description                          | Changelog section |
| ---------- | ------------------------------------ | ----------------- |
| `feat`     | A new feature                        | Features          |
| `fix`      | A bug fix                            | Bug Fixes         |
| `refactor` | Code change (no new feature/fix)     | Refactoring       |
| `docs`     | Documentation only                   | Documentation     |
| `style`    | Formatting, missing semicolons, etc. | Style             |
| `test`     | Adding or fixing tests               | Tests             |
| `perf`     | Performance improvement              | Performance       |
| `ci`       | CI configuration                     | Continuous Integration |
| `build`    | Build system or dependencies         | Build             |
| `chore`    | Miscellaneous tasks                  | *(omitted)*       |
| `hotfix`   | Urgent fix                           | Hotfixes          |

#### Scopes

Scopes are freeform but should match a directory or feature area: `config`, `events`, `mappings`, `opts`, `overrides`, `statusbar`, `utils`, or a plugin name (`chord`, `lantern`, `mosaic`, ...).

#### Additional rules

- **Versioning:** bare SemVer tags without prefix (e.g. `6.3.4`, not `v6.3.4`).
- **Merge commits** are ignored
- **Only `main`** can be version-bumped.

### Code Style

Format Lua code with [StyLua](https://github.com/JohnnyMorganz/StyLua). Its configuration is in [`.stylua.toml`](../.stylua.toml). **Run `stylua .` before you commit.**

Main settings:

| Setting            | Value              | Notes |
| ------------------ | ------------------ | ----- |
| Indent             | 2 spaces           |       |
| Column width       | 90                 | Soft wrap guide |
| Line endings       | Unix (LF)          | Even on Windows |
| Quote style        | `AutoPreferDouble`  | Prefers `"`, falls back to `'` when fewer escapes |
| Call parentheses   | `None`             | Omit parens on single string/table arg calls (e.g. `require "foo"`) |
| Require sorting    | Enabled            | StyLua sorts consecutive `require` blocks automatically |

Additional guidelines:

- Use [LuaCATS annotations](https://luals.github.io/wiki/annotations/) for all public functions, classes, and module-level types.
- Use `selene` inline annotations sparingly where needed: `-- selene: allow(unused_variable)`.
- Keep modules focused: one responsibility per file.

## Join The Project Team

To become a maintainer, make consistent, quality contributions. If you'd like to discuss a larger role, open an issue or contact the project team directly.

<!-- omit in toc -->
## Attribution
[**contributing-gen**](https://github.com/bttger/contributing-gen) generated the first version of this guide. The sravioli/wezterm project then adapted it.
