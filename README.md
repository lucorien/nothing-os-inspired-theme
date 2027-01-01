# Nothing OS Inspired Theme

**Work in progress** · KDE Plasma 6 · Wayland · Bazzite

![Nothing Start and the floating panel with Nothing Monitor and Dot Clock in the upper right](docs/bazzite-desktop.webp)

*Bazzite · KDE Plasma 6.8.4 · Wayland. The translucent launcher and floating panel use monochrome icons and blue accents. Nothing Monitor tracks CPU, GPU, RAM and VRAM above the dot-matrix clock.*

![Nothing Start and desktop widgets against a bright sunset over the ocean](docs/bazzite-sunset.webp)

*The sunset colors show through the translucent Start menu and floating panel.*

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

Use **Add Widgets** to place **Nothing Monitor** and **Nothing Dot Clock**. For blue highlights, select **Nothing Ice** and set the accent to `#328BFF`. Both screenshots use custom wallpapers.

## Update

Run from the project directory.

```bash
git pull --ff-only &&
bash install.sh --fix &&
bash install.sh --glass
```

## Uninstall

Switch to Kickoff, remove the Nothing widgets and select another theme and wallpaper. Restore custom panel positions manually.

```bash
bash install.sh --no-glass &&
bash install.sh --restore-icons &&
bash install.sh --uninstall
```

[MIT license](LICENSE) · [Geist by Vercel (SIL OFL)](share/fonts/NothingGeist/OFL.txt) · Independent community project.
