#!/usr/bin/env bash
# Nothing OS Inspired Theme | KDE Plasma 6 | user installation
set -euo pipefail

usage() {
    cat <<'HELP'
bash install.sh                 Apply icons, glass and bottom panel order, keep wallpaper
bash install.sh --install       Install files only
bash install.sh --update        Refresh glass and panel width, then reload Plasma Shell
bash install.sh --frost         Enable blur and require Qt 6 Kvantum
bash install.sh --settings      Open Nothing Settings or pass panel / popup / dolphin / blur and a number
bash install.sh --build-rust    Compile the optional local Rust game icon helper
bash install.sh --check         Report desktop dependencies
bash install.sh --previous-glass Restore saved older Lucent Dolphin assignment
bash install.sh --glass         Update files, select Plasma style, enable Dolphin/Settings transparency
bash install.sh --no-glass      Restore previous blur and style, disable window opacity
bash install.sh --fix           Upgrade files, set Plasma style and icons, keep wallpaper
bash install.sh --start-classic Upgrade files and change only the Start button to four panes
bash install.sh --start-dots    Upgrade files and change only the Start button to nine dots
bash install.sh --restore-icons Undo managed icon overrides and the launcher change
bash install.sh --repair        Back up conflicting components and reinstall package files only
bash install.sh --widgets       Keep only Monitor and Dot Clock on the primary desktop
bash install.sh --panel         Center and resize the bottom panel, keeping pinned apps
bash install.sh --preview       Apply Midnight, glass, icons and bottom panel layout
bash install.sh --login         Prepare Signal login background and open native login settings
bash install.sh --dry-run       Check for conflicts and list destinations
bash install.sh --apply         Install, select the global theme and set Orbit (3440x1440)
bash install.sh --apply-16x9    Install, select the global theme and set Orbit (2560x1440)
bash install.sh --uninstall     Move this release to the local recovery folder

Run as your regular user. Apply changes the wallpaper across the desktop.
Switch back to Kickoff, remove Nothing widgets and select another theme and wallpapers
before uninstalling. Read README.md for details.
HELP
}
stop() { printf 'Error: %s\n' "$*" >&2; exit 1; }

mode="${1:---layout}"
if [[ "$mode" == --settings || "$mode" == --check ]]; then
    (( EUID != 0 )) || stop 'Use your own account, without sudo.'
    cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
    shift
    if [[ "$mode" == --check ]]; then exec python3 -B tools/settings.py check; fi
    exec python3 -B tools/settings.py "$@"
