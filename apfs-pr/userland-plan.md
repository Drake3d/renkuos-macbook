# APFS as a userland add-on (decided 2026-12-18)

David decided to start with a userland driver. Branch `apfs-userland`, local
only, in /Volumes/Source/apfs-work, tip 1c6f5ba496 (nine commits on main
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

Cost: reading 9,039 files took 67-73 s, 11 s with the kernel driver (in QEMU).

Not done:
- [ ] MacBook and 32-bit; Kevin's reviewer on the new commits.
- [ ] Automatic mounting: userlandfs does not identify partitions.
