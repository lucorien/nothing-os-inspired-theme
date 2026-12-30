# Nothing OS Inspired Theme

**0.3.1 preview** · [Instrukcja po polsku](docs/PL.md) · [Test checklist](docs/TESTING.md)

A black and white desktop theme for KDE Plasma 6 with a red accent, a floating panel, a dot clock and an optional two-tab application launcher.

![Nothing Start and a translucent file window](docs/glass.jpg)

_The preview uses the actual Nothing Start QML view with sample app data. The Dolphin window, blur and panel placement are illustrative. Displayed names and favorites depend on your account._

## Optional Dolphin background blur

Requires host Qt 6 Kvantum with KvMojave and the KDE Blur effect. Run `bash install.sh --frost` to build NothingFrost locally from Tsu Jan’s installed KvMojave assets. Assign NothingFrost to `dolphin` in Kvantum Manager. Run `bash install.sh --no-glass` to disable whole-window opacity for Dolphin and Settings. Sign back in and test with `QT_STYLE_OVERRIDE=kvantum dolphin` before opening other Dolphin windows.

Selecting Kvantum as the KDE application style makes the engine persistent for all compatible Qt apps. Profile assignments are per app. QML views may stay opaque. Using --glass or --apply again enables whole-window opacity. To revert, restore your application style, remove the assignment and move ~/.config/Kvantum/NothingFrost aside. This independent profile survives --uninstall.

## From 0.3.0 to 0.3.1

Extract the new package into its own folder, run `bash install.sh` there and sign out and back in. This keeps your current panel, launcher selection and transparency settings. The arrow beside **Shut down** opens **Lock**, **Log out** and **Switch user**. Unavailable session actions are disabled. Press Escape to dismiss the menu.

![The session menu in Nothing Start](docs/session.png)

## Upgrade from 0.2.x

Extract the archive into a new folder. In Plasma Desktop Mode, open a terminal in the folder containing this version of `install.sh`. Use your regular account.

```bash
bash install.sh --glass
```

Sign out and back in. Right-click the panel launcher, open **Show Alternatives** and choose **Nothing Start**. If the launcher is missing from this list, use **Edit Mode → Add Widgets** to find it. You can try it alongside Kickoff first. Do not remove your old button until the new one works. Enable **Blur** in Desktop Effects for the Plasma surfaces.

This option updates the files, sets the Plasma style and enables **Nothing Glass** for Dolphin and System Settings. It leaves the global icon theme, wallpaper, application entries and panel configuration alone. Selecting the new menu is a separate step. To keep Kickoff, simply leave it selected.

## Nothing Start

The header shows the account name and a search box. The two tabs show favorites and the flat list of installed applications. Typing searches all applications. Press Enter to open a result or use Down and the arrow keys to navigate. Escape clears a search or dismisses the menu. Right-click an application or press Shift+F10 to pin or unpin it. The launcher uses the Plasma favorites model. Ordering can change between launchers. No personal application list is bundled.

Sleep, restart and shut down are displayed when the session supports them. Logout, restart and shutdown request KDE's confirmation prompt. There are no category or Places sidebars. The optional menu uses Plasma's private Kicker and session APIs, which can vary between releases. If it fails to load, select the standard Application Launcher again and keep the Plasma style.

## Transparency

| Surface | Opacity | What stays opaque |
| --- | ---: | --- |
| Floating panel | 44% | Icons, tray and text |
| Round application icon backgrounds | 52% | White symbols |
| Plasma dialog and launcher backgrounds | 68% | Content |
| Plasma widget backgrounds | 64% | Content |
| Tooltips | 78% | Content |
| Dolphin and System Settings | 86% | KWin applies opacity to the entire window, including text and icons. |

The window script targets normal Dolphin and System Settings windows. Existing lower opacity values are respected. It does not force blur inside application windows. It skips unrelated applications, games and dialogs. To disable the effect, use `bash install.sh --no-glass` or uncheck **Nothing Glass** in **System Settings → Window Management → KWin Scripts**. Sign out and back in or reopen the windows. The Plasma style and launcher remain in place.

