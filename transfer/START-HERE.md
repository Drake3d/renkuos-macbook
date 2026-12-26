# Start here (transfer to the M3 Mac, 2026-12-26)

## On the M3
1. Open the disk image. It must show up as `/Volumes/Source`.
2. In Terminal: `bash /Volumes/Source/setup-new-mac.sh`. It installs what is
   missing and asks for the Mac password only for zlib and jam. Run it again
   until it says "All ready". GitHub needs your own login: `gh auth login`,
   then `gh auth setup-git`.
3. Open the folder `/Volumes/Source/Source` in Claude and say:
   "read /Volumes/Source/START-HERE.md and continue".

Work on one Mac at a time: the copy on the other Mac does not follow. Before
switching back, push `macbook` and `notes`, and take the disk image along.

## For Claude
- Rules and history: Claude's memory (setup-new-mac.sh installs it from
  `tools/claude/memory` only if that Mac has none; if it says that they
  differ, read both, the copy on the drive is from 2026-12-26), then
  `git show notes:HANDOFF.md` and `git show notes:todo-next-week.md`.
- `/Volumes/Source/tools` replaces the old scratchpad: build.sh (macbook),
  build-prs.sh (pr-small), publish.sh (REPO stick), prcheck.sh (set SINCE and
  the main commit first), vm/ (q35.sh start check; jr-run.sh BFS; fe-, fd-,
  ov-, dmg-run.sh FAT). Paths are adapted, but only the setup check was run
  from there. mkdir prs/now first for prcheck.sh. Unpack vm/*.gz with
  gunzip when needed. The bfs_shell.* and fat_shell.* binaries need
  pr-small/generated.x86_64 on the drive.
- `tools/private` stays on the drive: never push it.
- Not on the drive: the modern BeOS project (~/Desktop/BeOS, 29 GB), old
  Claude chats, the arm64 package downloads, and Haiku.dmg's own Mac.
- The welcome window of a good q35.sh run has the md5
  e6aa1e3ac094112e29bfdb43254a6289 with main at c639abb951.

## Where things stand
- Branch `macbook`: dd933e6f18 = build 4029, tested and pushed. Next is 4030.
- Open pull requests: #1961, #2079, #2091, #2093 approved, waiting for a
  merge. #2057 was pushed on 2026-12-26 as b9e974e5b7, needs new approvals.
- **Next: the MacBook test of #2057, promised on the PR.**
  1. Merge RenkuOS main into `macbook` (conflicts in bfs/Journal.cpp,
     bfs/Volume.cpp, fat/kernel_interface.cpp: take main's), then apply
     #2057 (branch pr/bfs-failed-mount-journal). Don't commit before the test.
  2. usb-tests/bfs-test.sh (on `notes`) expects the volume with a log of two
     blocks to be writable. It is mounted read-only now: change the script.
  3. Move generated.x86_64/objects aside, `bash tools/build.sh
     hrev60072+4030 <log>`, tools/vm/q35.sh, tools/publish.sh to REPO.
  4. On the MacBook, also test trackpad clicks and drags, Wi-Fi, sound, the
     lid, and normal BFS use. Then post the result on #2057 (ask first).
- Found, not started: writing to a large BFS volume right after mounting it
  hangs if its bitmap needs a repair. BlockAllocator::_Initialize() holds the
  allocator lock when it takes the journal lock; others do it the other way
  round. tools/vm/bg-vm.sh shows it, with a 100 GB sparse volume: made with
  `bfs_shell --initialize`, "BFSBIG" and newlines in its first 32 bytes, and
  64 zero bytes at offset 1024.
- #2079: Coldfirex asks to merge #2091 first. Add a line about it to the
  description of #2079 (ask first).
- Could be deleted to save 2.1 GB (ask first): the three
  Source/generated.x86_64/objects.before-* folders.
