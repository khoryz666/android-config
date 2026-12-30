#!/usr/bin/env -S nix shell nixpkgs#android-tools -c bash
# shellcheck shell=bash
# phone.sh read    list apps on the phone that are not in apps.txt. Changes nothing.
# phone.sh apply   make a Pixel match the lists here, then walk the checklist.
# nixos-config runs apply from Settings > Set up phone.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

# adb would otherwise swallow the list a loop is reading.
on_phone() { adb shell "$@" < /dev/null; }

# lines <file>...: without comments and blank lines; a missing file is empty.
# awk also ends a last line that has no newline, which `read` would drop.
lines() { cat -- "$@" 2> /dev/null | sed 's/[[:space:]]*#.*//' | awk NF || true; }

packages() { on_phone pm list packages --user 0 "$@" | tr -d '\r' | sed 's/^package://' | sort; }

has() { grep -qxF -- "$1" <<< "$installed"; }

case "${1:-}" in
read|apply) ;;
*) sed -n '3,4s/^# //p' "${BASH_SOURCE[0]}"; exit 1 ;;
esac

adb get-state > /dev/null || { echo "Turn on USB debugging on the phone, plug it in and tap Allow. README.md says where. Then do this again."; exit 1; }

case "$1" in
read)
    apps=$(packages -3)
    comm -23 - <(lines apps.txt | awk '{print $1}' | sort -u) <<< "$apps"
    ;;
apply)
    [ "$(on_phone getprop ro.product.manufacturer | tr -d '\r')" = Google ] \
        || { echo "This is not a Pixel. Nothing changed."; exit 1; }
    installed=$(packages)

    while read -r namespace key value; do
        on_phone settings put "$namespace" "$key" "$value" || echo "Refused: $namespace $key"
    done < <(lines settings.txt)

    # For this user only: `cmd package install-existing <package>` brings it back.
    while read -r package; do
        if has "$package"; then on_phone pm uninstall --user 0 "$package" || echo "Kept: $package"; fi
    done < <(lines remove.txt)

    # Read whole first, to say how many are left.
    mapfile -t apps < <(lines apps.txt | while read -r package link; do has "$package" || echo "$package $link"; done)
    n=0
    while read -r package link <&3; do
        [ -n "$package" ] || continue
        n=$((n + 1))
        on_phone am start -a android.intent.action.VIEW -d "'${link:-market://details?id=$package}'" > /dev/null \
            || echo "Could not open the page of $package"
        read -rp "App $n of ${#apps[@]}: install $package on the phone, then press Enter. "
    done 3< <(printf '%s\n' "${apps[@]}")

    copied=
    if [ ! -e home.lawnchairbackup ]; then
        echo "There is no home.lawnchairbackup here, so arrange the home screen by hand. README.md says how to save it."
    elif adb push home.lawnchairbackup /sdcard/Download/; then
        copied=1
    else
        echo "Could not copy home.lawnchairbackup to the phone, so arrange the home screen by hand."
    fi

    mapfile -t items < <(lines checklist.txt | if [ -n "$copied" ]; then cat; else sed '/^Restore the home screen/d'; fi)
    for n in "${!items[@]}"; do
        read -rp "$((n + 1)) of ${#items[@]}: ${items[n]} "
    done
    echo "Done"
    ;;
*) sed -n '3,4s/^# //p' "${BASH_SOURCE[0]}"; exit 1 ;;
esac
