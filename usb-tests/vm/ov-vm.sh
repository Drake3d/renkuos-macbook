#!/bin/bash
export HOME=/boot/home PATH=/bin:/boot/system/bin
{ sleep 12; P=$(find /dev/disk/usb/1 ! -name raw ! -type d | head -1); M=/boot/home/m; mkdir -p $M; echo "on $P"
for r in 1 2 3 4 5; do
 mount -t fat $P $M || echo NOMOUNT; [ -d $M/dirb ] || echo "no dirb"
 ls $M/dira $M/dirb >/dev/null; sync; for i in 1 2 3 4 5; do echo $r > $M/dira/r$r-$i; done
 [ $r = 5 ] || mv $M/dirb $M/dirb2; [ $r = 5 ] || mv $M/dirb2 $M/dirb
 if [ $r = 5 ]; then rmdir $M/dirb; fi
 n=$(ls $M/dira | grep -c "^r$r-"); unmount $M || echo "UNMOUNT FAILED"; mount -t fat $P $M; m=$(ls $M/dira | grep -c "^r$r-"); g=$(cat $M/dira/r$r-* 2>/dev/null | grep -c "^$r$")
 echo "round $r ($([ $r = 5 ] && echo 'dirb deleted' || echo 'dirb used only')): $n of 5 new files before unmounting, $m after, $g readable"; unmount $M
done; echo END; } 2>&1 | while IFS= read -r l; do echo "BT: $l" > /dev/dprintf; done
