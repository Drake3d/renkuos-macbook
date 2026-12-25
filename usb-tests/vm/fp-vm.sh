#!/bin/bash
export HOME=/boot/home PATH=/bin:/boot/system/bin
{ sleep 15; ROUNDS=${R:-5} BYTES=20000000 bash /boot/home/fat-pull.sh hrev; echo END; } 2>&1 | while IFS= read -r l; do echo "BT: $l" > /dev/dprintf; done
