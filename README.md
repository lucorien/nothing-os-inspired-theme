# Nothing OS Inspired Theme

> [!IMPORTANT]
> **Work in Progress** — This community theme targets KDE Plasma 6 on Wayland, with Bazzite 45 as its primary environment. Plasma updates can affect the panel integration. Back up your desktop settings before trying the full layout.

Nothing Glass combines a floating panel, a compact launcher and monochrome icons with translucent surfaces that let your wallpaper show through. You can install the files for manual setup or apply the desktop layout in one step.

[Install](#install) · [Update](#update) · [Customize](#customize) · [Wallpapers](#wallpapers) · [Recovery](#recovery)

![Nothing Start, a floating taskbar and desktop widgets against a dark Signal-style wallpaper](docs/desktop-glass.webp)

![Dolphin concept with a translucent window, rounded frame and blue tab underline](docs/dolphin-glass.webp)

*AI-generated design previews. The installer keeps your own apps and wallpaper by default. Widget placement, artwork, window borders and toolbar layout may differ from these illustrations.*

## How the desktop works

**Nothing Start** opens with search ready to type. Switch between Favorites and All Programs, right-click an app to manage favorites, or use the session controls to sleep, restart or shut down. The default grid fits twelve apps in four columns with 40 px icons.

**Nothing Glass** keeps the app symbol white and changes the circular background over 170 ms. A blue dot marks the active window.

| Panel state | Background |
| --- | --- |
| Pinned and closed | Dark |
| Running or minimized | Frosted white |
| Active window | Blue dot below the icon |
| Pointer over an icon | Soft blue glow |

The effect requires Nothing Start and Plasma’s Icons-only Task Manager on the same panel. It relies on Plasma’s internal QML layout. The blue highlight is independent of the KDE accent.

**Desktop widgets** are available from Plasma’s Add Widgets menu.

- **Nothing Monitor** shows CPU, GPU, RAM and VRAM with animated blue dots. Available readings depend on the sensors Plasma exposes.
- **Nothing Dot Clock** switches between the clock and calendar.

Both desktop cards use a 410 × 212 default size, a dark glass background and a blue accent. Nothing Controls uses the same rounded glass styling on the panel. Blue circles mark active toggles. Hover and press effects fade over 170 ms.

> [!WARNING]
> After installing, `bash install.sh --widgets` **removes all other desktop widgets**, including third-party widgets and duplicates, on the primary screen of the current activity. It saves a copy of the Plasma layout under `$XDG_STATE_HOME/nothing-inspired` (normally `~/.local/state/nothing-inspired`) and prints the path. Separate widget data may not be included. Panels, other screens and other activities stay untouched.

The command keeps existing Monitor and Dot Clock positions and sizes. Missing cards are requested in the upper right, with the clock below the monitor. Plasma may snap them to its grid. To keep other widgets, skip this command and use **Add Widgets**.

## Install

Already have a checkout? Skip to [Update](#update). For a first install, open Konsole in your KDE Plasma 6 session and run the commands as your normal user. Do not use `sudo`.

### 1. Download and check your system

You need Git, Bash, Python 3 and the Plasma 6 desktop tools. On Bazzite, run the installer in a host terminal so it can reach your desktop session.

```bash
git clone https://github.com/lucorien/nothing-os-inspired-theme.git "$HOME/nothing-theme-latest" &&
cd "$HOME/nothing-theme-latest" &&
bash install.sh --check &&
bash install.sh --dry-run
```

Read the report before continuing. The dependency check lists missing tools. The dry run checks destinations for conflicts. If a local file blocks installation, see [Recovery](#recovery).

- **Qt 6 Kvantum** on the host enables the dedicated Dolphin glass profile. If the report says `Qt 6 Kvantum False`, the fallback changes whole-window opacity, including text.
- **KDialog** is optional for the settings menu. The terminal controls work without it.
- **Rust** is optional for game icons. Skip step 2 if you prefer ImageMagick or want to keep the original game artwork when neither renderer is available.

### 2. Build the Rust icon helper (optional)

The helper finds Steam icons and converts local PNG, JPEG and ICO artwork to grayscale. It runs during icon setup and exits. The panel and widgets do not depend on Rust.

If Cargo is missing, install the current stable toolchain using [Rustup](https://rustup.rs/). Choose the minimal profile if you only need the compiler and Cargo. In Bash, load the newly installed tools into your current terminal.

```bash
source "$HOME/.cargo/env"
```

From the project directory, verify the toolchain and compile the helper. A system linker is required. The first build downloads the dependencies pinned in `native/Cargo.lock`.

```bash
rustc --version &&
cargo --version &&
bash install.sh --build-rust &&
python3 -B tests/native.py
```

Look for `Native icon integration passed`. If you see `Cargo is required`, reopen Konsole after installing Rustup or skip this step. A failed build does not prevent the regular installation below.

### 3. Apply the theme

For a centered floating panel, Nothing Mono icons and glass effects, run the following command from the project directory. It keeps your wallpaper and rearranges the existing bottom panel. The automatic layout expects one unlocked bottom panel.

```bash
bash install.sh
```

If you prefer a different setup, choose **one alternative** instead of the command above.

| Command | Result |
| --- | --- |
| `bash install.sh --install` | Install files only. Select the theme and widgets manually to keep a custom layout. |
| `bash install.sh --fix && bash install.sh --glass` | Apply icons and glass while keeping your panel order and wallpaper. |
| `bash install.sh --preview` | Apply the automatic layout and switch to Midnight. |
| `bash install.sh --apply` | Apply the global theme and Orbit at 3440 × 1440. |
| `bash install.sh --apply-16x9` | Apply the global theme and Orbit at 2560 × 1440. |

### 4. Finish in Plasma

1. Sign out and back in to reload panel graphics and icons.
2. If Kickoff still opens, right-click the launcher and choose **Show Alternatives → Nothing Start**. Keep the **Icons-only Task Manager** on the same panel.
3. For the desktop preview, use **Add Widgets** to place Nothing Monitor and Nothing Dot Clock. Choose Signal in the wallpaper picker.
4. For a graphite palette and blue highlights, choose **Nothing Ice** in KDE Colors, set the accent to `#328BFF` and rerun `bash install.sh --glass`. Reopen Dolphin and System Settings.

## Update

Open a terminal in your existing clone. If you used the first-install commands above, run `cd "$HOME/nothing-theme-latest"`. If you cloned into Downloads, use that directory instead.

**With Rust**, rebuild the helper before refreshing game icons.

```bash
git pull --ff-only &&
bash install.sh --build-rust &&
bash install.sh --fix &&
bash install.sh --glass
```

**Without Rust**, skip the build. ImageMagick can process game icons when the helper is unavailable.

```bash
git pull --ff-only &&
bash install.sh --fix &&
bash install.sh --glass
```

Both paths preserve your panel order and wallpaper. To update the glass profile and installed files without regenerating icon overrides, use `git pull --ff-only && bash install.sh --glass`. Sign out and back in after updating.

## Customize

Run `bash install.sh --panel` to reapply the floating bottom layout without changing the wallpaper or pinned apps. The panel is 60 logical pixels high and targets 57% of screen width, capped at 1320 pixels. This rearranges the bottom widgets. The older concept above shows a network row that has since been removed.

Run `bash install.sh --settings` to open Nothing Settings with KDialog. You can also adjust each value from the terminal.

```bash
bash install.sh --settings panel 42
bash install.sh --settings popup 45
bash install.sh --settings dolphin 36
bash install.sh --settings blur 8
bash install.sh --glass
```

Panel and popup values range from 0 to 75, Dolphin from 0 to 65, and global KWin blur from 1 to 15. Use `--settings undo` to undo an appearance change or `--settings reset` to restore defaults.

### Dolphin window frame

For a thin outer frame like the Dolphin preview, use the Breeze window decoration and run the following command. This step is optional and separate from the Kvantum style.

```bash
bash install.sh --settings dolphin-frame
```

Reopen Dolphin in a floating window. Breeze hides its outline on maximized windows and controls the corner radius and outline color. The command adds a Dolphin-only border size exception, leaves title bar buttons intact and respects global outline preferences. An earlier matching exception can take precedence. If you previously used `--settings frameless`, `bash install.sh --settings restore-borders` restores the saved **desktop-wide** border preferences.

To undo the Dolphin exception, run `bash install.sh --settings restore-dolphin-frame`.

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

The installer uses `native/target/release/nothing-icons` when the local build is current. If the helper is missing, outdated or cannot decode an image, it tries ImageMagick. If neither renderer succeeds, the original icon stays in place. To switch back to ImageMagick, remove the local helper binary and rerun `bash install.sh --fix`.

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
2. If you enabled the Dolphin frame, run `bash install.sh --settings restore-dolphin-frame`. If you enabled frameless windows, run `bash install.sh --settings restore-borders`.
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
