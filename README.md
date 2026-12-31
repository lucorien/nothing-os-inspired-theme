# Nothing OS Inspired Theme

**0.7.0 Lucent preview** · [Polish guide](docs/PL.md) · [Test checklist](docs/TESTING.md)

A Nothing OS–inspired desktop for **KDE Plasma 6**, designed with Bazzite in mind. Monochrome icons, translucent panels and a dot-matrix clock pair with two color schemes, Nothing Red and Nothing Ice.

![Lucent desktop concept with Start and quick controls](docs/lucent-desktop.webp)

*Design concept. Both popups are shown together for comparison. Plasma may close one when the other opens.*

## Nothing Settings and Monitor

Run `bash install.sh --settings frameless` to remove KWin frame margins and the Breeze outline across the desktop. Title bars and button layouts stay intact. Use `bash install.sh --settings restore-borders` to undo. Client-side decorations and other themes may draw their own edges.

Run `bash install.sh --check` for a dependency report and `bash install.sh --settings` for the KDialog menu. Without KDialog, use these examples one at a time.

```bash
bash install.sh --settings panel 42
bash install.sh --settings popup 45
bash install.sh --settings dolphin 36
bash install.sh --settings blur 8
bash install.sh --settings undo
bash install.sh --settings reset
```

Transparency ranges from 0 to 75% for translucent panels and Plasma dialogs, and 0 to 65% for Dolphin with Qt 6 Kvantum. KWin blur is global (1–15). Changes run the glass installer. Sign out and back in to refresh cached styles. Undo switches between the last two appearance profiles. KDE accent changes are separate. Custom Plasma styles stay in the local theme list. Upgrades that replace components also save private configuration snapshots under the printed backup directory for manual recovery.

Add **Nothing Monitor** from the widget picker. Missing KDE sensor readings depend on the driver and sensor IDs. The widget uses GPU 0 for temperature and VRAM. The Start fade only runs when opening the menu.

## Get the preview layout

From this checkout in a KDE Plasma desktop session, run as your regular user:

```bash
git pull --ff-only && bash install.sh
```

Sign out and back in. If you still use Kickoff, right-click its icon and select **Show Alternatives → Nothing Start**. The installer keeps existing launchers, pinned apps and favorites. It adds Nothing Controls before the system tray if missing. For multiple bottom panels, configure the desired panel manually.

The default installation runs `--fix` and `--glass` and preserves the wallpaper. Use `bash install.sh --preview` to also set [Midnight, 3440 × 1440](docs/Midnight.jpg) after verifying the panel order.

**Default order** · Start → tasks → additional widgets → spacer → Nothing Controls → system tray → clock. Existing widgets are reused. The script checks the order and skips locked or ambiguous bottom panels. Individual pinned apps and tray icons keep their own configuration.

Both modes target one bottom panel (centered, floating, translucent, 52 logical pixels high and 79% wide). Midnight is a clean reconstruction of the concept background. The preset does not back up panel geometry or wallpaper. To keep both unchanged, use `bash install.sh --glass` instead.

## Widgets rendered from the shipped QML

![Nothing Start and Nothing Controls with sample states](docs/widgets.webp)

*Offscreen Qt render with sample favorites, media and device states, without KWin blur. Your applications, accent, scaling and connected devices determine the result. This is not a live Bazzite capture.*

## Lucent · 0.7.0

The panel includes Wi-Fi, Bluetooth, Do Not Disturb, mute, audio and display settings, a shutdown prompt, volume, first available display brightness and an MPRIS player with cover-based color. A radio button changes device state and can disconnect active devices. The grid opens network settings and the sliders icon opens Bluetooth settings. Unavailable integrations fall back to settings or disabled controls. Plasma private QML modules vary by distribution. Brightness requires a display recognized by PowerDevil. The Start tab now uses white and black independently of the desktop accent.

Right-click a Nothing Start app to see the new favorites menu. Kvantum menus use a 76% opaque dark background, rounded corners and accent highlights. Sign out and back in after running `bash install.sh --glass`. Desktop menus using a different renderer may keep their existing appearance.

Compact Start tabs, transparent inactive Dolphin tabs and a softer address field. The glass installer caps KWin blur strength at 8 across the desktop and keeps lower values. Use `--no-glass` to restore managed settings. Dolphin reads the KDE accent first and falls back to the selection color. For a fixed blue accent, run `plasma-apply-colorscheme --accent-color '#328BFF'` before `--glass`. This turns off wallpaper-derived accent selection. For automatic colors use the Colors KCM instead.

