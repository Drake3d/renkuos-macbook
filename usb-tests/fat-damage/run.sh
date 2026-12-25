#!/bin/bash
# Tests what the FAT driver does with a damaged volume: first with the image
# file next to this script, then with the test stick (partition FATPULL), if it
# is plugged in. On the stick, only the folders pull* of the earlier test are
# deleted. Nothing is formatted.
# Usage: bash run.sh [build number]
HERE=$(cd "$(dirname "$0")" && pwd); WANT=${1:-4029}; M=/boot/home/fatdamage-mnt; T=/boot/home/fatdamage-tmp
OUT=/boot/home/fatdamage-result.txt; : > $OUT; fails=0
say() { echo "$*"; echo "$*" >> $OUT; }
bad() { say "FAIL: $*"; fails=$((fails+1)); }
save() { sync; cp $OUT "$HERE/result.txt" 2>/dev/null; cp /var/log/syslog "$HERE/syslog.txt" 2>/dev/null; sync; }
stop() { say "STOPPED: $*"; save; exit 1; }
txt() { dd if="$1" bs=512 skip=0 count=1 2>/dev/null | dd bs=1 skip=$2 count=$3 2>/dev/null | tr -d '\0\n '; }
older() { # counts the readable files of the undamaged folder
	good=0; for i in $(seq 200); do case "$(cat $M/keep/k$i $M/small/a_long_file_name_$i 2>/dev/null)" in hello|"file $i") good=$((good+1));; esac; done
}
refused() { # <name> <command...>
	name=$1; shift; if "$@" > /dev/null 2>&1; then bad "$name was not refused"; else no=$((no+1)); fi
}
check() { # <name> <device or image>
	mount -t fat "$2" $M || { bad "$1: cannot mount it"; return; }
	older; before=$good; say "$1: $before of 200 older files are right before the test"; save
	F=$(ls -d $M/keep/k9 $M/small/a_long_file_name_9 2>/dev/null | head -1)
	cp $T/data $M/copied-before.bin || bad "$1: copy"
	exec 5>>"$F"; rm -rf $M/pull* > $T/rm 2>&1; say "$1: deleting the damaged folders gave $(wc -l < $T/rm) errors, and the system still runs"
	if mkdir $M/probe 2>/dev/null; then
		rmdir $M/probe; exec 5>&-; [ "$1" = image ] && bad "$1: the damage was not noticed" || say "$1: no damage was found, so nothing was refused"
	else
		no=0
		refused "writing to an open file" bash -c 'echo more >&5'; exec 5>&-
		refused "creating a file" touch $M/new; refused "changing a file" bash -c "echo x >> '$F'"; refused "replacing a file" cp $T/data "$F"
		refused "renaming" mv "$F" $M/renamed; refused "deleting" rm -f "$F"; refused "chmod" chmod 444 "$F"
		say "$1: $no of 7 kinds of changes were refused"
	fi
	unmount $M || bad "$1: unmount"
	mount -t fat "$2" $M || { bad "$1: cannot mount it again"; return; }
	older; say "$1: mounted again, $good of 200 older files are right"; [ $good = $before ] || bad "$1: older files"
	cmp -s $T/data $M/copied-before.bin && say "$1: the file copied before the damage was found is right" || bad "$1: the file copied before"
	unmount $M || bad "$1: unmount"; save
}

say "RenkuOS $(uname -v), $(date)"
uname -v | grep -q "$WANT" || stop "this is not build $WANT"
mkdir -p $M $T; unmount $M 2>/dev/null; dd if=/dev/urandom of=$T/data bs=1M count=10 2>/dev/null
gzip -dc "$HERE/damaged.img.gz" > $T/damaged.img || stop "cannot unpack the image"
check image $T/damaged.img
for v in /FATPULL /FATPULL1; do unmount $v 2>/dev/null; done
P=; for d in $(find /dev/disk/usb ! -type d ! -name raw 2>/dev/null); do
	case "$(txt $d 43 7)/$(txt $d 71 7)" in FATPULL/*|*/FATPULL) P=$d;; esac
done
if [ -n "$P" ]; then say "stick: $P"; check stick $P; else say "stick: no partition named FATPULL, skipped"; fi
rmdir $M; rm -rf $T
if [ $fails = 0 ]; then say "RESULT: all passed"; else say "RESULT: $fails failure(s)"; fi
save
