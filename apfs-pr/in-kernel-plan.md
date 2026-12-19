# APFS as a built-in kernel driver (decided 2026-12-19)

After talking to the author of the FUSE work (ltouati, RenkuOS/Source#1556)
and a senior developer, David decided that the read-only driver goes into the
RenkuOS tree as a native kernel driver. This replaces userland-plan.md. The
long-term goal is a full read/write driver.

**No PR, and no push to RenkuOS/Source or the fork, until** #1556 is merged,
our driver has been tested against it (David promised that in a comment on
#1556), and David says go. On 2026-12-19 #1556 was still open; our branch
merges with it without conflicts.

## Branches

Both are in the personal repository, and on the M1 Mac in
/Volumes/Source/apfs-work (pushed 2026-12-19):

- `apfs-readonly`, tip `a39b0777ec`: the one to prepare.
- `apfs-userland`, tip `5dc20ab7f3`: reference only.

`a39b0777ec` reads two more forms of compressed files and looks up names faster; squash it into
the driver commit before a PR.

## What the MacBook test of the userland version found (2026-12-19)

- The server crashed at the first symlink too long for the reader's buffer.
  Cause: userlandfs did not acknowledge every reply that carries data. The
  crash report from the MacBook shows the same place as the crash in a VM.
  Fixed on `apfs-userland` (`cf7fde52b4`); the kernel driver does not use
  that code.
- 3 of 678 files were wrong: most zlib data from macOS has no checksum at the
  end, and one form of uncompressed data (type 9) was not read. Our bugs,
  fixed on both branches.
- 277 files were not found. Probably Time Machine moved them when it started
  a new backup after the list was made. The next test, with the drive ejected
  right after making the list, found every file, which fits.
- The script hung after "unmount: 0". Not explained, and not reproduced in a
  VM. The syslogs end with userlandfs cleaning up after the dead server. The
  new test script records the threads and semaphores if it happens again.
  (`ps -a -s` prints nothing on RenkuOS; use `ps -a` and `listsem`.)

## Tested in a VM, kernel driver `a39b0777ec`

- 21,675 files and 73 symlinks match macOS, small read buffers included;
  parallel readers get identical data; a program runs from APFS; writing is
  refused; eight damaged disks gave no panic.
- With apfs_shell on macOS: 29 damage cases and 10,000 random ones, no failure.
- The whole MacBook procedure, starting from the packages now on the MacBook.
  One large file: 133 MB/s on the first read, 29 MB/s with the userland one.

Not done: a 32-bit build (the kernel is
always built with the newer GCC, so gcc 2.95 is not expected to be a problem);
clang-format; a test together with #1556.

## MacBook test passed, 2026-12-19

MacBookPro14,1, 5 TB USB drive with a Time Machine backup (2 million files,
case-sensitive, 1 snapshot), driver `a39b0777ec`:

- 601 of 601 files and 57 of 57 symlinks match macOS; small buffers right.
- 360 MB file: 110 MB/s on the first read.
- Eight threads in one open folder for 30 s: 1,347,965 reads, no errors.
- Writing refused, clean unmount, no hang, no APFS error in the syslog. A few
  USB stalls (xhci) were logged just before mounting, without effect.
- Results: /Volumes/Source/working/apfs-kernel-test/results on the M1 Mac.

## On `macbook` since `5ee16a0b50`

The driver binary built there is identical to the tested one. A full image with
the personal packages boots in QEMU and reads 3,004 files and 80 symlinks
correctly, in two mounts; bfs_shell and fat_shell still work with the fs_shell
fixes. The ISO built from that commit (hrev60072+3425) boots in QEMU through
UEFI and BIOS, and works on the MacBook (2026-12-19).

## How to repeat the MacBook test

Kit: `apfs-kernel-test/` on the stick NEWFATVO, source on the M1 Mac in
/Volumes/Source/working/apfs-kernel-test (not in git). The APFS drive is the
5 TB USB disk "test drive" with a Time Machine backup of the M1 Mac.

1. On the Mac, stick and 5 TB drive connected, no backup running:
   `sudo sh /Volumes/Source/working/apfs-kernel-test/mac/prepare.sh`. It must
   end with `0 not the same`. Eject both drives at once, so that Time Machine
   cannot start another backup.
2. On the MacBook, only the stick connected: `sh 1-install.sh`, eject the
   stick, restart. (Restarting without ejecting left the FAT drive read-only.)
3. Connect both drives, `sh 2-test.sh`, wait for "Results are in", eject the
   stick and bring it back. If the kernel debugger appears, photograph it.

## Before the PR

- [ ] David decides: optional package (recommended: a bug then cannot affect
      people who do not use APFS) or in every image.
- [x] MacBook test.
- [ ] #1556 merged; rebase, test against it.
- [ ] Size: about 15,700 lines (4,700 generated Unicode tables, 3,200 Apple's
      decoder). Needs the `oversize-approved` label or a plan to split it.
- [ ] 32-bit build through CI.
- [ ] Kevin's reviewer on the final branch; PR text with "How this was tested".
- [ ] David says go. Then `/renkuos-pr-review` once the PR has a number.

Could go to RenkuOS on their own, as small PRs: the userlandfs fixes
(`298eb24d19`, `385082516b`, `a1e9dd346f`, `cf7fde52b4`) and the two fs_shell
fixes (`9dd077f4ef`, `61201f0c51`).
