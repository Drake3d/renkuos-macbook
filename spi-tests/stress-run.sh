#!/bin/bash
# SPDX-License-Identifier: MIT
# Stress run for the SPI keyboard and trackpad of a MacBook, on RenkuOS.
# Usage: bash run.sh [minutes per phase, default 5]
# You type and use the trackpad; the script loads the CPUs and the disk and
# then counts the SPI errors in the syslog. Results go next to this script.

minutes=${1:-5}
case "$minutes" in ''|*[!0-9]*|0) echo "usage: run.sh [minutes]"; exit 1 ;; esac
here=$(cd "$(dirname "$0")" && pwd)
out="$here/result-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$out" || exit 1
cpus=$(sysinfo -cpu 2>/dev/null | grep -cE '^CPU #')
[ "$cpus" -ge 4 ] || cpus=4
tag="spitest-$$"
tmp=$(mktemp -d /tmp/spitest.XXXXXX) || exit 1
pids=

stop_load() {
	[ -n "$pids" ] && kill $pids 2>/dev/null
	[ -n "$pids" ] && wait $pids 2>/dev/null
	pids=
}
cleanup() { stop_load; rm -rf "$tmp"; }
trap cleanup EXIT
trap 'echo "stopped early"; exit 1' INT TERM

cpu_load() {
	local i
	for ((i = 0; i < cpus * 2; i++)); do
		( while :; do :; done ) &
		pids="$pids $!"
	done
}
disk_load() {
	( while :; do
		dd if=/dev/zero of="$tmp/file" bs=1048576 count=128 2>/dev/null
		sync
		dd if="$tmp/file" of=/dev/null bs=1048576 2>/dev/null
	done ) &
	pids="$pids $!"
}

phase() { # name
	logger "$tag begin $1"
	echo
	echo "=== Phase $1: $minutes minute(s)."
	echo "    Keep typing in a text editor and moving, tapping and scrolling"
	echo "    on the trackpad. Hold a key down now and then."
	sleep $((minutes * 60))
	logger "$tag end $1"
}

{
	uname -a
	sysinfo -cpu 2>/dev/null | head -5
	echo "minutes per phase: $minutes, CPUs: $cpus"
} > "$out/system.txt" 2>&1
listdev > "$out/listdev.txt" 2>&1

phase idle
cpu_load
phase cpu
disk_load
phase cpu+disk
stop_load
sleep 3

cat /var/log/syslog.1 /var/log/syslog > "$out/syslog.txt" 2>/dev/null

errors='still busy|transfer timed out|receive overrun|read failed|write failed|no reply to command|dropped bad|unexpected status|bad trackpad report|short trackpad report'
{
	cat "$out/system.txt"
	for p in idle cpu cpu+disk; do
		if ! grep -aqF "$tag begin $p" "$out/syslog.txt" \
			|| ! grep -aqF "$tag end $p" "$out/syslog.txt"; then
			echo "phase $p: NOT USABLE, its markers are missing from the syslog"
			continue
		fi
		awk -v b="$tag begin $p" -v e="$tag end $p" '
			{ n = length($0) }
			index($0, b) && substr($0, index($0, b) + length(b)) !~ /^\+/ { on = 1; next }
			index($0, e) && substr($0, index($0, e) + length(e)) !~ /^\+/ { on = 0 }
			on' "$out/syslog.txt" > "$out/phase-$p.txt"
		echo "phase $p: $(grep -a -E 'pch_spi|apple_spi' "$out/phase-$p.txt" \
			| grep -acE "$errors") SPI error line(s)"
	done
	echo "--- SPI error lines in the whole log, boot included"
	grep -aE 'pch_spi|apple_spi' "$out/syslog.txt" | grep -aE "$errors" | tail -40
} > "$out/summary.txt"
sync

echo
cat "$out/summary.txt"
echo
echo "Did any key stick, repeat or get lost, or the pointer jump or freeze?"
echo "Write it down here (Return to finish):"
read -r answer
echo "user notes: $answer" >> "$out/summary.txt"
sync
echo "Saved in $out. Bring the USB drive back to the Mac."
