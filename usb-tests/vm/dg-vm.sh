#!/bin/bash
export HOME=/boot/home PATH=/bin:/boot/system/bin
r() { if "${@:2}" >/dev/null 2>/tmp/e; then echo "$1: WENT THROUGH"; else echo "$1: refused ($(sed 's/.*: //' /tmp/e | tail -1))"; fi; }
kept() { ok=0; for i in $(seq 200); do [ "$(cat $1/keep/k$i 2>/dev/null)" = hello ] && ok=$((ok+1)); done; echo "$2: $ok of 200 kept files right"; }
fat1() { dd if=$N bs=1 skip=$((1048576 + $(dd if=$N bs=1 skip=$((1048576+14)) count=2 2>/dev/null | od -An -tu2) * 512 + 2)) count=2 2>/dev/null | od -An -tx2; }
{ sleep 15; N=$(find /dev/disk/usb/1 -name raw | head -1); P=$(find /dev/disk/usb/1 ! -name raw ! -type d | head -1); dd if=$N of=/boot/home/good.img bs=1M 2>/dev/null; M=/boot/home/m; mkdir -p $M; dd if=/dev/urandom of=/boot/home/big bs=1M count=40 2>/dev/null; echo "on $P"
mount -t fat $P $M || echo NOMOUNT
exec 5>>$M/keep/k7; echo "FAT mark while mounted: $(sync; fat1)"
cp /boot/home/big $M/big; mkdir $M/newdir; echo late > $M/newdir/late
rm -rf $M/pull > /tmp/o 2>&1; echo "rm exit $?, messages $(wc -l < /tmp/o): $(tail -1 /tmp/o)"
r "write to file opened before" bash -c 'echo more >&5'; exec 5>&-
r "new file" touch $M/new; which perl >/dev/null || echo "no perl"; perl -e 'use Fcntl; sysopen(F, $ARGV[0], O_CREAT|3) or print "";' $M/mode3; [ -e $M/mode3 ] && echo "mode 3: CREATED" || echo "mode 3: refused"; r "new directory" mkdir $M/nd; r "append" bash -c "echo x >> $M/keep/k1"; r "overwrite" cp /boot/home/big $M/keep/k2; r "truncate" truncate -s 0 $M/keep/k3
r "rename" mv $M/keep/k4 $M/keep/z4; r "delete" rm -f $M/keep/k5; r "chmod" chmod 444 $M/keep/k6; r "set time" touch $M/keep/k6; r "rmdir" rmdir $M/keep
kept $M A; cmp /boot/home/big $M/big && echo "A big file right"; echo "readonly in df: $(df $M | tail -1)"
unmount $M && echo "unmounted normally" || echo "UNMOUNT FAILED"; echo "FAT mark after unmount: $(fat1)"
mount -t fat $P $M && kept $M B; cmp /boot/home/big $M/big && echo "B big file right after mounting again"; echo "late: $(cat $M/newdir/late)"
unmount $M || echo "UNMOUNT FAILED"
dd if=/boot/home/good.img of=$N bs=1M 2>/dev/null; sync; mountvolume FATPULL >/dev/null 2>&1; sleep 3; V=/FATPULL; [ -d $V/keep ] || echo "C NOT MOUNTED"
for k in 1 2 3; do rm -rf $V/pull/d[1-9]$k > /dev/null 2>&1 & done; rm -rf $V/pull >/dev/null 2>&1; wait; r "C new file" touch $V/new; kept $V C; unmount $V && echo "C unmounted normally"
dd if=/boot/home/good.img of=$N bs=1M 2>/dev/null; sync; mount -t fat $P $M; rm -rf $M/pull/d1 $M/pull/d2; echo ok > $M/fine && echo "D healthy part still writable"; unmount $M; echo "FAT mark after healthy unmount: $(fat1)"
echo "system still runs"; echo END; } 2>&1 | while IFS= read -r l; do echo "BT: $l" > /dev/dprintf; done
