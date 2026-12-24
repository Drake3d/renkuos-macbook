#!/bin/sh
# Copyright 2026, the RenkuOS authors.
# SPDX-License-Identifier: MIT
#
# Checks on the build host with bfs_shell that BFS cleans up when it refuses a
# volume whose root directory is damaged, also when the block bitmap has been
# repaired just before: that transaction is still open then, and deleting the
# block cache with it panics. It may also be too large for a damaged log.
#
# usage: failed_mount_test.sh <bfs_shell> [<directory>]
# It works in, and then removes, a new directory in <directory> (default:
# $TMPDIR).
set -u
SH=${1:?usage: $0 <bfs_shell> [<directory>]}
W=$(mktemp -d "${2:-${TMPDIR:-/tmp}}/bfs_failed_mount_test.XXXXXX") || exit 1
trap 'rm -rf "$W"' EXIT
BS=1024			# block and inode size
fails=0
die() { echo "FAIL: $1"; exit 1; }
number() { # number <offset> <size>: a little endian number of the image
	od -An -v -tu1 -j "$1" -N "$2" "$W/img" | tr -s ' \n' '\n\n' \
		| awk 'NF { value += $1 * 256 ^ n++ } END { printf "%d", value }'
}
poke() { # poke <offset>: writes stdin there
	dd of="$W/img" bs=1 seek="$1" conv=notrunc 2>/dev/null || die "dd"
}
shell() { # shell <command>...: runs the commands, with the output in $W/out
	{ printf '%s\n' "$@"; echo quit; } | "$SH" "$W/img" >"$W/out" 2>&1
	status=$?
	[ $status -le 128 ] && ! grep -q 'FreeBlock' "$W/out" && return
	echo "FAIL: bfs_shell crashed"; fails=$((fails+1))
}
check() { # check <what> <pattern>: whether the output has the pattern
	if grep -Eq -- "$2" "$W/out"; then echo "ok: $1"
	else echo "FAIL: $1"; sed 's/^/	/' "$W/out"; fails=$((fails+1)); fi
}
checknot() { # checknot <what> <pattern>: whether the output lacks the pattern
	if ! grep -Eq -- "$2" "$W/out"; then echo "ok: $1"
	else echo "FAIL: $1"; sed 's/^/	/' "$W/out"; fails=$((fails+1)); fi
}

dd if=/dev/zero of="$W/img" bs=1048576 count=4 2>/dev/null || die "dd"
"$SH" --initialize "$W/img" Failed "block_size $BS" >/dev/null 2>&1 \
	|| die "initialize"

# disk_super_block is at 512; ag_shift, and root_dir
shift=$(number $((512 + 76)) 4)
group=$(number $((512 + 116)) 4)
start=$(number $((512 + 120)) 2)
root=$((((group << shift) + start) * BS))
[ "$(number $root 4)" = $((0x3bbe0ad9)) ] || die "root directory not found"
cp "$W/img" "$W/good" || die "cp"

# no inode magic
head -c 4 /dev/zero | poke $root
shell "ls /myfs"
check "damaged root directory is refused" 'could not create root node'

# The start of the block bitmap says that the bitmap and the log are free.
head -c 64 /dev/zero | poke $BS
shell "ls /myfs"
check "the block bitmap is repaired" 'log area was not reserved'
check "damaged root directory is refused after the repair" \
	'could not create root node'

# with the magic back, the volume is fine
printf '\331\012\276\073' | poke $root
shell "ls /myfs"
check "repaired root directory can be mounted" 'bfs: mounted'
checknot "the bitmap repair is on the disk" 'log area was not reserved'

# A log of two blocks (log_blocks.length) has no room for the bitmap repair.
# It starts and ends at 0 (log_start, and log_end).
cp "$W/good" "$W/img" || die "cp"
{ printf '\002\000'; head -c 16 /dev/zero; } | poke $((512 + 94))
head -c 64 /dev/zero | poke $BS
shell "ls /myfs"
check "volume with a tiny log can be mounted and unmounted" 'bfs: mounted'
check "the repair that does not fit is dropped" 'dropping a transaction'
head -c 4 /dev/zero | poke $root
shell "ls /myfs"
check "damaged root directory is refused with a tiny log" \
	'could not create root node'

echo "== result: $fails failure(s)"
exit $((fails != 0))
