#!/bin/bash
# arm.sh <image> <name> [hvf|tcg] [extra qemu args]: start an arm64 image, stop at a panic or once the picture is steady
I=$1; N=$2; A=${3:-hvf}; Q=/opt/homebrew/share/qemu; rm -f $N.mon $N.serial $N.ppm
[ $A = hvf ] && C="-accel hvf -cpu host" || C="-accel tcg,thread=multi -cpu cortex-a72"
qemu-system-aarch64 -name $N -M virt $C -smp 4 -m 2048 -bios $Q/edk2-aarch64-code.fd -drive file=$I,format=raw,if=none,id=d0,snapshot=on -device virtio-blk-device,drive=d0 -device ramfb -device qemu-xhci -device usb-kbd -device usb-tablet -display none -serial file:$N.serial -monitor unix:$N.mon,server,nowait -nic none ${@:4} 2>$N.err & q=$!
t0=$(date +%s); p=; same=0
for n in $(seq 1 60); do sleep 5; kill -0 $q 2>/dev/null || { echo "$N: qemu ended"; cat $N.err; break; }
 grep -aqE "PANIC|Kernel Debugging Land" $N.serial 2>/dev/null && { echo "$N: PANIC"; break; }
 echo "screendump $PWD/$N.ppm" | nc -U $N.mon -w 1 >/dev/null 2>&1; s=$(md5 -q $N.ppm 2>/dev/null)
 [ -n "$s" ] && [ "$s" = "$p" ] && same=$((same+1)) || same=0; p=$s
 grep -aq "Haiku revision" $N.serial && [ $n -ge 8 ] && [ $same -ge 4 ] && { echo "$N: steady after $(($(date +%s)-t0))s"; break; }
done
[ -s $N.ppm ] && sips -s format png $N.ppm --out $N.png >/dev/null; kill $q 2>/dev/null; wait $q 2>/dev/null
grep -a "Haiku revision" $N.serial | head -1; echo "panic lines: $(grep -acE 'PANIC|kdebug>' $N.serial)"
