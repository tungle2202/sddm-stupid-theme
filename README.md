# sddm-stupid-theme

A minimal SDDM theme inspired by SDDM's fallback 50/50 split layout.

![Preview](./demo/sddm_stupid_theme.png)

## Requirements

- **SDDM** with Qt 6 support (`sddm-greeter-qt6`)
- **Qt 6 modules**:
  - `QtQuick`
  - `Qt5Compat.GraphicalEffects` (`qt6-5compat` on Arch Linux)
  - `SddmComponents 2.0`
- Optional fonts (falls back to system sans-serif if unavailable): `Oxygen`, `Inter`

## Installation

Clone or download this repository, then run:

```bash
chmod +x install.sh
sudo ./install.sh
```

This will:
1. Copy the theme files to `/usr/share/sddm/themes/sddm-stupid-theme`
2. Set `[Theme]\nCurrent=sddm-stupid-theme` in `/etc/sddm.conf.d/zz-sddm-stupid-theme.conf`

Changes take effect on your next logout or reboot.

### Script Options

- **Copy theme files only** (keep your existing SDDM config untouched):
  ```bash
  sudo ./install.sh --copy-only
  ```
- **Uninstall**:
  ```bash
  sudo ./install.sh --uninstall
  ```

## Preview

Test the theme safely without restarting SDDM:

```bash
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/sddm-stupid-theme
```

Or preview directly from the repository folder before installing:

```bash
sddm-greeter-qt6 --test-mode --theme .
```

## Configuration (`theme.conf`)

| Key | Default | Description |
| --- | --- | --- |
| `background` | `assets/background.png` | Path to wallpaper image |
| `displayFont` | `Oxygen` | Font family for clock and date |
| `uiFont` | `Inter` | Font family for controls and buttons |
| `clockFormat` | `HH:mm` | Qt time format string |
| `dateFormat` | `dddd, MMM d` | Qt date format string |
| `panelBlurRadius` | `36` | Blur radius for the right glass panel |
| `showPowerButtons` | `true` | Show (`true`) or hide (`false`) Reboot / Power Off buttons |

## Keyboard Navigation

- `Tab` / `Shift+Tab`: Move focus between Session, Username, Password, Reboot, and Power Off
- `Left` / `Right`: Cycle Session or Username when focused
- `Enter` / `Return`: Log in (or trigger focused power button)
