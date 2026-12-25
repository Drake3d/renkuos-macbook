#!/bin/bash
export HOME=/boot/home PATH=/bin:/boot/system/bin
{ sleep 15; N=$(find /dev/disk/usb/1 -name raw | head -1); P=$(find /dev/disk/usb/1 ! -name raw ! -type d | head -1); dd if=$N of=/boot/home/good.img bs=1M 2>/dev/null; M=/boot/home/m; mkdir -p $M
T=0; for k in 5 15 95 195; do
 [ $k = 5 ] || { dd if=/boot/home/good.img of=$N bs=1M 2>/dev/null; sync; }
 mount -t fat $P $M || echo NOMOUNT; echo "new $k" > $M/fresh.txt
 mv -f $M/fresh.txt $M/pull/d$k/file 2>/tmp/e; a=$?
 touch $M/x 2>/dev/null && d="NOT refused" || d="refused"
 unmount $M || echo "UNMOUNT FAILED"; mount -t fat $P $M
 echo "replace d$k: mv exit $a $(tail -1 /tmp/e); target now: '$(cat $M/pull/d$k/file 2>&1 | tail -1)'; source: $([ -e $M/fresh.txt ] && echo 'STILL THERE' || echo gone); later write $d"; unmount $M
done; echo END; } 2>&1 | while IFS= read -r l; do echo "BT: $l" > /dev/dprintf; done
