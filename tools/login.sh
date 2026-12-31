#!/usr/bin/env bash
# Keep authentication, session selection and privileged writes in KDE's KCM.
set -euo pipefail
out="${XDG_DATA_HOME:-$HOME/.local/share}/nothing-inspired/login"
mkdir -p -- "$out"
size=3840x2160
if command -v kscreen-doctor >/dev/null && kscreen-doctor -o 2>/dev/null | grep '3440x1440' >/dev/null; then
    size=3440x1440
fi
src="$PWD/share/wallpapers/NothingSignal/contents/images/$size.jpg"
image="$src"
if command -v magick >/dev/null; then
    w=${size%x*}; h=${size#*x}
    x=$((w/2-h/4)); y=$((h/8)); r=$((h/35))
    card="roundrectangle $x,$y $((w-x)),$((h-y)) $r,$r"
    tmp=$(mktemp "$out/.lucent.XXXXXXXX")
    trap 'rm -f -- "$tmp"' EXIT
    magick "$src" \( +clone -resize 25% -blur 0x9 -resize "$size!" -fill '#06070a' -colorize 52% \
        \( -size "$size" xc:black -fill white -draw "$card" \) -alpha off -compose CopyOpacity -composite \) -compose Over -composite \
        -stroke '#ffffff40' -strokewidth 2 -fill none -draw "$card" -quality 96 "jpg:$tmp"
    image="$out/Lucent-$size.jpg"
    mv -T -- "$tmp" "$image"
fi
printf 'Wybierz to tło w ustawieniach ekranu logowania i kliknij Zastosuj.\n%s\n' "$image"
if command -v dolphin >/dev/null; then dolphin --select "$image" & fi
unit=$(systemctl show display-manager.service -p Id --value 2>/dev/null || true)
modules=$(kcmshell6 --list 2>/dev/null || true)
case "$unit" in
    sddm*) match='kcm_sddm' ;;
    plasma*login*) match='kcm_plasma.*login' ;;
    *) match='kcm_(plasma.*login|sddm)' ;;
esac
module=$(awk -v pattern="^$match" '$1 ~ pattern {print $1; exit}' <<< "$modules")
if [[ -n "$module" ]]; then exec kcmshell6 "$module"; fi
printf 'Ustawienia systemowe → Ekran logowania. Menedżer: %s\n' "${unit:-?}"
