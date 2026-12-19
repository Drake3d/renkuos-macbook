# APFS as a userland add-on (decided 2026-12-18)

**Replaced on 2026-12-19 by in-kernel-plan.md.** Kept for reference. The MacBook
test below was run and the server crashed; see the new plan.

David decided to start with a userland driver. Branch `apfs-userland` in
the personal repository, and in /Volumes/Source/apfs-work, tip 4a494b51d9 (nine commits on main
76688df9fd). The in-kernel version stays on `apfs-readonly`. The PR hold in
hold-and-talking-points.md still applies; its table describes the kernel version.

- Same driver source, loaded by userlandfs_server through
  libuserlandfs_haiku_kernel. It does not use the FUSE layer, so it shares no
  files with #1556.
- Package apfs.hpkg needs userland_fs.hpkg. Mount: `mount_apfs <device> <dir>`.
- Three fixes to userlandfs, useful without APFS (could be the first PR):
  I/O requests finished exactly once; unmounting after the server died (was a
  kernel panic or an endless wait); permissions checked for the caller.

Tested 2026-12-18, RenkuOS x86_64 in QEMU: server killed during reads, all four
volumes unmounted, mounted again and read; permissions for four users; eight
threads on one open folder. On macOS: 9,042 files match, 29 damage cases and
10,000 random ones without a failure.

Complete VM test, finished the same day: 9,039 files on four volumes match
macOS, also in three rounds of 12 parallel readers; a program ran from APFS;
writing was refused; eight damaged disks gave no panic or hang; the server's
memory stayed the same over 12 remounts.

## Kevin's reviewer, 2026-12-18

Three blockers, all confirmed in the code and fixed, none in the APFS code:

1. When the server failed while the disk was still reading for it, the kernel
   freed the request too early (memory corruption).
2. The driver cannot be built with gcc 2.95. The package is now left out on the
   32-bit hybrid (x86_gcc2h), so **APFS is not available there**.
3. A forced unmount could still hang if the server died at the wrong moment.
   The cleanup now runs in userlandfs's notification thread, after the last
   running operation.

Also fixed: requests never finished after the server died, threads left waiting
for a port, a hook not called on errors, mount_apfs leaving an empty folder
behind. Found while fixing: a file system with a sync hook could not be
unmounted after its server died (fixed, but only read through: APFS has no such
hook).

Known limit: a file's group permissions do not count for supplementary groups.

Race test (30 readers, server killed shortly before or after "unmount -f"):
the version before the review hangs in round 1, the fixed one passes 16 rounds.
The complete VM test passed on the fixed code (2026-12-19): 9,039 files match
macOS, three rounds of 12 parallel readers identical, remounts and eight
damaged disks without a panic or hang.

## MacBook test, prepared 2026-12-19

In `apfs-userland-test/` on the FAT drive NEWFATVO (source on the M1 Mac:
/Volumes/Source/working/apfs-userland-test). The APFS drive is a new 5 TB USB
disk, "test drive", unencrypted, with a full Time Machine backup of the M1 Mac.
Steps in its README.txt: make the file sample on the Mac once the backup is
done (mac/make-sample.py, leaves out Users), 1-install.sh, restart, 2-test.sh.
Rehearsed in a VM with the MacBook's image: all steps work.

Cost: reading 9,039 files took 67-73 s, 11 s with the kernel driver (in QEMU).

Not done:
- [ ] MacBook test with a new APFS drive.
- [ ] The x86_gcc2h build with the package left out was not run.
- [ ] fat/kernel_interface.cpp and fat/support.cpp still say userlandfs has no
      check_access_permissions(); it has now (comments only).
- [ ] Automatic mounting: userlandfs does not identify partitions.
