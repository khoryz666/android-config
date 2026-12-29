#!/usr/bin/env bash
# Runs phone.sh against a fake adb, so no phone is needed.
set -euo pipefail
dir=$(mktemp -d); trap 'rm -rf "$dir"' EXIT
mkdir "$dir/bin"
cp "$(dirname "$0")/phone.sh" "$dir"
cat > "$dir/bin/adb" <<'ADB'
#!/usr/bin/env bash
echo "$*" >> "$LOG"
case "$*" in
*"list packages"*) printf 'package:%s\r\n' $PACKAGES ;;
*getprop*) printf '%s\r\n' "$MAKER" ;;
esac
ADB
chmod +x "$dir/bin/adb"
export PATH="$dir/bin:$PATH" LOG="$dir/log"
# remove.txt has no newline at its end, as some editors leave it.
echo 'system screen_off_timeout 60000 # one minute' > "$dir/settings.txt"
printf 'have.it\nneed.play\nneed.link https://example.org/a\n' > "$dir/apps.txt"
printf 'bloat.gone\nbloat.here' > "$dir/remove.txt"
run() { : > "$LOG"; PACKAGES=$1 MAKER=$2 bash "$dir/phone.sh" "$3" <<< $'\n\n\n'; }
logged() { grep -qF -- "$1" "$LOG" || { echo "missing: $1"; exit 1; }; }
not_logged() { ! grep -qF -- "$1" "$LOG" || { echo "unexpected: $1"; exit 1; }; }

[ "$(run 'have.it extra.app' Xiaomi read)" = extra.app ]
not_logged put; not_logged uninstall

run 'have.it bloat.here' Google apply > /dev/null
logged 'settings put system screen_off_timeout 60000'
logged 'uninstall --user 0 bloat.here'; not_logged bloat.gone
logged 'market://details?id=need.play'; logged 'https://example.org/a'; not_logged 'id=have.it'

not_logged push
echo 'Add your fingerprint' > "$dir/checklist.txt"; touch "$dir/home.lawnchairbackup"
run 'have.it' motorola apply > /dev/null
logged 'push home.lawnchairbackup'

if run 'have.it' Xiaomi apply > /dev/null; then echo "applied to a Xiaomi"; exit 1; fi
not_logged put
echo ok
