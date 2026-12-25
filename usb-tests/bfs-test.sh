#!/bin/bash
# Tests the two BFS fixes on RenkuOS, on the stick with the partitions
# BFSTEST1 to BFSTEST4. Everything on those four is overwritten; nothing else
# is written to. Usage: bash run.sh [build number]
cd "$(dirname "$0")" || exit 1
HERE=$PWD; WANT=${1:-4026}; OUT=$HERE/result.txt; M=/boot/home/bfstest-mnt; T=/boot/home/bfstest-tmp
: > "$OUT"; fails=0
say() { echo "$*"; echo "$*" >> "$OUT"; sync; }
bad() { say "FAIL: $*"; fails=$((fails+1)); }
stop() { say "STOPPED: $*"; exit 1; }
threads() { ps -a | grep -c 'bfs log flushe[r]'; }
txt() { dd if="$1" bs=512 skip=$2 count=1 2>/dev/null | dd bs=1 skip=$3 count=$4 2>/dev/null | tr -d '\0\n '; }

# The BFSTEST number of a partition: FAT label, BFS name, or our image
number() {
	case "$(txt $1 0 0 16)" in
		BFSLEAK-magic|BFSLEAK-shortgoo*) echo 2; return;;
		BFSLEAK-noreserv*) echo 3; return;;
		BFSLEAK-shortlog*) echo 4; return;;
	esac
	case "$(txt $1 0 71 11)" in BFSTEST[1-4]) txt $1 0 78 1; return;; esac
	case "$(txt $1 1 0 11)" in BFSTEST[1-4]) txt $1 1 7 1; return;; esac
}
release() { for n in 1 2 3 4; do unmount /BFSTEST$n 2>/dev/null; done; unmount /LeakTest 2>/dev/null; unmount $M 2>/dev/null; }
put() { dd if="$HERE/lk-$1.img" of=$2 bs=65536 2>/dev/null || stop "cannot write to $2"; }

say "RenkuOS $(uname -v), $(date)"
uname -v | grep -q "$WANT" || stop "this is not build $WANT; the damaged volumes could panic it"
mkdir -p $M $T; release; sleep 1; release
P1=; P2=; P3=; P4=
for d in $(find /dev/disk -type c ! -name raw; find /dev/disk -type b ! -name raw); do
	n=$(number $d); [ -n "$n" ] || continue
	eval "o=\$P$n"; [ -z "$o" ] || stop "BFSTEST$n found twice: $o and $d"
	eval "P$n=$d"; say "BFSTEST$n is $d"
done
[ -n "$P1" ] && [ -n "$P2" ] && [ -n "$P3" ] && [ -n "$P4" ] || stop "not all four partitions found"

healthy() { # healthy <round>: copy, unmount, mount again, compare
	mount -t bfs $P1 $M || { bad "round $1: healthy volume not mounted"; return; }
	rm -rf $M/data; mkdir $M/data; cp $LIST $M/data/ || bad "round $1: copy"
	mkdir $M/data/small; for i in $(seq 500); do echo "file $1 $i" > $M/data/small/$i; done
	unmount $M || bad "round $1: unmount"
	mount -t bfs $P1 $M || { bad "round $1: not mounted again"; return; }
	same=0; for f in $LIST; do cmp -s $f $M/data/${f##*/} && same=$((same+1)); done
	small=0; for i in $(seq 500); do [ "$(cat $M/data/small/$i 2>/dev/null)" = "file $1 $i" ] && small=$((small+1)); done
	checkfs -c $M > $T/check 2>&1; c=$?
	say "round $1: $same of $COUNT big and $small of 500 small files identical, checkfs exit $c"
	[ $same = $COUNT ] && [ $small = 500 ] && [ $c = 0 ] || { bad "round $1"; tail -8 $T/check >> "$OUT"; }
	unmount $M || bad "round $1: last unmount"
}
refused() { # refused <image> <partition> <fresh copies> <mounts of each>
	before=$(threads); r=0; m=0
	for a in $(seq $3); do
		put $1 $2
		for b in $(seq $4); do
			if mount -t bfs $2 $M 2>/dev/null; then m=$((m+1)); unmount $M; else r=$((r+1)); fi
		done
	done
	after=$(threads); say "$1: refused $r, mounted $m, journal threads $before -> $after"
	[ $m = 0 ] && [ $after -le $before ] || bad "$1"
}

# about 300 MB of packages
LIST=; size=0; COUNT=0
for f in /boot/system/packages/*.hpkg; do
	s=$(stat -c %s $f); [ $((size + s)) -gt ${BFSTEST_BYTES:-300000000} ] && continue
	size=$((size + s)); LIST="$LIST $f"; COUNT=$((COUNT+1))
done
say "using $COUNT files, $((size / 1000000)) MB"
mkfs -q -t bfs $P1 BFSTEST1 > $T/mkfs 2>&1 || { cat $T/mkfs; stop "cannot format BFSTEST1"; }
sleep 2; release
healthy 1
refused magic $P2 1 50
refused noreserve $P3 10 5
refused shortlog $P4 10 5
put shortgood $P2; ok=0
for i in 1 2 3 4 5; do mount -t bfs $P2 $M && sleep 3 && unmount $M && ok=$((ok+1)); done
say "shortgood: mounted and unmounted $ok of 5"; [ $ok = 5 ] || bad shortgood
healthy 2

# leave the stick harmless
for n in 2 3 4; do eval "p=\$P$n"; mkfs -q -t bfs $p BFSTEST$n > $T/mkfs 2>&1 || bad "cannot format BFSTEST$n"; done
sleep 2; release; rmdir $M; rm -rf $T
cp /var/log/syslog "$HERE/syslog.txt" 2>/dev/null
say "USB lines in the log: $(grep -cE 'recovered halted' /var/log/syslog) stalls recovered, $(grep -cE 'unsuccessful command|could not set the dequeue' /var/log/syslog) failed recoveries, $(grep -cE 'usb_disk: .*(failed|retrying)' /var/log/syslog) failed transfers"
if [ $fails = 0 ]; then say "RESULT: all passed"; else say "RESULT: $fails failure(s)"; fi
