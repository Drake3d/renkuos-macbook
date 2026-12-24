#!/bin/bash
# SPDX-License-Identifier: MIT
# Counts the garbled answers of a MacBook's SPI keyboard on RenkuOS, on
# battery, with the charger, and under load. Switches the caps lock light
# about four times a second. Usage: bash run.sh [seconds per part, default 25]
# Results go next to this script.

seconds=${1:-25}
device=${2:-/dev/input/keyboard/spi/0}
case "$seconds" in ''|*[!0-9]*|0) echo "usage: run.sh [seconds]"; exit 1 ;; esac
here=$(cd "$(dirname "$0")" && pwd)
[ -e "$device" ] || { echo "$device not found"; exit 1; }
out="$here/result-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$out" || exit 1
tmp=$(mktemp -d /tmp/light.XXXXXX) || exit 1
cp "$here/capslight" "$tmp/" && chmod +x "$tmp/capslight" || exit 1
tag="light-$$"
pids=
stop_load() {
	[ -n "$pids" ] && kill $pids 2>/dev/null && wait $pids 2>/dev/null
	pids=
}
trap 'stop_load; rm -rf "$tmp"' EXIT
trap 'echo "stopped early"; exit 1' INT TERM

charger() {
	local f=$(find /dev/power/acpi_ac -type c 2>/dev/null | head -1)
	[ -n "$f" ] && head -c 1 "$f" | od -An -tu1 | tr -d ' '
}
start_load() {
	local i
	for ((i = 0; i < 8; i++)); do
		( while :; do :; done ) & pids="$pids $!"
	done
	( while :; do
		dd if=/dev/zero of="$tmp/file" bs=1048576 count=128 2>/dev/null
		sync
		dd if="$tmp/file" of=/dev/null bs=1048576 2>/dev/null
	done ) & pids="$pids $!"
}

parts=
part() { # name, what to do, [load]
	echo
	echo "=== $1"
	echo "    $2"
	echo "    Press Return when ready; it starts 3 seconds later."
	read -r _
	[ "$3" = load ] && start_load
	sleep 3
	logger "$tag begin $1"
	sleep 1
	local before=$(charger)
	local sent=$("$tmp/capslight" "$device" "$seconds" 2>&1)
	sleep 2
	logger "$tag end $1"
	stop_load
	echo "$1|$sent|$before|$(charger)" >> "$out/parts.txt"
	parts="$parts $1"
	echo "    Done."
}

echo "Turn caps lock off. Its light will blink by itself during each part."
part 1-battery-still "UNPLUG the charger. Then take your hands off."
part 2-battery-finger "Still unplugged. Keep one finger moving on the trackpad."
part 3-charger-still "PLUG IN the charger. Then take your hands off."
part 4-charger-finger "Plugged in. Keep one finger moving on the trackpad."
part 5-plug-in-and-out "Unplug and plug in the charger again and again, every 3 or 4 seconds. End with it plugged in."
part 6-load-still "Plugged in, hands off. The CPU and the disk are kept busy."
part 7-load-finger "Keep one finger moving on the trackpad, CPU and disk busy."
sleep 2
uname -a > "$out/system.txt"
cat /var/log/syslog.1 /var/log/syslog > "$out/syslog.txt" 2>/dev/null
bash "$here/count.sh" "$out" "$tag" | tee "$out/summary.txt"
echo
echo "Anything odd (keys, pointer, light)? Type it, then Return:"
read -r answer
echo "user notes: $answer" >> "$out/summary.txt"
sync
echo "Saved in $out"
