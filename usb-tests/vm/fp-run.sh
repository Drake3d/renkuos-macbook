#!/bin/bash
# fp-run.sh <iso> <tag>: runs the stick test in a VM and pulls the USB stick when the test asks for it
cd "$(dirname "$0")"; N=fp-$2; Q=/opt/homebrew/share/qemu; rm -f $N.serial $N.mon $N.img $N.iso; cp -c $1 $N.iso; chmod u+w $N.iso
O=$(python3 -c "import struct;b=open('$N.iso','rb').read(512);print(struct.unpack('<I',b[454:458])[0]*512)")
printf 'mkdir /myfs/system/settings\nmkdir /myfs/system/settings/launch\ncp :bt.launch /myfs/system/settings/launch/bt\ncp :fp-vm.sh /myfs/home/bt-vm.sh\ncp :../fat-pull/run.sh /myfs/home/fat-pull.sh\nsync\nquit\n' | ../bfs_shell.new4 --start-offset $O $N.iso >/dev/null 2>&1
python3 -I - $N.img <<'P'
import struct,sys
f=open(sys.argv[1],'wb'); f.truncate(2<<30); n=(2<<21)-4096
f.seek(446); f.write(struct.pack('<B3sB3sII',0,b'\0\2\0',0xeb,b'\xff\xff\xff',2048,n)); f.seek(510); f.write(b'\x55\xaa')
f.seek(2048*512+71); f.write(b'FATPULL')
P
qemu-system-x86_64 -name $N -machine q35 -accel tcg,thread=multi -smp 4 -m 2048 -drive if=pflash,format=raw,readonly=on,file=$Q/edk2-x86_64-code.fd -drive file=$N.iso,format=raw,if=none,id=d,snapshot=on -device qemu-xhci -device usb-storage,drive=d -device qemu-xhci,id=x2 -blockdev driver=raw,node-name=fp,file.driver=file,file.filename=$N.img -device usb-storage,drive=fp,id=stick,bus=x2.0 -vga std -display none -serial file:$N.serial -monitor unix:$N.mon,server,nowait -nic none & q=$!
mon() { echo "$1" | nc -U $N.mon -w 1 | tr -d '\r' | grep -aiE 'error|could not' ; }
pulls=0; plugs=0
for n in $(seq 1 540); do sleep 1; kill -0 $q 2>/dev/null || break
 grep -aqE "PANIC|Kernel Debugging Land|BT: END" $N.serial 2>/dev/null && break
 [ $(grep -ac 'BT: >>> Round' $N.serial) -gt $pulls ] && { pulls=$((pulls+1)); sleep 4; echo "pull $pulls at $n"; mon "device_del stick"; }
 [ $(grep -ac 'Plug the test stick back' $N.serial) -gt $plugs ] && { plugs=$((plugs+1)); sleep 3; echo "plug $plugs at $n"; mon "device_add usb-storage,drive=fp,id=stick,bus=x2.0"; }
done; sleep 2; echo "stopped after $n"; kill $q; wait $q 2>/dev/null
grep -aE 'BT:|PANIC' $N.serial | cut -c1-170 | uniq -c | head -60; grep -a -A25 PANIC $N.serial | grep -aE '<(fat|usb_disk|kernel[^>]*)>' | head -14; rm -f $N.iso
