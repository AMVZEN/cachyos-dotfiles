# Complete Keybinds Reference

> `Mod` = Super / Windows key.

---

## 1. Session & System Controls (Niri)

| Shortcut | Action |
|---|---|
| `Mod + Tab` | Toggle workspace overview |
| `Mod + Q` | Close focused window |
| `Mod + Shift + Q` | Quit Niri session |
| `Mod + Shift + R` | Hot-reload Niri config (`niri msg action load-config-file`) |
| `Mod + L` | Lock screen (works while locked) |
| `Mod + /` (`Mod+Slash`) | Show interactive hotkey overlay |
| `Alt + Tab` / `Alt + Shift + Tab` | Cycle recent windows on current output |
| `Alt + \`` / `Alt + Shift + \`` | Cycle recent windows of the same app (`app-id`) |

---

## 2. App Launchers, Noctalia Shell & Custom Tools

| Shortcut | Action |
|---|---|
| `Mod + Return` | Open Kitty terminal (`fish` shell) |
| `Mod + E` | Open Nautilus file manager |
| `Mod + R` | Toggle Noctalia app launcher |
| `Mod + X` | Toggle power / session menu |
| `Mod + I` | Toggle Noctalia system settings panel |
| `Mod + V` | Toggle clipboard history panel |
| `Mod + W` | Open M3E wallpaper picker (static & live wallpapers) |
| `Mod + Ctrl + W` | Switch to a random wallpaper immediately |
| `Mod + N` | Toggle Eye-Care mode (warmer color temp + disables blur/transparency) |
| `Mod + \`` (`Mod+Grave`) | Toggle Kitty scratchpad terminal |
| `Mod + A` or `Mod + MouseForward` | Open Orbit Launcher M3E radial menu |
| `Alt + E` | Orbit Translate (translates highlighted PRIMARY selection below pointer) |

---

## 3. Window Focus & Movement

| Shortcut | Action |
|---|---|
| `Mod + Left / Right` | Smart focus column or cross to adjacent monitor |
| `Mod + Up / Down` | Smart focus window or cross to adjacent workspace |
| `Mod + Z` / `Mod + C` | Focus column left / right |
| `Mod + D` / `Mod + U` | Focus workspace down / up |
| `Mod + Ctrl + Arrows` | Smart move column/window across monitors & workspaces |
| `Mod + Shift + Arrows` | Precision move column/window within current workspace |
| `Mod + Shift + Ctrl + Arrows` | Move column directly to adjacent monitor |

---

## 4. Layout & Sizing

| Shortcut | Action |
|---|---|
| `Mod + T` | Toggle floating / tiling state |
| `Mod + Shift + T` | Switch focus between floating and tiled windows |
| `Mod + G` | Toggle tabbed column display |
| `Mod + F` | Maximize column width |
| `Mod + Shift + F` | Fullscreen focused window |
| `Mod + Space` | Cycle preset column widths |
| `Mod + -` / `Mod + =` | Shrink / grow column width by 5% |
| `Mod + Shift + =` | Reset window height |
| `Mod + ,` (`Mod+Comma`) | Consume adjacent window into current column |
| `Mod + .` (`Mod+Period`) | Expel focused window out of current column |

---

## 5. Workspaces (1–9)

| Shortcut | Action |
|---|---|
| `Mod + 1..9` | Switch to workspace 1–9 |
| `Mod + Shift + 1..9` | Move focused column to workspace 1–9 |

---

## 6. Mouse & Scroll Wheel

| Shortcut | Action |
|---|---|
| `Mod + Wheel Up / Down` | Switch workspace up / down (150ms cooldown) |
| `Mod + Ctrl + Wheel Up / Down` | Move focused column up / down a workspace |
| `Mod + Wheel Left / Right` | Focus column left / right |
| `Mod + Shift + Wheel Up / Down` | Focus column left / right |
| `Mod + Ctrl + Wheel Left / Right` | Move column left / right |
| `Mod + Ctrl + Shift + Wheel Up / Down` | Move column left / right |

---

## 7. Audio & Brightness

| Shortcut | Action |
|---|---|
| `XF86AudioRaiseVolume` | Volume +5% (`wpctl`, works while locked) |
| `XF86AudioLowerVolume` | Volume -5% (`wpctl`, works while locked) |
| `XF86AudioMute` | Toggle mute (`wpctl`, works while locked) |
| `XF86MonBrightnessUp / Down` | Adjust brightness via `niri-brightness.sh` (Noctalia OSD / `ddcutil`) |

---

## 8. Screenshots

Saved to `~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png`.

| Shortcut | Action |
|---|---|
| `Mod + Shift + S` or `Print` | Interactive region screenshot |
| `Ctrl + Print` | Fullscreen screenshot |
| `Alt + Print` | Active window screenshot |

---

## 9. Kitty Terminal Shortcuts (Windows-Style)

Defined in `dotfiles/.config/kitty/kitty.conf`:

| Shortcut | Action |
|---|---|
| `Ctrl + C` | Copy selection if text is selected; otherwise send SIGINT (`^C`) |
| `Ctrl + V` or `Right-Click` | Paste from clipboard |
| `Ctrl + Backspace` / `Ctrl + Delete` | Delete previous / next word |
| `Ctrl + A` | Copy entire scrollback buffer to Wayland clipboard (`wl-copy`) |
| `Ctrl + =` / `Ctrl + -` / `Ctrl + 0` | Increase / decrease / reset font size |
| `Ctrl + Scroll` | Zoom font size up / down |