## Installation options

Choose one command. Installation is local and offline. The installer uses Bash, GNU coreutils, findutils and diffutils. Window transparency uses KWin and kwriteconfig6. The shortcut options use Python 3.9+, KDE settings tools and either qdbus6 or gdbus.

| Command | Result |
| --- | --- |
| `bash install.sh --glass` | Upgrade without changing the wallpaper or the selected launcher. Enable translucent Plasma surfaces and the window script. |
| `bash install.sh --apply` | Install the global theme, select the 3440 × 1440 Orbit wallpaper and enable the glass and icon options. |
| `bash install.sh --apply-16x9` | Apply with the 2560 × 1440 wallpaper. |
| `bash install.sh` | Install or update files only. |
| `bash install.sh --dry-run` | List the nine destinations and check for conflicts. |
| `bash install.sh --fix` | Select the Plasma style and icon theme, set the four-pane button and repair recognized launchers. |
| `bash install.sh --start-classic` | Update files and set the launcher button to four white panes. |
| `bash install.sh --start-dots` | Update files and set the launcher button to nine white dots. |
| `bash install.sh --restore-icons` | Undo managed launcher and shortcut changes. |
| `bash install.sh --no-glass` | Disable the window script only. |

Use **Edit Mode** to center the panel, fit it to its contents and select **Opacity → Translucent**. Start with a height of 52 px. Apply options can replace the wallpaper across screens. To use different wallpapers per monitor, choose the files-only option and configure your screens manually. **Nothing Red** and **Nothing Ice** are the two included color schemes.

![Orbit and Nothing Dot Clock](docs/desktop.jpg)

Add **Nothing Dot Clock** via the desktop widget picker. Click for a calendar and click again or wait 15 seconds to return to the clock. Orbit is included in [ultrawide](share/wallpapers/NothingOrbit/contents/images/3440x1440.png) and [16:9](share/wallpapers/NothingOrbit/contents/images/2560x1440.png) formats. You can choose a lock-screen wallpaper independently.

## Compatibility and recovery

- Upgrades recognize original 0.2.0–0.2.3 and 0.3.0 components, including the network alias repair. Replaced components go into `$XDG_STATE_HOME/nothing-inspired/before-0.3.1.*`. The default state directory is `~/.local/state`. The installer stops on local changes. Keep your older archive for rollback.
- Nothing Mono inherits network indicators from Breeze. The legacy [network repair](fix-network-icon.sh) is only needed on 0.2.0–0.2.2 installations that have not been upgraded.
- The separate icon repair helper checks known app names and desktop entries. It can replace an absolute icon path in a local shortcut or create a per-user copy of a system or Flatpak launcher. Local copies may mask later updates. Use `--restore-icons` and then `--fix` to refresh them. The original files and button settings are recorded under `$XDG_STATE_HOME/nothing-inspired/icons`. Later user edits are preserved. Unknown programs and tray icons can supply their own artwork.
- To uninstall, select Kickoff again, remove the clock and any remaining Nothing Start widget, then choose another global theme, desktop and lock wallpaper. Run `bash install.sh --uninstall` from the installed release. This disables the window script when active, restores managed icon overrides and moves matching components to the recovery directory. Manually selected preferences must be restored separately.

## Project notes

The original theme code and artwork are provided under the [MIT license](LICENSE). Orbit was generated with OpenAI image generation and exported at two display sizes from a 1935 × 812 source. App symbols are independent monochrome interpretations. Product names and trademarks belong to their respective owners. This is a community project with no affiliation to Nothing, KDE or Bazzite.

[Plasma widget alternatives](https://develop.kde.org/docs/plasma/widget/properties/) · [KWin scripting](https://develop.kde.org/docs/plasma/kwin/) · [KWin API](https://develop.kde.org/docs/plasma/kwin/api/)
