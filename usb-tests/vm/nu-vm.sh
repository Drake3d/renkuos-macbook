#!/bin/bash
export HOME=/boot/home PATH=/bin:/boot/system/bin
{ sleep 15; mkdir -p /LK; D=; for d in $(find /dev/disk -name raw); do case "$(dd if=$d bs=32 count=1 2>/dev/null | head -1 | tr -d '\0')" in BFSUSE*) D=$d;; esac; done; echo "disk $D"
mkfs -q -t bfs $D Use >/dev/null 2>&1 && echo "mkfs ok"; sleep 2; unmount /Use 2>/dev/null
mount -t bfs $D /LK && echo mounted; S=/boot/home/s; mkdir -p $S; dd if=/dev/urandom of=$S/big bs=1M count=20 2>/dev/null
for i in $(seq 200); do echo "file $i $RANDOM" > $S/f$i; done
for r in 1 2 3; do mkdir /LK/r$r; cp $S/* /LK/r$r/ || echo COPYFAIL; [ $r = 2 ] && { rm -rf /LK/r1; }; unmount /LK && mount -t bfs $D /LK && echo "round $r: unmounted, mounted"; done
[ -e /LK/r1 ] && echo "r1 STILL THERE"; for r in 2 3; do diff -r $S /LK/r$r >/dev/null && echo "r$r identical" || echo "r$r DIFFERS"; done
rm /LK/r2/f?; cp $S/big /LK/last; unmount /LK && echo "unmounted right after a copy"; mount -t bfs $D /LK; cmp $S/big /LK/last && echo "last identical"
checkfs -c /LK 2>&1 | tr "\t" " " | grep -aiE "check|block|error|freed|alloc"; unmount /LK && echo "unmounted at the end"; echo "flusher threads: $(ps -a | grep -c 'bfs log flushe[r]')"; echo END; } 2>&1 | while IFS= read -r l; do echo "BT: $l" > /dev/dprintf; done
