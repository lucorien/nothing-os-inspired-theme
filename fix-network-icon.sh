#!/usr/bin/env bash
# Nothing Mono 0.2.0–0.2.2. Leave all network services and settings alone.
set -euo pipefail
die() { printf '%s\n' "$*" >&2; exit 1; }
(( EUID != 0 )) || die 'Uruchom na swoim koncie, bez sudo.'
(( $# == 0 )) || die 'Użycie: bash fix-network-icon.sh'
data="${XDG_DATA_HOME:-$HOME/.local/share}"
state="${XDG_STATE_HOME:-$HOME/.local/state}"
[[ "$data" == /* && "$data" != / && "$state" == /* && "$state" != / ]] ||
    die 'Nieprawidłowa ścieżka katalogu XDG.'
theme="$data/icons/NothingMono"
file="$theme/scalable/places/network.svg"
[[ -f "$theme/index.theme" ]] || die "Nie znaleziono zestawu Nothing Mono w $theme."
for dir in "$theme" "$theme/scalable" "$theme/scalable/places" "$file"; do
    [[ ! -L "$dir" ]] || die "Dowiązanie symboliczne. Pozostawiam bez zmian: $dir"
done
if [[ ! -e "$file" ]]; then
    printf '%s\n' 'Brak kolidującej ikony. Poprawka nie jest potrzebna.'
    exit 0
fi
expected=877971e69180fc1811df265ded2f962517c47193cd0c72aa580669db1bfb38be
[[ -f "$file" && -O "$file" ]] || die "Nie zmieniam pliku: $file"
actual="$(sha256sum < "$file")"
[[ "${actual%% *}" == "$expected" ]] ||
    die "Ta ikona różni się od oryginału Nothing Mono. Pozostawiam ją bez zmian: $file"
mkdir -p -- "$state/nothing-inspired"
backup="$(mktemp -d -- "$state/nothing-inspired/network.XXXXXXXX")"
mv -T -- "$file" "$backup/network.svg"
printf 'Kopia ikony: %s\n' "$backup/network.svg"
touch -m -- "$theme"
printf '%s\n' 'Gotowe. Wyloguj się z KDE i zaloguj ponownie, aby odświeżyć ikony.'
