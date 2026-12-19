# Read-only APFS driver: PR on hold

**The direction was decided on 2026-12-19: a kernel driver in the tree. Current
state and conditions: in-kernel-plan.md.** The rest is the state of 2026-12-18.

**Since 2026-12-18 the plan is a userland add-on first; see userland-plan.md.**
The hold still applies. What follows describes the in-kernel version. With the
userland add-on, a crash no longer takes the system down, which was the
strongest argument against it; the costs are speed and no automatic mounting.

**Do not push or open this PR** until both are done:

1. RenkuOS/Source#1556 (ltouati: FUSE fixes for `apfs-fuse`) is merged or
   rejected. On 2026-12-18 it was open and under review.
2. David has asked the maintainers whether a separate built-in driver is
   wanted next to it.

Branch: `apfs-readonly`, in the personal repository and in /Volumes/Source/apfs-work (from
RenkuOS main 76688df9fd, tip 6b02b4d440). Six commits: Apple's decoder unchanged, fixes to
it, two fixes to fs_shell (they could be a PR of their own), the driver, the
tests.

## For the talk with the maintainers

Two ways to read the same disks:

| | Built-in driver (ours) | `apfs-fuse` through #1556 |
|---|---|---|
| Runs in | the kernel | a userland server (userlandfs) |
| A bug can | crash the system | crash only the server |
| License | MIT, with Apple's BSD decoder | GPL, as a package |
| Needs | one add-on | userlandfs, FUSE layer, the apfs-fuse port |
| Programs on the volume | run from it, through the file cache | not compared |
| FileVault | no | not compared |
| Who maintains it | RenkuOS | the apfs-fuse project |

- The strongest argument against ours is the second row. Answer it with the
  damage tests below, and offer it as an optional package first.
- #1556 is worth having whatever is decided: it repairs FUSE for every
  low-level file system. The two changes share no files.
- Size: about 15,800 lines, of which 4,700 are generated Unicode tables and
  3,200 are Apple's decoder. It needs the `oversize-approved` label; the
  read-only SquashFS driver (#1265) is the precedent.
- Limits: no FileVault, sealed system volumes, Fusion drives or snapshots,
  and no writing.

Questions to ask:

1. Is a built-in driver wanted next to `apfs-fuse`?
2. If so, as an optional package, or in the system package?
3. Is one large PR with the label all right, or should it be split?

## Review with Kevin's code reviewer, 2026-12-18

It found 13 blockers in the first version; each was confirmed in the code.
Twelve needed a damaged or crafted disk, and several of those took effect
as soon as the disk was plugged in. One did not: two threads that read one
open folder could corrupt memory. All are fixed, and so are its smaller
findings. Two bugs in the fs_shell test tool came up on the way and are
fixed too.

Tests of the fixed driver, 2026-12-18:

- On macOS through apfs_shell: 9,042 files in five images read exactly as
  macOS reads them (one file with 400 attributes, one in 300 fragments with
  holes, 6,000 files in one folder).
- Damage, with AddressSanitizer: 29 chosen cases and 10,000 random ones, no
  crash, no read outside a buffer, no endless loop. The version before the
  review fails 16 of the 29.
- In RenkuOS x86_64 in QEMU (4 CPUs): the same files read identically on four
  of the images (9,039), also under three rounds of 12 parallel readers. Eight
  threads on one open folder: no errors in 466,000 reads; the version before
  the review fails at once. Eight damaged disks were attached at boot,
  mounted if possible, and read: no panic.

**Not done:** the fixed driver has not run on real hardware or on 32-bit.

## Before the PR

- [ ] The answer from the maintainers, and #1556 decided.
- [ ] Test the fixed driver on the MacBook, with an APFS drive (the old
      USB stick is bad; a new one is needed); run shared_dir_test there too.
- [ ] Put the same fixes on `macbook`: its images still have the driver from
      before the review. Until then, do not plug unknown APFS drives into a
      machine that runs them.
- [ ] Rebase on RenkuOS main, rebuild, run Kevin's reviewer again.
- [ ] Write the PR text, with "How this was tested" and a link to #1556.
