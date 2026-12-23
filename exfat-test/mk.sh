# SPDX-License-Identifier: MIT
# mk.sh <volume> <partition>: make split files in <volume>/exfat-test
V=$1; P=$2; T=$3
um(){ for i in 1 2 3 4 5 6; do diskutil unmount $V >/dev/null 2>&1 && return 0; sleep 2; done; echo "unmount failed"; exit 1; }
rm -rf $V/exfat-test; mkdir $V/exfat-test
python3 -c "
import os,sys
d=sys.argv[1]
for i in range(300): open(f'{d}/fill{i}','wb').write(os.urandom(200000))
os.sync()
for i in range(0,300,2): os.remove(f'{d}/fill{i}')
" $V/exfat-test
sync; um; diskutil mount $P >/dev/null
python3 -c "
import os,sys
for i in range(4): open(f'{sys.argv[1]}/split{i}','wb').write(os.urandom(5000011))
" $V/exfat-test
sync; rm -f $V/exfat-test/fill*
(cd $V/exfat-test && shasum -a 256 split* > SHA256SUMS); find $V/exfat-test $V/x86_64 -name '._*' -delete 2>/dev/null; sync
