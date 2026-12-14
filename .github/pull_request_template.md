### Summary

Describe the change and the user-facing WezTerm behavior it affects.

### Type of Change

- [ ] Configuration change
- [ ] Bug fix
- [ ] Plugin migration or integration
- [ ] Documentation only

### Motivation

Explain why this change is needed and why it belongs in the main config repo
(and not in a standalone plugin).

### Areas Changed

- [ ] `wezterm.lua`
- [ ] `config/`
- [ ] `events/`
- [ ] `mappings/`
- [ ] `opts/`
- [ ] `overrides/`
- [ ] `utils/`
- [ ] `plugins.lua`
- [ ] Documentation (README, wiki, AGENTS.md, inline annotations)
- [ ] Other:

### Details

Describe how the config behaves after this change: startup, reload, default
values, keybindings, platform-specific handling and failure cases.

For a **bug fix**, also give the smallest setup that reproduces the issue, the
root cause and why the fix works.

For a **plugin migration**, also describe what moved, what stayed in the main
config and the compatibility path for existing usage.

```lua
-- relevant config, mapping, event or plugin setup (before / after, if helpful)
```

### Validation

- [ ] Reloaded config in an existing WezTerm window.
- [ ] Restarted WezTerm from a clean launch.
- [ ] Verified relevant keybindings, events, status/tab rendering or plugin state.
- [ ] Verified platform-specific behavior where applicable.
- [ ] Ran focused lint/tests where available.
- [ ] Checked links, paths and examples against the implementation (docs).
- [ ] Not applicable:

### Compatibility

- [ ] Non-breaking
- [ ] Potentially breaking
- [ ] Breaking

If this is potentially breaking or breaking, explain the migration path.

### Checklist

- [ ] The change is scoped to what this pull request describes.
- [ ] Plugin source changes are not mixed into this pull request.
- [ ] Plugins are listed and set up in `plugins.lua`; consumer files do not call
      `wezterm.plugin.require()` directly.
- [ ] Public config options, keybindings and examples are documented.
- [ ] The changelog was not edited manually.
- [ ] Unrelated dirty files were not committed.
