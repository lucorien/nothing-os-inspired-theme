# Nothing OS Inspired Theme for KDE Plasma (Linux)

**Work in progress** · KDE Plasma 6 · Wayland · Bazzite

![Nothing Start, Dolphin, floating panel, Nothing Monitor and Dot Clock on a sunset desktop](docs/bazzite-dolphin.webp)

*Bazzite · KDE Plasma 6.8.4 · Wayland. The sunset wallpaper shows through Nothing Start, Dolphin and the floating panel. Nothing Monitor and Dot Clock sit in the upper right.*

[Icon gallery](docs/mono.svg) · [Wallpapers](share/wallpapers) · [Testing](docs/TESTING.md)

## Install

Requires Git, Bash, Python 3 and Plasma 6 tools. Run in Konsole on the host without `sudo`. Install Qt 6 Kvantum for Dolphin glass. Without it, transparency also affects text.

```bash
git clone https://github.com/lucorien/nothing-os-inspired-theme.git &&
cd nothing-os-inspired-theme &&
bash install.sh --check &&
bash install.sh --dry-run
```

**Optional game icons** — With [Rust and Cargo](https://rustup.rs/) installed, run `bash install.sh --build-rust` before applying the theme. ImageMagick is the fallback.

Choose one setup.

| Command | Result |
| --- | --- |
| `bash install.sh` | Apply the theme and rearrange one unlocked bottom panel. |
| `bash install.sh --fix && bash install.sh --glass` | Apply icons and glass while keeping your panel layout. |
| `bash install.sh --install` | Install files for manual setup. |

Sign out and back in. Right-click the launcher and choose **Show Alternatives → Nothing Start**. Keep **Icons-only Task Manager** on the same panel.

Use **Add Widgets** to place **Nothing Monitor** and **Nothing Dot Clock**. For blue highlights, select **Nothing Ice** and set the accent to `#328BFF`. The screenshot uses a custom wallpaper.

## Nothing Settings

Run `bash install.sh --settings dolphin-glass` to set Dolphin transparency to 24%, window fade to 10% and global KWin blur strength to 11. Breeze controls the outer window corners.

With Kvantum, `bash install.sh --settings fade 10` makes the Dolphin title bar translucent. KWin also fades text and icons. Use `fade 0` for an opaque title bar. Sign out and back in after changing the KWin script.

Choose a swatch or enter a `#RRGGBB` color. A manual accent disables wallpaper matching. For Nothing red, run `bash install.sh --settings accent '#D71920'` then `bash install.sh --settings refresh`. Reopen Dolphin to load its Kvantum profile.

Run `bash install.sh --settings` for a live panel and menu preview with the Qt 6 QML runner. KDialog provides a fallback. Adjust transparency, blur, corners, task spacing, motion, AMOLED mode and KDE wallpaper accents.

Drag favorites to reorder them. The monitor turns orange at 80% load and red at 95%. Sensor sampling pauses while a fullscreen window has focus.

- `bash install.sh --settings arrange` places the two existing cards 32 px apart on the primary desktop. Plasma may snap them to its grid.
- `bash install.sh --settings fit 0` selects fixed panel width. Use `1` for automatic width.
- `bash install.sh --settings refresh` restarts Plasma Shell to reload widgets. Save any panel edits first.

## Update

Run from the project directory. This reapplies the panel width setting and restarts Plasma Shell. If the user service is unavailable, sign out and back in.

```bash
git pull --ff-only &&
bash install.sh --fix &&
bash install.sh --update
```

## Uninstall

Switch to Kickoff, remove the Nothing widgets and select another theme and wallpaper. Restore custom panel positions manually.

```bash
bash install.sh --no-glass &&
bash install.sh --restore-icons &&
bash install.sh --uninstall
```

[MIT license](LICENSE) · [Geist by Vercel (SIL OFL)](share/fonts/NothingGeist/OFL.txt) · Independent community project.
