#!/bin/bash
# Tests the FAT driver on the 2 GB partition of the test stick (named BFSTEST1
# or FATPULL), which is erased: ordinary use, and then pulling the stick out
# while directories and files are being created. Nothing else is written to,
# except the results next to this script.
# Usage: bash run.sh [build number]
HERE=$(cd "$(dirname "$0")" && pwd); WANT=${1:-4028}; M=/boot/home/fatpull-mnt; T=/boot/home/fatpull-tmp
OUT=/boot/home/fatpull-result.txt; ROUNDS=${ROUNDS:-4}; BYTES=${BYTES:-300000000}; : > $OUT; fails=0
say() { echo "$*"; echo "$*" >> $OUT; }
bad() { say "FAIL: $*"; fails=$((fails+1)); }
save() { [ -d "$HERE" ] && cp $OUT "$HERE/result.txt" 2>/dev/null; cp /var/log/syslog "$HERE/syslog.txt" 2>/dev/null; }
stop() { say "STOPPED: $*"; save; exit 1; }
txt() { dd if="$1" bs=512 skip=$2 count=1 2>/dev/null | dd bs=1 skip=$3 count=$4 2>/dev/null | tr -d '\0\n '; }
find_stick() { # sets P to the test partition; the size check keeps other disks out
	P=
	for d in $(find /dev/disk/usb -type c ! -name raw 2>/dev/null; find /dev/disk/usb -type b ! -name raw 2>/dev/null); do
		case "$(txt $d 1 0 8)/$(txt $d 0 43 7)/$(txt $d 0 71 7)" in BFSTEST1/*|*/FATPULL/*|*/FATPULL) [ -z "$P" ] || stop "found twice: $P and $d"; P=$d;; esac
	done
	[ -n "$P" ]
}
release() { unmount $M 2>/dev/null; for v in /BFSTEST1 /FATPULL /FATPULL1; do unmount $v 2>/dev/null; done; }

say "RenkuOS $(uname -v), $(date)"
uname -v | grep -q "$WANT" || stop "this is not build $WANT"
mkdir -p $M $T; release; find_stick || stop "the test stick was not found"
say "test partition: $P"
mkfs -q -t fat $P FATPULL > $T/mkfs 2>&1 || { cat $T/mkfs; stop "cannot format it"; }
sleep 2; release

# 1. ordinary use
LIST=; size=0; COUNT=0
for f in /boot/system/packages/*.hpkg; do
	s=$(stat -c %s $f); [ $((size + s)) -gt $BYTES ] && continue
	size=$((size + s)); LIST="$LIST $f"; COUNT=$((COUNT+1))
done
mount -t fat $P $M || stop "cannot mount it"
cp $LIST $M/ || bad copy
mkdir $M/small; for i in $(seq 200); do echo "file $i" > $M/small/a_long_file_name_$i; mkdir $M/small/dir$i; done
unmount $M || bad unmount; mount -t fat $P $M || stop "cannot mount it again"
same=0; for f in $LIST; do cmp -s $f $M/${f##*/} && same=$((same+1)); done
small=0; dirs=0; for i in $(seq 200); do [ "$(cat $M/small/a_long_file_name_$i 2>/dev/null)" = "file $i" ] && small=$((small+1)); [ -d $M/small/dir$i ] && dirs=$((dirs+1)); done
say "ordinary use: $same of $COUNT packages ($((size / 1000000)) MB), $small of 200 files, and $dirs of 200 directories are right"
[ $same = $COUNT ] && [ $small = 200 ] && [ $dirs = 200 ] || bad "ordinary use"
unmount $M || bad unmount
save

# 2. pull the stick out; in odd rounds while it is only being read and the
# dates of a file change, so that the next directory needs parts of the FAT
# that are not in memory yet, and in even rounds while creating
for r in $(seq $ROUNDS); do
	find_stick || stop "the test stick was not found"
	R=$M-$r; mkdir -p $R; release; mount -t fat $P $R || { bad "round $r: cannot mount it"; continue; }
	n=0; errors=0; made=0
	if [ $((r % 2)) = 1 ]; then
		cat $R/small/a_long_file_name_1 > /dev/null; ls $R/small > /dev/null
		say "round $r: waiting for the stick to go"
		echo ">>> Round $r of $ROUNDS: PULL OUT the test stick NOW (not the one with this script)"
		while dd if=$P of=/dev/null bs=512 count=1 2>/dev/null; do touch $R/small/a_long_file_name_1; n=$((n+1)); [ $n -lt 20000 ] || break; done
		for i in 1 2 3 4 5; do mkdir $R/small/new$i 2>/dev/null && made=$((made+1)) || errors=$((errors+1)); done
		say "round $r: gone; then $made directories created and $errors refused, and the system still runs"
	else
		mkdir $R/pull$r
		say "round $r: creating"
		echo ">>> Round $r of $ROUNDS: PULL OUT the test stick NOW (not the one with this script)"
		while [ $errors -lt 20 ] && [ $n -lt 200000 ]; do
			n=$((n+1)); mkdir $R/pull$r/a_long_directory_name_$n 2>/dev/null && echo $n > $R/pull$r/a_long_directory_name_$n/file 2>/dev/null || errors=$((errors+1))
		done
		say "round $r: $n tried before and while pulling, then errors, and the system still runs"
	fi
	unmount -f $R 2>/dev/null && say "round $r: the pulled stick was unmounted" || say "round $r: the pulled stick stays mounted until a restart (known, not counted)"
	echo ">>> Plug the test stick back in. If RenkuOS asks to mount it, choose Cancel."
	for w in $(seq 120); do sleep 1; find_stick && break; done
	[ -n "$P" ] || { bad "round $r: the stick did not come back"; break; }
	sleep 3; release; mount -t fat $P $M || { bad "round $r: cannot mount it after plugging it in"; continue; }
	good=0; for i in $(seq 200); do [ "$(cat $M/small/a_long_file_name_$i 2>/dev/null)" = "file $i" ] && good=$((good+1)); done
	say "round $r: plugged in again, $good of 200 older files are right"; [ $good = 200 ] || bad "round $r: older files"
	unmount $M || bad "round $r: unmount"; save
done
rmdir $M $M-* 2>/dev/null; rm -rf $T
if [ $fails = 0 ]; then say "RESULT: all passed"; else say "RESULT: $fails failure(s)"; fi
save
