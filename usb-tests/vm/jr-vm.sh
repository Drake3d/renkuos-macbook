#!/bin/bash
export HOME=/boot/home PATH=/bin:/boot/system/bin
{ sleep 15; mkdir -p /LK; fl() { ps -a | grep -c 'bfs log flushe[r]'; }
for d in $(find /dev/disk -name raw); do k=$(dd if=$d bs=32 count=1 2>/dev/null | head -1 | tr -d '\0'); case "$k" in BFSLEAK-*) eval "D_${k#BFSLEAK-}=$d"; echo "disk ${k#BFSLEAK-}";; esac; done
for v in /LeakTest /LeakTest1 /LeakTest2; do unmount $v 2>/dev/null; done
intact() { mount -t bfs $D_intact /LK && echo "hello $1" > /LK/file && sync && [ "$(cat /LK/file)" = "hello $1" ] && unmount /LK && echo "intact $1: write, read, unmount ok"; }
intact before; echo "flusher threads: $(fl)"
for k in smalldata magic tree noreserve shortlog; do eval "d=\$D_$k"; ok=0; bad=0; for i in $(seq 100); do if mount -t bfs $d /LK 2>/dev/null; then bad=$((bad+1)); unmount /LK; else ok=$((ok+1)); fi; done; echo "$k: refused $ok, mounted $bad, flusher threads: $(fl)"; done
for k in 0 1 2 3 4 5; do mount -t bfs $D_shortgood /LK || echo "shortgood NOT MOUNTED"; if touch /LK/new 2>/dev/null; then echo "shortgood WRITABLE"; else echo "shortgood $k read-only"; fi; sleep $((k % 2 + 1)); unmount /LK && echo "shortgood $k unmounted"; done
for k in 1 2; do mount -t bfs $D_repair /LK && sleep 3 && echo "round $k" > /LK/file$k && unmount /LK && echo "repair $k: mounted, written, unmounted"; done
mount -t bfs $D_repair /LK && cat /LK/file1 /LK/file2; checkfs -c /LK 2>&1 | tr "\t" " " | grep -aiE "not alloc|already|freed"; unmount /LK
intact after; echo "flusher threads: $(fl)"; echo END; } 2>&1 | while IFS= read -r l; do echo "BT: $l" > /dev/dprintf; done
