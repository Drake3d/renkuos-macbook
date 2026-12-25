#!/bin/bash
# arm-build.sh <log>: build the arm64 disk image as the project's PR check does
S=/private/tmp/claude-504/s/564372192411/scratchpad
export PATH=$S/shim:$PATH
cd /Volumes/Source/arm64/generated.arm64 || exit 1
export HAIKU_REVISION="hrev60072+$(git rev-list --count hrev60072..HEAD)" HAIKU_IMAGE_LABEL=RenkuOS
rm -f build/haiku-revision
jam -q -j8 @nightly-mmc > "$1" 2>&1; r=$?
echo "BUILD EXIT $r $HAIKU_REVISION"; grep -a -n '^\.\.\.failed\|^ERROR\|error:' "$1" | head -12; tail -3 "$1" | cut -c1-200; /bin/ls -lh haiku*.image 2>/dev/null; exit $r
