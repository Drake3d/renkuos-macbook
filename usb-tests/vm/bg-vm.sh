#!/bin/bash
export HOME=/boot/home PATH=/bin:/boot/system/bin
{ sleep 15; mkdir -p /LK
for d in $(find /dev/disk -name raw); do k=$(dd if=$d bs=32 count=1 2>/dev/null | head -1 | tr -d '\0'); case "$k" in BFSBIG*) b=$d;; esac; done
unmount /Big 2>/dev/null; echo "disk $b"
mount -t bfs $b /LK && echo mounted; (mkdir /LK/a && echo "written") & for i in 1 2 3 4 5 6; do sleep 5; [ -d /LK/a ] 2>/dev/null & done; ps -a | grep -E 'bfs|mkdir'; echo END; } 2>&1 | while IFS= read -r l; do echo "BT: $l" > /dev/dprintf; done
