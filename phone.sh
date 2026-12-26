#!/usr/bin/env -S nix shell nixpkgs#android-tools -c bash
# shellcheck shell=bash
# phone.sh read    list apps on the phone that no list here has. Changes nothing.
# phone.sh apply   make the phone match common/ plus pixel/, motorola/ or grapheneos/.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

# adb would otherwise swallow the list a loop is reading.
on_phone() { adb shell "$@" < /dev/null; }

# lines <file>...: without comments and blank lines; a missing file is empty.
lines() { cat -- "$@" 2> /dev/null | sed 's/[[:space:]]*#.*//; /^[[:space:]]*$/d' || true; }

packages() { on_phone pm list packages --user 0 "$@" | tr -d '\r' | sed 's/^package://' | sort; }

has() { grep -qxF -- "$1" <<< "$installed"; }

adb get-state > /dev/null || { echo "Turn on USB debugging and accept the prompt on the phone."; exit 1; }

case "${1:-}" in
read)
    apps=$(packages -3)
    comm -23 - <(lines common/apps.txt ./*/apps.txt | awk '{print $1}' | sort -u) <<< "$apps"
    ;;
apply)
    installed=$(packages)
    if has app.grapheneos.apps; then version=grapheneos
    else
        case "$(on_phone getprop ro.product.manufacturer | tr -d '\r')" in
        Google) version=pixel ;;
        motorola) version=motorola ;;
        *) echo "This is not a Pixel, a Motorola or GrapheneOS. Nothing changed."; exit 1 ;;
        esac
    fi
    echo "Version: $version"

    while read -r namespace key value; do
        on_phone settings put "$namespace" "$key" "$value" || echo "Refused: $namespace $key"
    done < <(lines common/settings.txt "$version/settings.txt")

    # For this user only: `cmd package install-existing <package>` brings it back.
    while read -r package; do
        if has "$package"; then on_phone pm uninstall --user 0 "$package" || echo "Kept: $package"; fi
    done < <(lines "$version/remove.txt")

    while read -r package link <&3; do
        has "$package" && continue
        on_phone am start -a android.intent.action.VIEW -d "'${link:-market://details?id=$package}'" > /dev/null \
            || echo "Could not open the page of $package"
        read -rp "Install $package on the phone, then press Enter. "
    done 3< <(lines common/apps.txt "$version/apps.txt")
    echo "Install these by hand"
    lines private.txt
    echo "Done. The steps left are in README.md."
    ;;
*) sed -n '3,4s/^# //p' "${BASH_SOURCE[0]}"; exit 1 ;;
esac