The Signal startup animation has been removed. The glass and apply modes disable the Plasma splash after login. This does not change the bootloader, Plymouth or login screen.

Run `bash install.sh --login` separately. Choose the printed image in the KDE login settings and apply it. The system controls authentication and may request administrator authorization. ImageMagick adds a static frosted center to Signal. Without it, use the original wallpaper. The login manager must allow custom backgrounds. You can also use this image in Screen Locking settings.

Choose **System Settings → Colors & Themes → Colors** and select an accent from the wallpaper or pick a custom color. Nothing Start and Plasma task indicators follow the system highlight. Signal and Orbit wallpaper packages suggest red, their White variants suggest silver. For standalone images Plasma extracts the color. The glass-only option preserves your current accent and panel layout.

Use a floating, translucent Plasma panel and the standard task manager for the intended effect. With Kvantum, rerun `bash install.sh --glass` after changing accents and restart Dolphin. The local profile samples KDE selection colors at install time and draws its own rounded tabs, buttons, flat toolbar and scrollbars. Window opacity reduction is set to 36%. To reassign the saved 0.5.4 profile, run `bash install.sh --previous-glass` and restart Dolphin. Native tabs, window decorations and Places indicators can differ from the concept.

## Desktop timer and typography

Inspired by [Nothing OS 5.0](https://pl.nothing.tech/nothing-os), this update adds a translucent desktop widget, lighter Plasma surfaces, Geist typography and subtle hover animations. New Nothing Start instances follow the KDE accent by default. Existing preferences are preserved.

Run `bash install.sh --glass` in a Plasma session to update without replacing the wallpaper or the panel layout. Sign out and back in. Open **Edit Mode → Add Widgets → Nothing Controls** and drag the widget onto the desktop.

On the desktop, **Nothing Controls** shows the local time and date, a 5, 15, 25 or 45 minute countdown and shortcuts to KDE Network, Bluetooth, Sound and Display settings. The ring shows time remaining. Completion is visual only. The timer resets if Plasma restarts. On the desktop, settings buttons open the corresponding KDE modules and never toggle devices directly.

The widgets use [Geist](https://github.com/vercel/geist-font/tree/d07fbc10040381664adb11ca590ba9402ee1914c) from Vercel. The installer places the fonts in your user font directory and keeps the existing system font selection. The font files are covered by the [SIL Open Font License](share/fonts/NothingGeist/OFL.txt).

## Features

- **Nothing Start** keeps favorites, all apps, search and session controls in one menu. Optional icon backgrounds follow the KDE accent color.
- **Nothing Mono** provides monochrome app icons and uses Breeze for network indicators.
- **Nothing Lucent** adds background blur to Dolphin when Qt 6 Kvantum is installed. Without it, the installer enables Plasma blur and adjusts window opacity in Dolphin and System Settings.
- **Nothing Dot Clock** opens a calendar with a click.

## Wallpapers

**Signal** pairs a red light strip with a perforated metal surface. **Orbit** follows a white arc to a single red dot. Both designs feature polished glass edges, evenly spaced perforations and a black background. Choose graphite or white in the Plasma wallpaper picker.

The links below open the upscaled **4K UHD** images and separately framed **3440 × 1440 ultrawide** versions. Orbit is the default.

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

## Nothing Mono

135 monochrome glyphs cover 356 icon names, including KDE utilities and Flatpaks. Run `bash install.sh --fix` to apply the icons and handle supported shortcuts that bypass the theme. Sign out and back in to refresh the panel.

[![Nothing Mono · all 135 icons, including 36 Flathub additions](docs/mono.svg)](docs/mono.svg)

[36 new application icons](share/icons/NothingMono/flathub.json) include Bottles, Prism Launcher, ProtonUp-Qt, qBittorrent, Nextcloud, Sunshine, Moonlight and LocalSend. Nothing Start matches Flatpak desktop IDs and common names. Hover and keyboard selection fade the circular background to blue while keeping the symbol white. Start and session buttons use the same 170 ms transition. Nothing Start 0.7.17 adds round glass highlights to the Plasma Icons-only Task Manager on the same panel. Hover adds a soft blue glow. Active windows use translucent blue, while background and minimized windows use milky glass. White symbols stay visible during the 170 ms fade. Closed launchers keep their normal artwork. This depends on Plasma’s task delegate structure. Unsupported layouts keep the normal icon. Task indicators no longer use dots. Individual game artwork is unchanged.

## Original game icons

Run `bash install.sh --fix` with ImageMagick installed on the host. Steam artwork is read locally from hicolor or the Steam library cache and converted to grayscale on a translucent disc. The hidden NothingGameArt theme supplies these copies to Nothing Mono. Silver Palace and supported desktop entries in the Game category use local shortcut overrides. No game images are uploaded.

Run the same command after installing more games. Missing or unsupported artwork stays unchanged. Running games can supply their own window icons. Use `--restore-icons` to restore shortcuts and your previous theme. Generated copies are kept locally.

## Adaptive icon backgrounds

Open Nothing Start settings → **Appearance** → **Match icon backgrounds to the KDE accent** and apply. Select the wallpaper accent in KDE Colors to follow wallpaper changes. A fixed accent gives a fixed tint. This default setting affects favorites, all apps and search results. Panel icons and original artwork stay unchanged.

## Blur by default

`--glass`, `--apply` and `--apply-16x9` enable KWin Blur. With host Qt 6 Kvantum installed, they select **Kvantum Dark for compatible Qt applications** and assign NothingLucent054- followed by the six-digit color code to Dolphin and plasmashell unless the latter has a custom assignment. Lucent generates its own SVG controls. QML views may remain opaque. Without those dependencies, Plasma blur stays enabled and Dolphin and Settings use whole-window opacity. Use `--frost` to require Kvantum. Sign out and back in.

`--no-glass` disables the opacity script and restores managed blur, application style and assignments if unchanged. The generated profile stays in ~/.config/Kvantum/NothingLucent054- followed by the six-digit color code. Files-only installation does not activate effects.

## Files-only upgrade

Extract the new package into its own folder, run `bash install.sh --install` there and sign out and back in. This keeps your current panel, launcher selection and transparency settings. The arrow beside **Shut down** opens **Lock**, **Log out** and **Switch user**. Unavailable session actions are disabled. Press Escape to dismiss the menu.

![The session menu in Nothing Start](docs/session.png)

## Upgrade from 0.2.x

Extract the archive into a new folder. In Plasma Desktop Mode, open a terminal in the folder containing this version of `install.sh`. Use your regular account.

```bash
bash install.sh --glass
```

Sign out and back in. Right-click the panel launcher, open **Show Alternatives** and choose **Nothing Start**. If the launcher is missing from this list, use **Edit Mode → Add Widgets** to find it. You can try it alongside Kickoff first. Do not remove your old button until the new one works. Enable **Blur** in Desktop Effects for the Plasma surfaces.

This option updates the files, sets the Plasma style and enables blur as described above. It leaves the global icon theme, wallpaper, application entries and panel configuration alone. Selecting the new menu is a separate step. To keep Kickoff, simply leave it selected.

## Nothing Start

Nothing Start 0.7.12 uses four columns with 40 px icons and three visible rows at the default size. The header shows the account name and a rounded search field with a thin blue focus outline. The two tabs show favorites and the flat list of installed applications. Typing searches all applications. Press Enter to open a result or use Down and the arrow keys to navigate. Escape clears a search or dismisses the menu. Right-click an application or press Shift+F10 to pin or unpin it. The launcher uses the Plasma favorites model. Ordering can change between launchers. No personal application list is bundled.

Sleep, restart and shut down are displayed when the session supports them. Logout, restart and shutdown request KDE's confirmation prompt. There are no category or Places sidebars. The optional menu uses Plasma's private Kicker and session APIs, which can vary between releases. If it fails to load, select the standard Application Launcher again and keep the Plasma style.

## Transparency

| Surface | Opacity | What stays opaque |
| --- | ---: | --- |
| Floating panel | 58% | Icons, tray and text |
| Round application icon backgrounds | 52% | White symbols |
| Plasma dialog and launcher backgrounds | 55% | Content |
| Plasma widget backgrounds | 56% | Content |
| Tooltips | 66% | Content |
| Dolphin and System Settings (fallback) | 78% | KWin applies opacity to the entire window, including text and icons. |

The fallback window script targets normal Dolphin and System Settings windows. Existing lower opacity values are respected. It does not force blur inside application windows. It skips unrelated applications, games and dialogs. To disable the effect, use `bash install.sh --no-glass` or uncheck **Nothing Glass** in **System Settings → Window Management → KWin Scripts**. Sign out and back in or reopen the windows. The Plasma style and launcher remain in place.

## Installation options

Choose one command. Installation is local and offline. The installer uses Bash, GNU coreutils, findutils and diffutils. Window transparency uses KWin and kwriteconfig6. The shortcut options use Python 3.9+, KDE settings tools and either qdbus6 or gdbus.

| Command | Result |
| --- | --- |
| `bash install.sh --preview` | Apply Midnight, the bottom panel layout, icons and glass. |
| `bash install.sh --glass` | Upgrade without changing the wallpaper or the selected launcher. Enable blur. |
| `bash install.sh --apply` | Install the global theme, select the 3440 × 1440 Orbit wallpaper and enable the glass and icon options. |
| `bash install.sh --apply-16x9` | Apply with the 2560 × 1440 wallpaper. |
| `bash install.sh` | Apply the panel layout, icons and glass with your current wallpaper. |
| `bash install.sh --install` | Install or update files only. |
| `bash install.sh --dry-run` | List the nine destinations and check for conflicts. |
| `bash install.sh --fix` | Select the Plasma style and icon theme, set the four-pane button and repair recognized launchers. |
| `bash install.sh --start-classic` | Update files and set the launcher button to four white panes. |
| `bash install.sh --start-dots` | Update files and set the launcher button to nine white dots. |
| `bash install.sh --restore-icons` | Undo managed launcher and shortcut changes. |
| `bash install.sh --no-glass` | Restore blur settings and disable window opacity. |

Use **Edit Mode** to center the panel, fit it to its contents and select **Opacity → Translucent**. Start with a height of 52 px. Apply options can replace the wallpaper across screens. To use different wallpapers per monitor, choose the files-only option and configure your screens manually. **Nothing Red** and **Nothing Ice** are the two included color schemes.

![Orbit and Nothing Dot Clock](docs/desktop.jpg)

Add **Nothing Dot Clock** via the desktop widget picker. Click for a calendar and click again or wait 15 seconds to return to the clock. Orbit is included in [ultrawide](share/wallpapers/NothingOrbit/contents/images/3440x1440.png) and [16:9](share/wallpapers/NothingOrbit/contents/images/2560x1440.png) formats. You can choose a lock-screen wallpaper independently.

## Compatibility and recovery

- Upgrades recognize original 0.2.0–0.2.3 through 0.6.1 components, including the network alias repair. Replaced components go into `$XDG_STATE_HOME/nothing-inspired/before-0.7.0.*`. The default state directory is `~/.local/state`. The installer stops on local changes. Keep your older archive for rollback.
- Nothing Mono inherits network indicators from Breeze. The legacy [network repair](fix-network-icon.sh) is only needed on 0.2.0–0.2.2 installations that have not been upgraded.
- The separate icon repair helper checks known app names and desktop entries. It can replace an absolute icon path in a local shortcut or create a per-user copy of a system or Flatpak launcher. Local copies may mask later updates. Use `--restore-icons` and then `--fix` to refresh them. The original files and button settings are recorded under `$XDG_STATE_HOME/nothing-inspired/icons`. Later user edits are preserved. Unknown programs and tray icons can supply their own artwork.
- To uninstall, select Kickoff again, remove the controls widget, clock and any remaining Nothing Start widget, then choose another global theme, desktop and lock wallpaper. Run `bash install.sh --uninstall` from the installed release. This disables the window script when active, restores managed icon overrides and moves matching components to the recovery directory. Manually selected preferences must be restored separately.

## Project notes

The original theme code and artwork are provided under the [MIT license](LICENSE). Signal and Orbit were created with OpenAI image generation. Their perforations were laid out on a regular grid during post-processing. App symbols are independent monochrome interpretations. Product names and trademarks belong to their respective owners. This is a community project with no affiliation to Nothing, KDE or Bazzite.

[Plasma widget alternatives](https://develop.kde.org/docs/plasma/widget/properties/) · [KWin scripting](https://develop.kde.org/docs/plasma/kwin/) · [KWin API](https://develop.kde.org/docs/plasma/kwin/api/)
