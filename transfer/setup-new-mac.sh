#!/bin/bash
# Prepares another Apple Silicon Mac for the RenkuOS work on this drive.
#   bash /Volumes/Source/setup-new-mac.sh          install what is missing
#   bash /Volumes/Source/setup-new-mac.sh --check  only look, change nothing
# Can be run again at any time. Read START-HERE.md first.
S=/Volumes/Source; T=$S/tools; CHECK=0; [ "$1" = --check ] && CHECK=1; bad=0
ok() { echo "ok:      $1"; }
no() { echo "MISSING: $1"; bad=$((bad+1)); }
todo() { [ $CHECK = 0 ]; }

[ "$(id -u)" != 0 ] || { echo "Run this without sudo."; exit 1; }
[ "$(uname -m)" = arm64 ] || { echo "This needs an Apple Silicon Mac."; exit 1; }
[ -d $S/Source/.git ] || { echo "The drive must be mounted as $S."; exit 1; }
diskutil info $S | grep -q 'Case-sensitive' && ok "drive is case-sensitive" || no "case-sensitive file system on $S"
[ -w $S ] && ok "drive is writable" || no "write access to $S"

if xcode-select -p >/dev/null 2>&1 && cc --version >/dev/null 2>&1; then ok "Xcode tools"
else no "Xcode tools: run  xcode-select --install"; fi

BREW=/opt/homebrew/bin/brew
if [ -x $BREW ]; then ok "Homebrew"; export PATH=/opt/homebrew/bin:$PATH
	have=$($BREW list --formula -1)
	need=; for p in nasm qemu gawk gnu-sed wget xorriso mtools dosfstools zstd zlib bison texinfo autoconf automake cmake python@3.14 gh; do
		echo "$have" | grep -qx "$p" || need="$need $p"; done
	if [ -n "$need" ] && todo; then $BREW install $need && need=; fi
	[ -z "$need" ] && ok "Homebrew packages" || no "Homebrew packages:$need"
else no "Homebrew: install it from https://brew.sh, then run this again"; fi

# The build tools on the drive were linked with this copy of zlib.
if [ ! -e /opt/local/lib/libz.1.dylib ] && todo; then
	echo "Installing zlib in /opt/local/lib (asks for your Mac password)"
	sudo mkdir -p /opt/local/lib && sudo cp $T/lib/libz.1.3.1.dylib /opt/local/lib/ \
		&& sudo ln -s libz.1.3.1.dylib /opt/local/lib/libz.1.dylib; fi
[ -e /opt/local/lib/libz.1.dylib ] && ok "zlib for the build tools" || no "/opt/local/lib/libz.1.dylib"
if ! command -v jam >/dev/null && todo; then
	echo "Installing jam in /usr/local/bin (asks for your Mac password)"
	sudo mkdir -p /usr/local/bin && sudo install -m 755 $T/lib/jam /usr/local/bin/jam; hash -r; fi
command -v jam >/dev/null || [ -x /usr/local/bin/jam ] && ok "jam" || no "jam"

G=$S/Source/generated.x86_64/cross-tools-x86_64/bin/x86_64-unknown-haiku-gcc
echo 'int f(void) { return 1; }' | $G -c -x c -o /dev/null - 2>/dev/null && ok "RenkuOS compiler runs" || no "RenkuOS compiler ($G)"

if [ -z "$(git config --global user.name)" ] && todo; then
	git config --global user.name "$(git -C $S/Source log -1 --author=Doane --format=%an macbook)"
	git config --global user.email "$(git -C $S/Source log -1 --author=Doane --format=%ae macbook)"; fi
[ -n "$(git config --global user.name)" ] && ok "git name: $(git config --global user.name)" || no "git name and email"
git -C $S/Source status >/dev/null 2>&1 && ok "git can use the drive" || no "git access to $S/Source"
gh auth status >/dev/null 2>&1 && ok "GitHub login" || no "GitHub login: run  gh auth login  and then  gh auth setup-git"

# Claude's memory, reviewer and review skill. Existing files are never replaced.
C=$HOME/.claude; M=$C/projects/-Volumes-Source-Source/memory
if [ ! -e "$M/MEMORY.md" ] && todo; then mkdir -p "$M" && cp -R $T/claude/memory/ "$M/"; fi
if [ -e "$M/MEMORY.md" ]; then ok "Claude's memory"
	diff -rq $T/claude/memory "$M" >/dev/null || echo "note:    it differs from the copy on the drive ($T/claude/memory)"
else no "Claude's memory"; fi
for f in agents/renkuos-code-reviewer.md skills/renkuos-pr-review; do
	if [ ! -e "$C/$f" ] && todo; then mkdir -p "$C/$(dirname $f)" && cp -R "$T/claude/$f" "$C/$f"; fi
	[ -e "$C/$f" ] && ok "Claude: $f" || no "Claude: $f"; done

echo; [ $bad = 0 ] && echo "All ready. Open $S/Source in Claude and say: read START-HERE.md on the Source drive" || echo "$bad item(s) missing, see above."
exit $((bad != 0))
