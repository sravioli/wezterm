#!/usr/bin/env bash
# Screenshot this config's features, dark (kanagawa-wave) and light
# (kanagawa-lotus): .github/assets/<scene>/{dark,light}.png. Each shot runs the
# real wezterm.lua through .github/scripts/screenshot/, whose override keeps
# your overrides/, saved picks, projects and sessions out of the picture.
#
# Needs KDE Plasma (spectacle), ImageMagick (magick), Neovim and wezterm;
# oxipng is used when installed. Run it from a session you leave alone: each
# shot opens a window that must keep the focus until it is captured.
#
#   .github/scripts/screenshots.sh                       # every scene
#   .github/scripts/screenshots.sh mode_window harbor    # only these
#
# Scenes: showcase stock widths responsive mode_leader mode_help mode_window
# mode_font mode_copy mode_search mode_lantern mode_harbor command harbor jetpack
# picker_colorscheme picker_font picker_font_size picker_font_leading
#
# Status bar scenes (stock, widths, responsive, mode_*) are taken like mosaic.wz takes its
# presets: an undecorated window of the bar plus one row, captured at its real
# pixel size and cropped to the bar. They keep the config's own font size.
#
# Neovim runs with your own config, themed through $KANAGAWA_THEME (wave for the
# dark shots, lotus for the light ones): kanagawa is recompiled before each
# batch, and once more at the end for your normal setup. $NVIM_SCREENSHOT tells
# your Neovim config to leave out its notifications, LSP progress and lenses.
#
# The mode bars span the whole screen, for room for the hints. They show the
# first page of hints; mode_help also shows its second page, stacked below, to
# show the paging. mode_leader holds Ctrl+Space through a virtual keyboard (python-evdev
# and write access to /dev/uinput): no WezTerm action turns the leader on.
# responsive stays narrow to show the hints paging. widths is the normal bar at
# several widths, stacked: each module drops to a shorter form as the window
# narrows. stock is the same tabs at 105 columns with a fixed right status in
# place of mosaic's, and four tabs: the tabs keep their room and the status is
# cut off wherever they end.
#
# Settings (environment): SHOT_COLS (120; 140 for the mode bars before they
# widen to the screen, 100 for responsive), SHOT_ROWS (36), SHOT_DELAY (seconds to
# wait for the window, default 6).
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
delay=${SHOT_DELAY:-6}
all=(showcase stock widths responsive mode_leader mode_help mode_window mode_font mode_copy
  mode_search mode_lantern mode_harbor command harbor jetpack picker_colorscheme picker_font
  picker_font_size picker_font_leading)
scenes=("${@:-${all[@]}}")

for tool in wezterm spectacle magick nvim; do
  command -v "$tool" >/dev/null || { echo "missing: $tool" >&2; exit 1; }
done

export SHOT_REPO="$repo"
SHOT_TMP=$(mktemp -d)
export SHOT_TMP
kanagawa_compile() { # [theme]; none: unset, as your normal session runs
  if [ -n "${1:-}" ]; then
    KANAGAWA_THEME=$1 nvim --headless +KanagawaCompile +qa >/dev/null 2>&1
  else
    env -u KANAGAWA_THEME nvim --headless +KanagawaCompile +qa >/dev/null 2>&1
  fi || echo "kanagawa: compile failed${1:+ for $1}" >&2
}
# Leave Neovim's compiled colorscheme as your normal session builds it.
# Demo projects for harbor in ~/projects, which harbor shows as such, when that
# folder is free; else in the temporary folder, with its long path in the shot.
# A dangling ~/projects symlink is not free either. On exit only the demo
# folders go, so anything else created in ~/projects meanwhile stays.
SHOT_PROJECTS=$SHOT_TMP/projects
[ -e "$HOME/projects" ] || [ -L "$HOME/projects" ] || SHOT_PROJECTS=$HOME/projects
export SHOT_PROJECTS
cleanup() {
  rm -rf "$SHOT_TMP"
  if [ "$SHOT_PROJECTS" = "$HOME/projects" ]; then
    rm -rf "$SHOT_PROJECTS"/{api,website,dotfiles}
    rmdir "$SHOT_PROJECTS" 2>/dev/null || true
  fi
  kanagawa_compile
}
trap cleanup EXIT
mkdir -p "$SHOT_TMP"/sessions "$SHOT_PROJECTS"/{api,website,dotfiles}/.git

press_leader() { # Ctrl+Space from a virtual keyboard, to the focused window
  python3 -I - <<'PY'
import time
from evdev import UInput, ecodes as e
ui = UInput({e.EV_KEY: [e.KEY_LEFTCTRL, e.KEY_SPACE]}, name="screenshots-leader")
time.sleep(1)  # let the compositor pick the new device up
for code, value in ((e.KEY_LEFTCTRL, 1), (e.KEY_SPACE, 1), (e.KEY_SPACE, 0), (e.KEY_LEFTCTRL, 0)):
    ui.write(e.EV_KEY, code, value)
    ui.syn()
    time.sleep(0.05)
time.sleep(0.5)
ui.close()
PY
  sleep 1 # the bar redraws with the leader hints
}

