#!/bin/bash
# SPDX-License-Identifier: MIT
# Test of RenkuOS PR #1791 on a FAT32 volume.
# Usage: bash fat-test.sh "/VOLUME NAME"
# Works only in its own folder on the volume, and mounts the volume
# read-only for a moment. Unmount failures stop the test; nothing is forced.

vol=${1%/}
[ -n "$vol" ] && [ -d "$vol" ] || { echo "usage: bash fat-test.sh \"/VOLUME NAME\""; exit 1; }
info=$(df "$vol")
fs=$(echo "$info" | sed -n 's/^ *File System: //p')
dev=$(echo "$info" | sed -n 's/^ *Device: //p')
case "$fs" in fat*|dos*) ;; *) echo "$vol is \"$fs\", not FAT"; exit 1 ;; esac
case "$dev" in /dev/disk/*) ;; *) echo "no device found for $vol"; exit 1 ;; esac

log=$HOME/fat-test-result.txt
dir=fat1791-test
ro=/fat1791-ro
fails=0
say() { echo "$*" | tee -a "$log"; }
content() { # what, file, expected text
	if [ "$(cat "$2" 2>&1)" = "$3" ]; then
		say "  ok    $1"
	else
		say "  WRONG $1: contains \"$(head -c 80 "$2" 2>&1)\""; fails=$((fails + 1))
	fi
}
refused() { # what, command...
	local what=$1 message; shift
	if message=$("$@" 2>&1); then
		say "  WRONG $what: was not refused"; fails=$((fails + 1))
	else
		say "  ok    $what refused: ${message##*: }"
	fi
}
redirect() { ( echo changed > "$1" ) ; }

cd "$HOME" || exit 1
: > "$log"
say "$(uname -a)"
say "$vol, $fs, $dev"

[ -e "$vol/$dir" ] && { echo "$vol/$dir exists already; delete it first"; exit 1; }
mkdir "$vol/$dir" || exit 1
echo changed > /tmp/fat1791-new

say "1. Normal file"
echo original > "$vol/$dir/normal"
content "written" "$vol/$dir/normal" original
echo second > "$vol/$dir/normal"
content "overwritten with >" "$vol/$dir/normal" second
cp /tmp/fat1791-new "$vol/$dir/normal"
content "overwritten with cp" "$vol/$dir/normal" changed

say "2. File with the read-only attribute"
echo original > "$vol/$dir/protected"
chmod a-w "$vol/$dir/protected"
refused "overwrite with >" redirect "$vol/$dir/protected"
refused "overwrite with cp" cp /tmp/fat1791-new "$vol/$dir/protected"
content "contents kept" "$vol/$dir/protected" original

say "3. Volume mounted read-only"
echo original > "$vol/$dir/readonly-mount"
sync
if ! unmount "$vol"; then
	say "  could not unmount $vol; close what uses it and start again"; exit 1
fi
mkdir -p "$ro"
if mount -ro -t fat "$dev" "$ro"; then
	refused "overwrite with cp" cp /tmp/fat1791-new "$ro/$dir/readonly-mount"
	refused "overwrite with >" redirect "$ro/$dir/readonly-mount"
	content "contents kept" "$ro/$dir/readonly-mount" original
	unmount "$ro" || say "  could not unmount $ro"
	rmdir "$ro"
else
	say "  WRONG could not mount $dev read-only"; fails=$((fails + 1))
fi

# back as it was
mkdir -p "$vol"
if mount -t fat "$dev" "$vol"; then
	content "contents kept after mounting again" "$vol/$dir/readonly-mount" original
	chmod u+w "$vol/$dir/protected"
	rm -r "$vol/$dir"
else
	say "  mount $vol again from Tracker, then delete $dir on it"
fi
rm -f /tmp/fat1791-new
[ $fails = 0 ] && say "RESULT: all passed" || say "RESULT: $fails wrong"
[ -w "$vol" ] && cp "$log" "$vol/" && sync
echo "Saved in $log and on $vol"
