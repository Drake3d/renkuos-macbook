#!/bin/bash
# Same steps as "Fetch the arm64 packages" in .github/workflows/pr-gate.yml
set -euo pipefail
S=/private/tmp/claude-504/s/564372192411/scratchpad
export PATH=$S/shim:$PATH
cd /Volumes/Source/arm64
command -v sha256sum
DL=$PWD/generated.arm64/download; P=$S/arm-pkgs; mkdir -p "$DL" "$P"
gh release download arm64-packages --repo RenkuOS/RenkuOSPorts --pattern 'renkuosports-arm64-repo.tar*' --dir "$P" --clobber
( cd "$P" && sha256sum -c renkuosports-arm64-repo.tar.sha256 )
tar -xf "$P/renkuosports-arm64-repo.tar" -C "$P" packages
mv "$P"/packages/*.hpkg "$DL/"
python3 -I .github/scripts/fetch-jam-downloads.py "$DL"
.github/scripts/arm64-pins.sh "$DL" > "$S/arm64-pins.new"
cp "$S/arm64-pins.new" build/jam/repositories/HaikuPorts/arm64
.github/scripts/renkuports-fetch.sh "$DL"
echo "packages: $(find "$DL" -name '*.hpkg' | wc -l)"; git diff --stat