focused() { # scene: whether the shot's window has the focus
  # The shot runs on XWayland, where KWin reports the active X window (0x0
  # while a Wayland window has the focus). Without xprop, trust the capture.
  command -v xprop >/dev/null || return 0
  local id
  id=$(xprop -root _NET_ACTIVE_WINDOW 2>/dev/null | awk '{print $NF}')
  [ -n "$id" ] && [ "$id" != "0x0" ] &&
    grep -qF "\"wezterm: $1\"" <<<"$(xprop -id "$id" WM_NAME 2>/dev/null)"
}

shoot() { # scene kanagawa-scheme file-name
  local dir="$repo/.github/assets/$1" cols=${SHOT_COLS:-} bar='' tmp w h ok=''
  case "$1" in
    stock) cols=${cols:-105} bar=1 ;;
    responsive) cols=${cols:-100} bar=1 ;;
    widths) bar=1 ;;
    mode_*) cols=${cols:-140} bar=1 ;;
  esac
  mkdir -p "$dir"
  tmp=$(mktemp --suffix=.png)
  for attempt in 1 2 3; do
    SHOT_SCENE=$1 SHOT_KANAGAWA=$2 KANAGAWA_THEME=$2 SHOT_COLS=$cols \
      wezterm --config-file "$repo/.github/scripts/screenshot/wezterm.lua" start --always-new-process &
    local pid=$!
    sleep "$delay"
    [ "$1" != mode_leader ] || press_leader
    # KDE may refuse the focus to the new window: never capture another one.
    : >"$tmp"
    if focused "$1"; then
      spectacle --activewindow --background --nonotify --output "$tmp"
    fi
    kill "$pid" 2>/dev/null || true
    wait "$pid" 2>/dev/null || true
    if [ -s "$tmp" ]; then
      [ -n "$bar" ] || { ok=1; break; }
      # A bar window is the bar plus one row: a wide strip.
      read -r w h <<<"$(magick identify -format '%w %h' "$tmp")"
      if [ $((h * 8)) -lt "$w" ]; then
        ok=1
        break
      fi
    fi
    echo "$1/$3: wrong window captured (attempt $attempt), retrying" >&2
  done
  if [ -z "$ok" ]; then
    rm -f "$tmp"
    echo "$1/$3: never got the focus; click away and rerun" >&2
    exit 1
  fi
  if [ -n "$bar" ]; then
    # The bar sits at the bottom of the window: keep the bottom half.
    magick "$tmp" -gravity South -crop 100%x50%+0+0 +repage "$dir/$3.png"
    rm -f "$tmp"
  else
    mv "$tmp" "$dir/$3.png"
  fi
  if command -v oxipng >/dev/null; then oxipng -q -o4 --strip all "$dir/$3.png"; fi
  echo "$dir/$3.png"
}

shoot_widths() { # kanagawa-scheme file-name: the normal bar at several widths
  local dir="$repo/.github/assets/widths" parts=() c
  for c in 160 110 80 55; do
    SHOT_COLS=$c shoot widths "$1" "$2-$c" >/dev/null
    parts+=("$dir/$2-$c.png")
  done
  # Left-aligned, transparent where a strip is shorter, a gap between strips.
  magick "${parts[@]}" -bordercolor none -border 0x8 -background none -gravity West \
    -append "$dir/$2.png"
  rm -f "${parts[@]}"
  if command -v oxipng >/dev/null; then oxipng -q -o4 --strip all "$dir/$2.png"; fi
  echo "$dir/$2.png"
}

shoot_pages() { # scene kanagawa-scheme file-name: hint pages 1 and 2, stacked
  local dir="$repo/.github/assets/$1" parts=() p
  for p in 1 2; do
    SHOT_PAGE=$p shoot "$1" "$2" "$3-$p" >/dev/null
    parts+=("$dir/$3-$p.png")
  done
  magick "${parts[@]}" -bordercolor none -border 0x8 -background none -gravity West \
    -append "$dir/$3.png"
  rm -f "${parts[@]}"
  if command -v oxipng >/dev/null; then oxipng -q -o4 --strip all "$dir/$3.png"; fi
  echo "$dir/$3.png"
}

# One theme at a time, so kanagawa is compiled once per theme.
for pair in wave:dark lotus:light; do
  kanagawa_compile "${pair%%:*}"
  for scene in "${scenes[@]}"; do
    if [ "$scene" = widths ]; then
      shoot_widths "${pair%%:*}" "${pair##*:}"
    elif [ "$scene" = mode_help ]; then
      shoot_pages "$scene" "${pair%%:*}" "${pair##*:}"
    else
      shoot "$scene" "${pair%%:*}" "${pair##*:}"
    fi
  done
done
