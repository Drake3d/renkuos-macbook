#!/bin/bash
# jr-run.sh <iso> <tag> <vm script> <disk images>...
cd "$(dirname "$0")"; N=jr-$2; Q=/opt/homebrew/share/qemu; VS=$3; rm -f $N.serial $N.iso; cp -c $1 $N.iso; chmod u+w $N.iso
O=$(python3 -c "import struct;b=open('$N.iso','rb').read(512);print(struct.unpack('<I',b[454:458])[0]*512)")
printf 'mkdir /myfs/system/settings\nmkdir /myfs/system/settings/launch\ncp :bt.launch /myfs/system/settings/launch/bt\ncp :'$VS' /myfs/home/bt-vm.sh\nsync\nquit\n' | ../bfs_shell.new4 --start-offset $O $N.iso >/dev/null 2>&1
A=(); i=0; for d in "${@:4}"; do cp -c $d $N.d$i; A+=(-drive file=$N.d$i,format=raw,if=none,id=x$i -device virtio-blk-pci,drive=x$i); i=$((i+1)); done
qemu-system-x86_64 -name $N -machine q35 -accel tcg,thread=multi -smp 2 -m 2048 -drive if=pflash,format=raw,readonly=on,file=$Q/edk2-x86_64-code.fd -drive file=$N.iso,format=raw,if=none,id=d,snapshot=on -device qemu-xhci -device usb-storage,drive=d "${A[@]}" -vga std -display none -serial file:$N.serial -nic none & q=$!
for n in $(seq 1 240); do sleep 1; kill -0 $q 2>/dev/null || break; grep -aqE "PANIC|Kernel Debugging Land|BT: END" $N.serial 2>/dev/null && break; done
sleep 2; echo "$N stopped after $n"; kill $q; wait $q 2>/dev/null; grep -aE 'BT:|PANIC' $N.serial | cut -c1-150 | uniq -c; echo "dropped: $(grep -ac 'dropping a transaction' $N.serial)"; grep -a -A25 PANIC $N.serial | grep -aE '<(bfs|kernel[^>]*)>' | head -14; echo "repairs: $(grep -ac 'log area was not' $N.serial), too small: $(grep -ac 'is too small' $N.serial)"; i=0; for d in "${@:4}"; do cmp -s $d $N.d$i && echo "$(basename $d): unchanged" || echo "$(basename $d): changed"; i=$((i+1)); done; rm -f $N.iso $N.d*
