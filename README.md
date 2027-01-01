# Nothing OS Inspired Theme

> [!IMPORTANT]
> **Work in Progress** — This community theme targets KDE Plasma 6 on Wayland, with Bazzite 45 as its primary environment. Plasma updates can affect the panel integration. Back up your desktop settings before trying the full layout.

Nothing Glass combines a floating panel, a compact launcher and monochrome icons with translucent surfaces that let your wallpaper show through. You can install the files for manual setup or apply the desktop layout in one step.

[Install](#install) · [Update](#update) · [Customize](#customize) · [Wallpapers](#wallpapers) · [Recovery](#recovery)

![Desktop concept showing the glass panel, launcher and Dolphin](docs/lucent-desktop.webp)

*Design preview. Your wallpaper, scaling, Plasma version and Qt style affect the result.*

## How the desktop works

**Nothing Start** opens with search ready to type. Switch between Favorites and All Programs, right-click an app to manage favorites, or use the session controls to sleep, restart or shut down. The default grid fits twelve apps in four columns with 40 px icons.

**Nothing Glass** keeps the app symbol white and changes the circular background over 170 ms. There are no indicator dots or permanent outlines.

| Panel state | Background |
| --- | --- |
| Pinned and closed | Dark |
| Running or minimized | Frosted white |
| Active window | Translucent blue |
| Pointer over an icon | Soft blue glow |

The effect requires Nothing Start and Plasma’s Icons-only Task Manager on the same panel. It relies on Plasma’s internal QML layout. The blue highlight is independent of the KDE accent.

**Desktop widgets** are available from Plasma’s Add Widgets menu.

- **Nothing Controls** provides panel shortcuts for connectivity, sound, notifications, brightness, media and power. On the desktop it offers a focus timer with 5, 15, 25 and 45 minute presets and shortcuts to System Settings. Restarting Plasma resets the timer.
- **Nothing Monitor** shows CPU, GPU, RAM, VRAM and network activity with blue dots. Available readings depend on the sensors Plasma exposes.
- **Nothing Dot Clock** switches between the clock and calendar.

## Install

Open a terminal in your Plasma session. Run the installer as your regular user without `sudo`. You need Git, Bash and Python 3. Check the dependency report before applying changes.

```bash
git clone https://github.com/lucorien/nothing-os-inspired-theme.git nothing-theme-latest
cd nothing-theme-latest
bash install.sh --check
bash install.sh --dry-run
```

Choose **one** installation mode. The dry run lists destinations and checks for file conflicts.

| Command | What changes |
| --- | --- |
| `bash install.sh` | Apply icons and glass, arrange the bottom panel and keep your wallpaper. |
| `bash install.sh --preview` | Apply the same layout with the Midnight wallpaper. |
| `bash install.sh --install` | Copy the files for manual setup in System Settings. |
| `bash install.sh --apply` | Select the global theme and Orbit at 3440 × 1440. |
| `bash install.sh --apply-16x9` | Select the global theme and Orbit at 2560 × 1440. |

The automatic layout expects one unlocked bottom panel. It reuses pinned apps and arranges the launcher, tasks, spacer, Controls, system tray and clock on a centered floating panel. If you have a custom layout, use `--install` and add widgets manually.

Sign out and back in. If the launcher still opens Kickoff, right-click it and choose **Show Alternatives → Nothing Start**.

## Update

From your existing clone, refresh the installed files and glass settings while keeping your panel layout and wallpaper.

```bash
git pull --ff-only && bash install.sh --glass
```

To refresh local app and game icons too, run `bash install.sh --fix && bash install.sh --glass` after pulling. Sign out and back in to reload the widgets. If the installer reports a conflict, follow [Recovery](#recovery).

## Customize

Run `bash install.sh --settings` to open Nothing Settings with KDialog. You can also adjust each value from the terminal.

```bash
bash install.sh --settings panel 42
bash install.sh --settings popup 45
bash install.sh --settings dolphin 36
bash install.sh --settings blur 8
bash install.sh --glass
```

Panel and popup values range from 0 to 75, Dolphin from 0 to 65, and global KWin blur from 1 to 15. Use `--settings undo` to undo an appearance change or `--settings reset` to restore defaults.

### Dolphin and System Settings

Dolphin has a dedicated Kvantum profile. The active tab uses a thin accent underline, while Places and toolbar buttons use translucent highlights. The profile follows the KDE accent and retains the configured Dolphin opacity. Close all Dolphin windows and reopen after applying `--glass`.

The shared Lucent profile covers System Settings unless it already has a custom Kvantum assignment. The sidebar uses 42 monochrome icon names, with Breeze fallback for other modules. For a graphite palette across Qt Quick pages, select Nothing Ice in KDE Colors and set your preferred accent. Restart System Settings after updating.

Install Qt 6 Kvantum on the host for translucent Dolphin backgrounds with opaque text. Use `bash install.sh --frost` to require Kvantum. With Kvantum, Nothing Glass sets normal System Settings windows to 84% opacity, including text and icons, so the wallpaper remains visible through Qt Quick pages. Dolphin keeps its own Kvantum transparency. Without Kvantum, `--glass` can apply 78% opacity to entire Dolphin and System Settings windows, including text. Reopen the windows after changing styles.

- Use `--previous-glass` to restore a saved older Dolphin assignment if available.
- Use `--settings frameless` to remove KWin frame margins and the Breeze outline while keeping title bar controls. Reverse it with `--settings restore-borders`.
- Use `--login` to prepare a static Signal background and open the native login settings. Select the background there. Applying it may require administrator authorization. Glass disables the Plasma session splash. The system boot screen is unchanged.

### Colors and icons

Choose Nothing Red or Nothing Ice in KDE Colors, or select a custom or wallpaper-based accent. Reapply `--glass` to refresh generated styles. In **Nothing Start → Appearance**, enable **Match icon backgrounds to the KDE accent** to tint launcher backgrounds. Switch the launcher symbol with `--start-classic` or `--start-dots`.

**Nothing Mono** includes 135 application symbols covering 354 names, including [36 Flathub apps](share/icons/NothingMono/flathub.json). Click the gallery for a larger view.

[![Nothing Mono icon gallery](docs/mono.svg)](docs/mono.svg)

### Game artwork

`--fix` converts locally installed game artwork to grayscale. The optional Rust helper scans Steam icon names and renders PNG, JPEG and ICO files. It runs only during icon setup. ImageMagick remains the fallback if the helper is missing, outdated or cannot decode an image.

With a current stable Rust toolchain, Cargo and a linker, run these commands from the repository root. The first build downloads the locked dependencies from crates.io. Rebuild after updates to the Rust source or its dependencies.

```bash
bash install.sh --build-rust && bash install.sh --fix
```

The binary stays in `native/target/release` inside the checkout. Regular installs work without Rust. To return to ImageMagick, remove `native/target/release/nothing-icons` and rerun `--fix`.

User-level shortcut overrides can hide later changes from application packages. Run `--restore-icons` to remove managed overrides and undo the launcher change.

## Wallpapers

**Signal** pairs a red light strip with a perforated metal surface. **Orbit** follows a white arc to a single red dot. Both designs feature polished glass edges, evenly spaced perforations and a black background. Choose graphite or white in the Plasma wallpaper picker.

The links below open the upscaled **4K UHD** images and separately framed **3440 × 1440 ultrawide** versions.

| Signal | Signal White |
|:---:|:---:|
| ![Signal](docs/Signal.jpg) | ![SignalWhite](docs/SignalWhite.jpg) |
| [3840 × 2160](share/wallpapers/NothingSignal/contents/images/3840x2160.jpg?raw=true) | [3840 × 2160](share/wallpapers/NothingSignalWhite/contents/images/3840x2160.jpg?raw=true) |
| [3440 × 1440](share/wallpapers/NothingSignal/contents/images/3440x1440.jpg?raw=true) | [3440 × 1440](share/wallpapers/NothingSignalWhite/contents/images/3440x1440.jpg?raw=true) |

| Orbit | Orbit White |
|:---:|:---:|
| ![Orbit](docs/Orbit.jpg) | ![OrbitWhite](docs/OrbitWhite.jpg) |
| [3840 × 2160](share/wallpapers/NothingOrbit/contents/images/3840x2160.jpg?raw=true) | [3840 × 2160](share/wallpapers/NothingOrbitWhite/contents/images/3840x2160.jpg?raw=true) |
| [3440 × 1440](share/wallpapers/NothingOrbit/contents/images/3440x1440.png?raw=true) | [3440 × 1440](share/wallpapers/NothingOrbitWhite/contents/images/3440x1440.jpg?raw=true) |

## Recovery

**Locally modified or different version** means the installer found files it could not safely replace. Run `bash install.sh --dry-run` and inspect the reported path. Save any edits you want to keep. Then run `bash install.sh --repair` to move conflicting components aside and reinstall the package files. Repeat your chosen setup command.

Recovery files live under `$XDG_STATE_HOME/nothing-inspired`, normally `~/.local/state/nothing-inspired`. They cover managed changes only. Keep a separate backup of your panel layout.

### Uninstall

1. Switch to Kickoff, remove the Nothing widgets and choose another global theme, desktop wallpaper and lock screen background.
2. If you enabled frameless windows, run `bash install.sh --settings restore-borders`.
3. From the matching checkout, run the commands below. The uninstaller moves matching files to recovery. Restore custom panel positions and any manually changed preferences separately.

```bash
bash install.sh --no-glass
bash install.sh --restore-icons
bash install.sh --uninstall
```

## Testing and feedback

See the [test checklist](docs/TESTING.md). When reporting a problem, include your Plasma version, distribution, display scale, installation command and whether Qt 6 Kvantum is installed. A screenshot helps with panel and transparency issues.

## Project notes

The original theme code and artwork are provided under the [MIT license](LICENSE). Signal and Orbit were created with OpenAI image generation. Their perforations were laid out on a regular grid during post-processing. App symbols are independent monochrome interpretations. Product names and trademarks belong to their respective owners. This is a community project with no affiliation to Nothing, KDE or Bazzite.

[Plasma widget alternatives](https://develop.kde.org/docs/plasma/widget/properties/) · [KWin scripting](https://develop.kde.org/docs/plasma/kwin/) · [KWin API](https://develop.kde.org/docs/plasma/kwin/api/)

The widgets use [Geist by Vercel](https://github.com/vercel/geist-font/tree/d07fbc10040381664adb11ca590ba9402ee1914c), distributed under the [SIL Open Font License](share/fonts/NothingGeist/OFL.txt).