fi
(( $# <= 1 )) || { usage >&2; exit 2; }
case "$mode" in
    --update|--build-rust|--install|--widgets|--panel|--layout|--preview|--login|--repair|--dry-run|--apply|--apply-16x9|--uninstall|--fix|--restore-icons|--start-classic|--start-dots|--glass|--no-glass|--frost|--previous-glass) ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
esac
(( EUID != 0 )) || stop 'Use your own account, without sudo.'
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
if [[ "$mode" == --update ]]; then
    bash install.sh --glass
    python3 -B tools/settings.py fit-panel || printf 'Panel unchanged. Check Plasma edit mode.\n' >&2
    python3 -B tools/settings.py refresh
    exit 0
fi
if [[ "$mode" == --build-rust ]]; then
    command -v cargo >/dev/null || stop 'Cargo is required to build the optional Rust helper.'
    cd native
    cargo build --locked --release --target-dir target
    # Cargo can reuse an older artifact after a checkout or dependency rollback.
    touch -c target/release/nothing-icons
    exit 0
fi
src="$PWD/share"
if [[ "$mode" == --widgets ]]; then exec python3 -B tools/widgets.py; fi
if [[ "$mode" == --panel ]]; then exec python3 -B tools/preview.py "$mode"; fi
if [[ "$mode" == --layout || "$mode" == --preview ]]; then
    [[ "$mode" == --layout ]] || command -v plasma-apply-wallpaperimage >/dev/null || stop "Missing plasma-apply-wallpaperimage"
    bash install.sh --fix
    bash install.sh --glass
    python3 -B tools/preview.py "$mode"
    exit 0
fi
if [[ "$mode" == --login ]]; then exec bash tools/login.sh; fi
data="${XDG_DATA_HOME:-$HOME/.local/share}"
state="${XDG_STATE_HOME:-$HOME/.local/state}"
[[ "$data" == /* && "$data" != / ]] || stop "Invalid XDG_DATA_HOME"
[[ "$state" == /* && "$state" != / ]] || stop "Invalid XDG_STATE_HOME"
[[ "$(realpath -m -- "$data")" != "$(realpath -m -- "$src")" ]] || stop 'The source and installation directories are the same.'
if [[ "$mode" == --restore-icons ]]; then
    exec python3 -B tools/integrate.py restore
fi
theme=org.nothinginspired.desktop
items=(
    color-schemes/NothingRed.colors
    color-schemes/NothingIce.colors
    icons/NothingMono
    plasma/desktoptheme/NothingInspired
    plasma/plasmoids/org.nothinginspired.clock
    plasma/plasmoids/org.nothinginspired.controls
    plasma/plasmoids/org.nothinginspired.monitor
    # Manage only shipped files. Leave font caches and user additions alone.
    fonts/NothingGeist/Geist-Regular.ttf
    fonts/NothingGeist/Geist-Medium.ttf
    fonts/NothingGeist/Geist-SemiBold.ttf
    fonts/NothingGeist/OFL.txt
    plasma/plasmoids/org.nothinginspired.start
    kwin/scripts/nothingglass
    wallpapers/NothingOrbit
    wallpapers/NothingSignal
    wallpapers/NothingSignalWhite
    wallpapers/NothingOrbitWhite
    "plasma/look-and-feel/$theme"
)
set_glass() {
    local value="$1"
    command -v kwriteconfig6 >/dev/null || stop 'Select Nothing Glass in KWin Scripts manually.'
    kwriteconfig6 --file kwinrc --group Plugins --key nothingglassEnabled --type bool "$value" ||
        stop 'Could not change Nothing Glass in kwinrc.'
    if command -v kreadconfig6 >/dev/null; then
        local readback
        readback="$(kreadconfig6 --file kwinrc --group Plugins --key nothingglassEnabled)"
        [[ "$readback" == "$value" ]] || stop 'Check Nothing Glass in KWin Scripts.'
    fi
    if command -v qdbus6 >/dev/null; then
        qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1 || true
    elif command -v gdbus >/dev/null; then
        gdbus call --session --dest org.kde.KWin --object-path /KWin --method org.kde.KWin.reconfigure >/dev/null 2>&1 || true
    fi
    printf 'Nothing Glass = %s. Sign out and back in to refresh existing windows.\n' "$value"
}
enable_blur() {
    local result
    result="$(python3 tools/frost.py "$mode")" || stop 'Could not enable blur. Use --no-glass to restore.'
    case "$result" in
        frost) set_glass true; echo 'Nothing Lucent enabled. KWin fade configured for Dolphin and System Settings. Qt style: Kvantum Dark.' ;;
        fallback) set_glass true ;;
        *) stop 'Unexpected blur configuration result.' ;;
    esac
}
if [[ "$mode" == --frost || "$mode" == --previous-glass ]]; then
    enable_blur
    exit 0
fi
if [[ "$mode" == --no-glass ]]; then
    python3 tools/frost.py --restore
    set_glass false
    exit 0
fi
if [[ "$mode" == --glass ]]; then
    [[ -n ${DBUS_SESSION_BUS_ADDRESS:-} ]] || stop 'Run in a terminal in your Plasma desktop session.'
    command -v kwriteconfig6 >/dev/null || stop 'Missing Plasma 6 settings tools.'
fi
size=3440x1440
if [[ "$mode" == --apply-16x9 ]]; then size=2560x1440; fi
if [[ "$mode" == --apply || "$mode" == --apply-16x9 ]]; then
    for cmd in plasma-apply-lookandfeel plasma-apply-wallpaperimage kwriteconfig6; do
        command -v "$cmd" >/dev/null || stop "$cmd missing. Use bash install.sh and choose the theme in System Settings."
    done
    [[ -n ${DBUS_SESSION_BUS_ADDRESS:-} ]] || stop 'Run in a terminal in your Plasma desktop session.'
fi
if [[ "$mode" == --fix || "$mode" == --apply || "$mode" == --apply-16x9 || "$mode" == --start-* ]]; then
    command -v python3 >/dev/null || stop 'Python 3 is required for launcher integration.'
    [[ -n ${DBUS_SESSION_BUS_ADDRESS:-} ]] || stop 'Run in a terminal in your Plasma desktop session.'
fi
# Unknown versions require explicit repair. Never follow links or move special files.
repairable() {
    local special
    [[ ! -L "$1" && -f "$1" ]] && return 0
    [[ ! -L "$1" && -d "$1" ]] || return 1
    special="$(find "$1" ! -type f ! -type d -print -quit)" || return 1
    [[ -z "$special" ]]
}
upgrade=()
old_release() {
    local manifest actual expected
    [[ -d "$1" ]] || return 1
    [[ -z "$(find "$1" ! -type f ! -type d -print -quit)" ]] || return 1
    actual="$(cd -- "$1" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum)" || return 1
    # Discover versioned package manifests, including component-only releases.
    for manifest in "$PWD/tools/${1##*/}."[0-9]*.sha256; do
        [[ -f "$manifest" ]] || continue
        # A standalone network fix may already have removed this one alias.
        if [[ "${1##*/}" == NothingMono && ! -e "$1/scalable/places/network.svg" ]]; then
            expected="$(grep -Fv '  ./scalable/places/network.svg' "$manifest")" || return 1
        else
            expected="$(<"$manifest")" || return 1
        fi
        if [[ "$actual" == "$expected" ]]; then return 0; fi
    done
    return 1
}
# Validate all destinations before writing any package.
for item in "${items[@]}"; do
    if [[ "$item" == fonts/NothingGeist/* ]]; then
        dir="$data/fonts/NothingGeist"
        [[ ! -L "$dir" && ( ! -e "$dir" || -d "$dir" ) ]] || stop "Unsafe font directory. $dir"
        [[ ! -e "$data/$item" || -f "$data/$item" ]] || stop "Expected a font package file. $data/$item"
    fi
    from="$src/$item"
    to="$data/$item"
    [[ -e "$from" && ! -L "$from" ]] || stop "Missing component. Extract the whole archive first. $from"
    unexpected="$(find "$from" ! -type f ! -type d -print -quit)"
    [[ -z "$unexpected" ]] || stop "Unexpected file type. $unexpected"
    [[ ! -L "$to" ]] || stop "Refusing to replace a symlink. $to"
    if [[ -e "$to" ]] && ! diff -qr --no-dereference -- "$from" "$to" >/dev/null; then
        if [[ "$mode" == --repair ]] && repairable "$to"; then
            upgrade+=("$item")
        elif [[ "$mode" != --uninstall ]] && old_release "$to"; then
            upgrade+=("$item")
        else
            stop "Locally modified or different version. No files replaced. $to"
        fi
    fi
    if [[ "$mode" == --dry-run ]]; then printf '%s\n' "$to"; fi
done
if [[ "$mode" == --dry-run ]]; then exit 0; fi

if [[ "$mode" == --uninstall ]]; then
    if [[ -e "$state/nothing-inspired/icons/changes.json" ]]; then
        python3 -B tools/integrate.py restore || stop "Review the icon restore warning before removing files."
    fi
    python3 tools/frost.py --restore
    if [[ -d "$data/kwin/scripts/nothingglass" ]] && command -v kreadconfig6 >/dev/null &&
        [[ "$(kreadconfig6 --file kwinrc --group Plugins --key nothingglassEnabled)" == true ]]; then
        set_glass false
    fi
    storage=""
    for item in "${items[@]}"; do
        [[ -e "$data/$item" ]] || continue
        if [[ -z "$storage" ]]; then
            mkdir -p -- "$state/nothing-inspired"
            storage="$(mktemp -d -- "$state/nothing-inspired/removed.XXXXXXXX")"
            printf 'Recovery folder: %s\n' "$storage"
        fi
        mkdir -p -- "$storage/${item%/*}"
        mv -T -- "$data/$item" "$storage/$item"
    done
    printf 'Finished. Your appearance preferences are unchanged.\n'
    exit 0
fi

# Retire only exact, unmodified older packages after the new files are installed.
retire_wallpapers() {
    local old folder archive=""
    for old in NothingAxis NothingHalo; do
        folder="$data/wallpapers/$old"
        [[ -d "$folder" && ! -L "$folder" ]] || continue
        old_release "$folder" || continue
        if [[ -z "$archive" ]]; then
            mkdir -p -- "$state/nothing-inspired"
            archive="$(mktemp -d -- "$state/nothing-inspired/wallpapers.XXXXXXXX")"
            printf 'Previous wallpapers: %s\n' "$archive"
        fi
        mv -T -- "$folder" "$archive/$old"
    done
}

if (( ${#upgrade[@]} )); then
    mkdir -p -- "$state/nothing-inspired"
    backup="$(mktemp -d -- "$state/nothing-inspired/before-0.7.0.XXXXXXXX")"
    printf 'Old version backup: %s\n' "$backup"
    for file in ksplashrc kwinrc kdeglobals plasmarc plasma-org.kde.plasma.desktop-appletsrc Kvantum/kvantum.kvconfig; do
        original="${XDG_CONFIG_HOME:-$HOME/.config}/$file"
        if [[ -f "$original" && ! -L "$original" ]]; then
            install -Dm600 -- "$original" "$backup/config/$file"
        fi
    done
    for item in "${upgrade[@]}"; do
        dest="$data/$item"
        parent="${dest%/*}"
        mkdir -p -- "$backup/${item%/*}"
        stage="$(mktemp -d -- "$parent/.nothing-update.XXXXXXXX")"
        cp -R -- "$src/$item" "$stage/new"
        if [[ "$mode" == --repair ]]; then
            repairable "$dest" || stop "Unsafe component. $dest"
        else
            old_release "$dest" || stop "Files changed during setup. $dest"
        fi
        mv -T -- "$dest" "$backup/$item"
        if ! mv -T -- "$stage/new" "$dest"; then
            mv -T -- "$backup/$item" "$dest"
            stop "Could not update $dest"
        fi
        rmdir -- "$stage"
    done
fi
for item in "${items[@]}"; do
    to="$data/$item"
    if [[ ! -e "$to" ]]; then
        mkdir -p -- "$data/${item%/*}"
        cp -R -n -T -- "$src/$item" "$to"
        printf 'Installed %s\n' "$item"
    fi
done
retire_wallpapers
if [[ "$mode" == --start-classic || "$mode" == --start-dots ]]; then
    exec python3 -B tools/integrate.py "${mode#--}"
fi
if [[ "$mode" == --apply || "$mode" == --apply-16x9 ]]; then
    NOTHING_PRIOR_STYLE="$(kreadconfig6 --file kdeglobals --group KDE --key widgetStyle --default __nothing_absent__)"
    export NOTHING_PRIOR_STYLE
    plasma-apply-lookandfeel -a "$theme" ||
        stop 'Files installed. Select Nothing OS Inspired Theme in Global Theme settings.'
    plasma-apply-wallpaperimage "$data/wallpapers/NothingOrbit/contents/images/$size.png" ||
        stop 'Theme selected. Choose Orbit in desktop wallpaper settings.'
elif [[ "$mode" == --fix || "$mode" == --glass ]]; then
    if command -v plasma-apply-desktoptheme >/dev/null; then
        profile="$(python3 -B tools/settings.py style)" || stop "Invalid appearance profile"
        plasma-apply-desktoptheme "$profile" || printf 'Select Nothing Inspired in Plasma Style settings.\n' >&2
    else
        printf 'Select Nothing Inspired in Plasma Style settings.\n' >&2
    fi
elif (( ${#upgrade[@]} )); then
    printf 'Theme files updated. Use --glass for Dolphin and Settings. After login choose Nothing Start in launcher alternatives.\n'
    exit 0
else
    printf 'Select Nothing OS Inspired Theme in Global Theme settings and Orbit as your wallpaper.\n'
fi
if [[ "$mode" == --glass || "$mode" == --apply || "$mode" == --apply-16x9 ]]; then
    enable_blur
    printf 'After signing in again, right-click the launcher, open Alternatives and select Nothing Start.\n'
    if [[ "$mode" == --glass ]]; then exit 0; fi
fi
printf 'Add Nothing Monitor or Nothing Dot Clock from the desktop widget picker.\n'
printf 'Optional launcher icon: %s\n' "$data/icons/NothingMono/scalable/apps/nothing-start-classic.svg"

if [[ "$mode" == --fix || "$mode" == --apply || "$mode" == --apply-16x9 ]]; then
    printf 'Panel edit mode > Opacity > Translucent.\n'
    python3 -B tools/integrate.py apply
fi
