#!/bin/sh
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo '管理者権限で実行してください。' >&2
    exit 1
fi
source_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cursor_source=${1:-}
theme_dir=/usr/share/sddm/themes/latte-glass
config_file=/etc/sddm.conf.d/zz-latte-glass.conf
cursor_dir=/usr/share/icons/catppuccin-latte-lavender-cursors
backup_dir=/var/backups/sddm-latte-glass/$(date +%Y%m%d-%H%M%S)

for file in Main.qml metadata.desktop theme.conf assets/background-fhd.jpg; do
    test -r "$source_dir/latte-glass/$file"
done
test -r "$source_dir/theme.conf"
if [ ! -d "$cursor_dir" ]; then
    test -n "$cursor_source"
    test -r "$cursor_source/manifest.hl"
    test -d "$cursor_source/cursors"
fi

install -d -m 700 "$backup_dir"
for path in "$config_file" /etc/sddm.conf.d/theme.conf "$theme_dir"; do
    if [ -e "$path" ]; then
        cp -a -- "$path" "$backup_dir/$(basename -- "$path")"
    fi
done
install -d -o root -g root -m 755 "$theme_dir" "$theme_dir/assets" /etc/sddm.conf.d
for file in Main.qml metadata.desktop theme.conf assets/background-fhd.jpg; do
    install -o root -g root -m 644 "$source_dir/latte-glass/$file" "$theme_dir/$file"
done
if [ ! -d "$cursor_dir" ]; then
    cp -a --no-preserve=ownership -- "$cursor_source" "$cursor_dir"
    chown -R root:root "$cursor_dir"
fi
runuser -u sddm -- test -r "$theme_dir/Main.qml"
runuser -u sddm -- test -r "$theme_dir/assets/background-fhd.jpg"
runuser -u sddm -- test -r "$cursor_dir/cursors/left_ptr"
# Activate only after the theme and its assets are completely installed and readable.
install -o root -g root -m 644 "$source_dir/theme.conf" "$config_file"
printf 'SDDM Latte Glass installed. Backup: %s\n' "$backup_dir"
printf 'The new theme will appear at the next login screen.\n'
