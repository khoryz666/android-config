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
push*) exit "${PUSH:-0}" ;;
esac
ADB
chmod +x "$dir/bin/adb"
export PATH="$dir/bin:$PATH" LOG="$dir/log"
# remove.txt has no newline at its end, as some editors leave it.
echo 'system screen_off_timeout 60000 # one minute' > "$dir/settings.txt"
printf 'have.it\nneed.play\nneed.link https://example.org/a\n' > "$dir/apps.txt"
printf 'bloat.gone\nbloat.here' > "$dir/remove.txt"
# run <packages> <maker> <command> [times Enter is pressed]: fails when asked more often than that.
run() { : > "$LOG"; PACKAGES=$1 MAKER=$2 bash "$dir/phone.sh" "$3" < <(printf '\n%.0s' $(seq "${4:-4}")); }
logged() { grep -qF -- "$1" "$LOG" || { echo "missing: $1"; exit 1; }; }
not_logged() { ! grep -qF -- "$1" "$LOG" || { echo "unexpected: $1"; exit 1; }; }

[ "$(run 'have.it extra.app' Xiaomi read)" = extra.app ]
not_logged put; not_logged uninstall

run 'have.it bloat.here' Google apply > /dev/null
logged 'settings put system screen_off_timeout 60000'
logged 'uninstall --user 0 bloat.here'; not_logged bloat.gone
logged 'market://details?id=need.play'; logged 'https://example.org/a'; not_logged 'id=have.it'

# The restore is only asked for when the backup is on the phone.
all='have.it need.play need.link'
{ grep '^Restore the home screen' "$(dirname "$0")/checklist.txt"; echo 'Add your fingerprint'; } > "$dir/checklist.txt"
run "$all" Google apply 1 | grep 'There is no home.lawnchairbackup' > /dev/null
not_logged push
touch "$dir/home.lawnchairbackup"
PUSH=1 run "$all" Google apply 1 | grep 'Could not copy home.lawnchairbackup' > /dev/null
run "$all" Google apply 2 > /dev/null
logged 'push home.lawnchairbackup'
if run "$all" Google apply 1 > /dev/null; then echo "did not ask for the restore"; exit 1; fi

if run 'have.it' motorola apply > /dev/null; then echo "applied to a Motorola"; exit 1; fi
not_logged put

: > "$LOG"
if bash "$dir/phone.sh" > "$dir/usage"; then echo "accepted missing command"; exit 1; fi
grep -q 'phone.sh read' "$dir/usage"
not_logged get-state
echo ok
