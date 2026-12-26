# RenkuOS on the MacBookPro14,1: handoff

Last updated 2026-12-26: the work moves to the user's M3 Mac. START-HERE.md
and setup-new-mac.sh on the Source drive (copies in transfer/) say how to go
on; the scripts from the scratch folder are in /Volumes/Source/tools.
#2057 was changed after Coldfirex's review (`b9e974e5b7`): a refused mount
drops the bitmap repair, a log of less than 10 blocks makes the volume
read-only, and checkfs no longer tries to repair a read-only volume. It needs
new approvals, and a MacBook test that the user promised there. Coldfirex
also asks to merge #2091 before #2079. Found and not started: a BFS deadlock
between the bitmap repair and the first write after mounting (it is in main).
Before that (2026-12-25, 22:30): #2080 is merged as well, so five PRs are
open. #1961, #2079, #2091 and #2093 are approved and ready to merge. #2057
is rebased onto main with #1718 (`9beb3f63c7`, tested in a VM and with
bfs_shell only) and needs new approvals. Coldfirex reviewed #1961: no
blockers; what we promised there is listed with part 3 of the SPI series.
RenkuOS main is at `c639abb951`, not merged into `macbook`. Merging it gives
conflicts in bfs/Journal.cpp, bfs/Volume.cpp and fat/kernel_interface.cpp.
Build 4030 needs careful BFS tests before it goes on the MacBook: #1718
changes how BFS writes its log and frees blocks. Also new: #1868 (ignored
signals no longer interrupt system calls).
Before that (evening): #1791 is merged. KevinAdams05 tested
and approved #2057, #2079, #2080 and #2091. #2080 is rebased onto main with
#1791 (`0771f9c27d`, tested in a VM only) and needs new approvals. #2057
still shows "review required" in spite of three approvals. #1556 is merged,
so the APFS test can start once the user says go ("not now" on 2026-12-25).
RenkuOS main is at `f26aa04d2a`, not merged into `macbook`. Merging it now
gives conflicts in bfs/Volume.cpp and fat/kernel_interface.cpp. Test in the
next build (4030): trackpad clicks, taps and dragging (#1689), Wi-Fi (#1462),
sound (#1785 changes hda), the lid (#1746).
Twelve more bugs from the "modern BeOS" project are listed.
Before that (11:00): still none of the seven open PRs merged. All
checks are green and there are no new comments; six are ready to merge, and
#2057 still shows "review required" in spite of two approvals. RenkuOS main
is at `146c441cac` (only #1727, a btrfs build fix, is new), not merged into
`macbook`. New PRs by others that may matter are listed under "Other
people's PRs".
Before that (07:30): nothing changed on the seven open PRs, and
RenkuOS main was still at `bec45c8f90`. Ten bugs reported by the "modern BeOS"
project (eleven with a later one in DeskCalc) are confirmed in the source and listed as possible work (see that
section). New rule: open PRs as drafts first (see "Rules we work by").
Before that (05:00): 12akakor approved #2091 as well. Still none
of the seven open PRs merged; no new requests. RenkuOS main is at
`bec45c8f90`, not merged into `macbook` yet.
Before that (2026-12-24, 22:20): DruSatori approved all seven open PRs
(#1791, #1961, #2057, #2079, #2080, #2091, #2093), no blockers, none merged
yet. #1556 (what APFS waits for) is approved too, not merged.
Before that: RenkuOS arm64 builds on the M1 Mac
and starts in a VM there; the plan for Apple's own hardware is written down.
See "arm64 on Apple Silicon".
Before that: the user's 2011 MacBook Air shows a right
picture with the Intel driver; the fix is open as #2093. See "MacBook Air
2011". All seven checks of #2091 pass.
Before that: #2079 approved by 12akakor; the follow-up
they asked for is open as #2091 (FAT past 4 GiB on 32 bit).
Before that: a damaged FAT volume no longer stops the
system: opened as #2080, tested on the MacBook with build 4029, `macbook`
pushed as `dd933e6f18`. Next: see "Pulled and failing USB sticks".
Earlier that night: two BFS fixes (#2042, merged; #2057, one
approval) and a FAT fix (#2079) sent to RenkuOS; build 4028 also has two
USB fixes by DruSatori (#1828, #1892).
Earlier that evening: the sound PR #1813 and the BFS PR #1802 are
merged; #1791 has both approvals and waits for a maintainer; RenkuOS main
`bac79fed01` merged, tested on the MacBook as build 4024 and pushed as
`f221489fcd`; #1961 passes all checks and needs two formal approvals.
Earlier that day (RenkuOS main `574549a9fa` merged, tested on the
MacBook as build 4023 and pushed as `730466ff39`; #1790 merged; the sound
PR #1813 was rebased after a conflict, passes all checks and needs a new
approval; SPI part 2, #1961, got its size label and 12akakor's review, was
updated with a copyright credit and needs two formal approvals).
2026-12-23, night: SPI part 2 opened as #1961; the garbled keyboard answers
are solved, fixed in `8311c3da5e`, tested on the MacBook and pushed.
That evening: the SPI lock #1674 merged; RenkuOS main `f3caf70166` merged,
tested on the MacBook and pushed as `f3b093b853`; #1791, #1790, #1802 and
#1813 have one approval each and green checks, and wait for a maintainer.
Earlier that day: #1789, the Kaby Lake brightness fix, merged.
2026-12-22, late (KevinAdams05 approved the SPI lock #1674,
which needs one more approval; the fix for Kevin's note, `50714db765`, is
tested on the MacBook and pushed; the REPO stick's checksum errors were an
exFAT driver bug, fixed in `b975192953`, tested and pushed;
before that: sound PR #1813 opened for the CS8409, after two
reviews and fixes, tested on the MacBook; label added by KevinAdams05,
12akakor's requests done, a bad rewrite caught by Coldfirex and fixed,
then Coldfirex's review of the clean branch: "Merge, no blockers"; RenkuOS main `41e3a916cf` merged,
tested and pushed as `7d84a7573f`, with the sound fixes as `b5ba0fe71a`.
Earlier the same day: RenkuOS main `d189dfbbeb` merged, tested on the
MacBook and pushed as `8214c9ed4f`; BFS follow-up PR #1802 opened, reviewed
by Coldfirex with no blockers and tested by them in a kernel on two VMs and
a laptop, all passing; the REPO
stick re-erased as exFAT after another bad read; if it does not show up,
unplug, restart, plug it in after start-up). 2026-12-21: RenkuOS main `4e920a21cf` merged, tested and pushed;
the REPO stick is exFAT again after USB trouble; others' PRs compared again; three small
PRs opened: #1789, #1790, #1791). 2026-12-21: the MacBook updates with pkgman from the repo
drive instead of new ISOs. 2026-12-20: MacBook stays on IPv4 until
RenkuOS's IPv6 PRs are merged; Wi-Fi chip found stuck once.
2026-12-19: APFS goes into the tree as a kernel driver; SPI lock
PR passes CI; nightly repaired; kernel driver tested on the MacBook; sound
values checked against the datasheets; newest RenkuOS merged, image works on
the MacBook). Read this first when continuing on another
computer. This branch (`notes`) holds only notes; all the code is on the
`macbook` branch of this repository, its default branch.

## Where things are

- Code: github.com/Drake3d/renkuos-macbook.
  - `macbook` (work here, the default branch): everything, on RenkuOS
    `main` `5e6e94a9e7` (merged 2026-12-19). It was called `apple-spi-input` on GitHub and
    `wifi` locally; renamed `macbook` on 2026-11-26 (GitHub redirects the
    old name). The `apfs` and `wifi` branches were merged into it by pull
    requests #1, #2, #3 and #21, and are gone from GitHub. Contents, in
    order: SPI keyboard and trackpad, media keys, sound, brightness, EFI
    multi-CPU fix, camera, APFS (milestones 1-5, type 4, Unicode), Wi-Fi,
    microphone gain, Apple SMC sensors, FAT fixes, Bluetooth and the
    Bluetooth server fix. Then RenkuOS `main` merged in again
    (`ccb3c2bf6f`, 2026-12-02), the fs_shell fix it needs on macOS, and
    two fixes that bring the battery back after it, then the trackpad
    shown as a trackpad with a faster default speed, and the media keys
    named on their own. Tip: `34b2656f58` "apple_spi: publish the media
    keys under a name of their own". Tested on the MacBook (2026-12-02).
    On 2026-12-03 RenkuOS `main` `ba6f37a4c5` (146 commits, with the
    EFI SMP fix as RenkuOS merged it) was merged in again: tip
    `5f37454366`, tested on the MacBook (works fine) and pushed. On
    2026-12-18 RenkuOS `main` `76688df9fd` (1,539 commits) was merged:
    tip `05ea08a5bc`, tested on the MacBook (works) and pushed. Just
    below it is the SPI bus lock, `9896f587d3`. `arch_start.cpp` is now
    RenkuOS's own version: the 2026-12-03 merge had left the page table
    switch in twice (harmless). On the M1 Mac a git stash still holds the
    user's edit that removed the extra copy; it is no longer needed.
    Tip since then: `c4117f02d6`, the pch_spi review fixes, tested on the
    MacBook and the Dell and pushed.
    Then `5ee16a0b50` (2026-12-19, pushed): the old APFS driver replaced by
    the reviewed one from `apfs-readonly`, tested on the MacBook. The full
    image built from it on the M1 Mac (hrev60072+3425, 2026-12-19) was tested on
    the MacBook: the user reports that everything works. Not tried on the
    Dell, which is not available at the moment.
    Tip since then: `11798e28dd` (2026-12-19, pushed): the sound driver's
    values corrected against the datasheets, tested on the MacBook. The
    image above does not have it.
    Then RenkuOS `main` `5e6e94a9e7` (61 commits) was merged:
    `c8e48dc0e8`, with one conflict, in `brcmf_init_driver()` (brcmfmac):
    the PCIe path must stay ahead of RenkuOS's new Raspberry Pi mailbox
    step, or the MacBook has no Wi-Fi. Tip: `74f3780917` (2026-12-19,
    pushed), a build fix: the PCI x86 Jamfile now tracks the ecam headers.
    The full image (hrev60072+3488, built 11:22) is installed on the
    MacBook: it starts, sound works, and the user reports that everything
    seems to work. An image of the same version built at 08:54 crashes at
    start-up (see "Updating from RenkuOS main"); do not use it. Not tried
    on the Dell.
    Then RenkuOS `main` `0f9b498c12` was merged on the M1 Mac without
    conflicts: `86d829f215` (2026-12-20). It brings the IPv6 source address fix
    (RenkuOS/Source#1268) and the OOM killer. Its image (hrev60072+3524,
    built from scratch) passes the QEMU checks: q35 with UEFI reaches the
    Welcome window, an installed copy boots, an IPv4 download works. By
    choice it is not being installed; see open item 12.
    Then RenkuOS `main` `cc50fe7341` (49 merged PRs) was merged without
    conflicts or hand edits: `46ae88ba85` (2026-12-21). Both
    merges were pushed on 2026-12-21 from another session, before any
    image with them was tried on the MacBook. The merge commit has no
    Signed-off-by line (harmless: merges are not offered to RenkuOS).
    It touches four files we edit too (packages/Haiku, intel_extreme's
    driver.cpp and mode.cpp, FAT's kernel_interface.cpp); our edits are
    intact. New from RenkuOS: intel_extreme leaves the screen to another
    GPU that set up the boot frame buffer (the MacBook has only the
    Intel one); Raspberry Pi Wi-Fi firmware (arm64 only); IPv6
    fragment and net_server address-flag fixes (#1661-#1664); large
    Bluetooth L2CAP changes. Built from scratch on the M1 Mac and
    installed on the MacBook with `pkgman update` from the "repo" drive
    (2026-12-21, r1~beta6_hrev60072_3640_g46ae8): it restarted fine. Wi-Fi,
    sound and the other drivers were not reported on separately.
    Then RenkuOS `main` `4e920a21cf` (7 merged PRs: route mask overflow,
    IPv4 multicast interface, Bluetooth SDP bounds, USB on 32-bit ARM,
    Deskbar and libbe fixes, contributor notes; none touches our files)
    was merged without conflicts: `247e0ec3f8` (2026-12-21), the tip.
    Built from scratch (hrev60072+3662), q35/UEFI check passed, installed
    on the MacBook with pkgman from the FAT32 repo drive: it restarted
    fine. Pushed after that test.
    Then RenkuOS `main` `d189dfbbeb` (30 merged PRs: many BFS fixes from
    Coldfirex including #1500, PowerPC boot and kernel work, Bluetooth,
    NFSv4, TCP send retry, translators, package kit, VFS; none touches our
    files) was merged without conflicts: `8214c9ed4f` (2026-12-22), the
    tip. Built from scratch, q35/UEFI check passed, installed on the
    MacBook with pkgman (hrev60072_3725) from the REPO stick: it restarted
    fine. Committed and pushed after that test.
    Then RenkuOS `main` `41e3a916cf` (16 merged PRs: BFS fixes, the page
    writer, suspend to idle #1660, EHCI, SCSI LUNs, an rld race, EFI DTB,
    HaikuDepot, CharacterMap, DriveSetup; none touches our files) was
    merged without conflicts: `7d84a7573f` (2026-12-22). On top of it
    `b5ba0fe71a`, the sound fixes from the PR review (below), the tip.
    Built from scratch, q35/UEFI check passed with and without an emulated
    HDA sound card, installed on the MacBook with pkgman (hrev60072_3769):
    speakers, headphones in and out while playing, volume changes
    meanwhile and SoundRecorder all work. Pushed after that test.
    Then `40fa57f740`, the hda.settings limits and the stop-race fix from
    12akakor's review of #1813 (below). Tested on the MacBook
    (hrev60072_3770): sound works, and `apple_amp_volume 0` is ignored
    with its message in the syslog. Pushed.
    Then `50714db765`: an SPI device's settings change only under
    the bus lock (Kevin's note on #1674, below). Tested on the MacBook
    (hrev60072_3771): keyboard and trackpad work. Pushed.
    Then `b975192953`: the exFAT driver reads split files
    correctly (see "Updating the MacBook without a new ISO"). Tested on
    the MacBook (hrev60072_3772). Pushed.
    Then RenkuOS `main` `f3caf70166` (87 merges) was merged:
    `f3b093b853` (2026-12-23). Conflicts in spi.h and
    intel_extreme's mode.cpp, both taken from main (#1674 and #1789 are
    in it). The FAT driver is main's plus the exact change of #1791. New
    from RenkuOS among others: Apple Fn keys (#1437), touchpad (#1435),
    backlight (#1438), PCI bridge windows (#1021), battery protocol part 1
    (#1439), newer OpenSSL and zstd packages (#926). Built from scratch,
    q35/UEFI check passed, installed on the MacBook with pkgman
    (hrev60072_4020): it restarted fine, the FAT32 checks and the SPI
    stress run were done on it. Pushed after that test.
    Then two SPI fixes: `7386a7f6e3` (pch_spi:
    three review findings; stress run on hrev60072_4021 clean) and
    `8311c3da5e` (apple_spi: the garbled answers, see SPI part 2 below;
    hrev60072_4022). Both tested on the MacBook and pushed 2026-12-23.
    Then RenkuOS `main` `574549a9fa` (34 merges) was merged: `730466ff39`
    (2026-12-24). One conflict, in the hda driver's
    hda_send_verbs(): #1935 added immediate commands with their own
    `pio_lock` for newer Intel chips, where we take `verb_lock`. Both are
    kept: the immediate path returns first, `verb_lock` covers only the
    CORB path. Built from scratch, q35/UEFI check passed, installed on the
    MacBook with pkgman (hrev60072_4023): speakers, headphones and
    recording work. Pushed after that test.
    Then RenkuOS `main` `bac79fed01` (56 merges, with our #1813 and #1802)
    was merged: `f221489fcd` (2026-12-24). One conflict, in
    hda_cs8409.cpp: main's version was taken, with `TRACE_CS8409` switched
    on. That line is now the only difference from main in the hda driver,
    and the bfs folder has none. Built from scratch, q35/UEFI check passed,
    installed with pkgman (hrev60072_4024): speakers, headphones and
    recording work. Pushed after that test.
    On top of it, seven commits, pushed 2026-12-24; the tip is `dd933e6f18`,
    the same tree as build 4029: `1137769d62` and `4b25c66a96` (BFS, #2042
    and #2057), `be4993ea2a` (xhci, #1828), `ab2b6e5f1f` (FAT, #2079),
    `0235c9397a` and `913c3e6a4b` (vfs and usb_disk, #1892), and
    `dd933e6f18` (FAT, #2080, adapted to #1791 in `dosfs_open()`). At the next
    merge of RenkuOS main, take main's version of whatever has landed.
  - APFS branches for a later PR, pushed 2026-12-19 (no
    PR yet; on the M1 Mac in /Volumes/Source/apfs-work): `apfs-userland` (`5dc20ab7f3`,
    reference only now) and `apfs-readonly` (`a39b0777ec`, the in-kernel
    version, the current direction). See "APFS in the kernel".
  - The old local branches `apfs` and `apple-spi-input` were deleted on
    2026-12-02 (everything in them is on `macbook`).
- Remotes in a working clone:
  - `origin` = https://github.com/RenkuOS/Source.git (read only for us)
  - `personal` = https://github.com/Drake3d/renkuos-macbook.git

### Setting up a new computer

```
git clone https://github.com/RenkuOS/Source.git
cd Source
git remote add personal https://github.com/Drake3d/renkuos-macbook.git
git fetch personal
git switch -c macbook --track personal/macbook
```

Then create `build/jam/UserBuildConfig` (git-ignored). It puts every
package of this work into each image (so one image tests the MacBook and
other machines), and adds the camera files only if it finds them:

```
# Personal build settings (git-ignored).
#
# Every image built with this file contains all the MacBook work, so the
# same image can be tested on this MacBook and on other machines. On other
# hardware the drivers simply find nothing to drive.
#
# Already part of every image (no setting needed): the CS8409 speakers,
# headphone jack and microphones (hda), Kaby Lake brightness
# (intel_extreme), and the EFI start-up fix.


# Optional packages built from this tree. When a new driver or feature gets
# a package of its own (build/jam/packages/<Name>, listed in
# build/jam/HaikuPackages and build/jam/OptionalPackages), add its name
# here.
local personalPackages =
	#AppleSMC		# off since 2026-12-18: RenkuOS has its own apple_smc
	AppleSPIInput	# MacBook SPI keyboard and trackpad, media and volume keys
	FaceTimeHD		# FaceTime HD camera: driver, media add-on, Camera prefs
	APFS			# read-only Apple File System driver
	BroadcomBluetooth	# BCM4350 Bluetooth on the LPSS UART
	BroadcomWifi	# BCM4350 PCIe Wi-Fi (work in progress)
	;
AddOptionalHaikuImagePackages $(personalPackages) ;


# Apple's FaceTime HD camera firmware and set file, for personal test images
# only; never committed. They are added only if they are present, so this
# file also works on a computer that does not have them. Point
# RENKU_FTHD_FILES at another folder (an environment variable when running
# jam) if they live elsewhere; the folder must contain
# fthd-extract/firmware.bin and setfile-extract/1571_01XX.dat.
local fthdWorking = $(RENKU_FTHD_FILES:E=/Volumes/Source/working) ;
local fthdFirmware = [ Glob $(fthdWorking)/fthd-extract : firmware.bin ] ;
local fthdSetFile = [ Glob $(fthdWorking)/setfile-extract : 1571_01XX.dat ] ;
if $(fthdFirmware) && $(fthdSetFile) {
	AddFilesToHaikuImage system non-packaged data firmware facetimehd
		: $(fthdFirmware) $(fthdSetFile) ;
} else {
	Echo "UserBuildConfig: FaceTime HD firmware not found in"
		"$(fthdWorking); the image will not include it." ;
}


# Broadcom's BCM4350 Wi-Fi firmware from a linux-firmware checkout, for
# personal test images only; never committed. Added only if present. Point
# RENKU_LINUX_FIRMWARE at the checkout if it is not next to the source tree.
local linuxFirmware = $(RENKU_LINUX_FIRMWARE:E=/Volumes/Source/linux-firmware) ;
local brcmFirmware = [ Glob $(linuxFirmware)/brcm
	: brcmfmac4350c2-pcie.bin brcmfmac4350-pcie.bin ] ;
if $(brcmFirmware) {
	AddFilesToHaikuImage system non-packaged data firmware brcm
		: $(brcmFirmware) ;
} else {
	Echo "UserBuildConfig: BCM4350 Wi-Fi firmware not found in"
		"$(linuxFirmware)/brcm; the image will not include it." ;
}
```

Already part of every image without a setting: the CS8409 sound (hda),
Kaby Lake brightness (intel_extreme) and the EFI start-up fix. With the
camera files found, a freshly installed image has a working camera
(tested 2026-11-25); without them, copy them by hand (see "Camera").

Configure and build as usual for Haiku (x86_64), in `generated.x86_64`:
`jam -q -j<cores> @nightly-anyboot`, or single targets such as
`facetimehd.hpkg`, `apple_spi_input.hpkg`, `apfs.hpkg`,
`broadcom_wifi.hpkg`, `apfs`, `hda`.
APFS test shell (runs the driver on macOS against an image file):
`jam -q '<build>apfs_shell'`, then
`objects/darwin/arm64/release/tests/add-ons/kernel/file_systems/apfs/apfs_shell/apfs_shell <image>`
(`APFS_VOLUME=<index|name>` picks a volume).

Testing a driver on the MacBook: the kernel looks for drivers in
`/boot/system/add-ons` (from packages) before
`/boot/system/non-packaged/add-ons`, so once a driver's package is
installed (images include `apfs.hpkg`), a test copy in `non-packaged` is
silently ignored and the old driver keeps running. Install the new
`.hpkg` in `/boot/system/packages` instead, as for Wi-Fi and the camera.
A driver inside the `haiku` package itself (such as `hda`) has no package
of its own: hide the packaged one with a `/boot/system/settings/packages`
file (`Package haiku { BlockedEntries { add-ons/kernel/drivers/bin/hda
add-ons/kernel/drivers/dev/audio/hmulti/hda } }`), put the test copy in
`non-packaged/add-ons/kernel/drivers/bin/` with the `dev/audio/hmulti/`
symlink to it, and reboot; remove all three to go back.

### Other architectures (built 2026-11-26)

Cross tools (GCC 13.3.0) are built in `generated.arm64` (`aarch64-unknown-haiku`)
and `generated.x86` (`i586-pc-haiku`), about 250 MB each, with
`../configure --cross-tools-source ../../buildtools --build-cross-tools <arch> -j8`
(one at a time: the gcc build tree needs a few GB while it runs).

- arm64: `jam -q -j8 brcmfmac` works. The RenkuOS arm64 package server
  (`renkuos.freemyip.com/repo/renkuosports/arm64`) keeps every package in
  one flat `packages/` folder, but jam fetches `<url>/<checksum>/packages/`,
  so downloads 404. Do what CI does: fetch the package jam names from
  `<url>/packages/<file>` into `generated.arm64/download/` and run jam again
  (the driver needed only `gcc_syslibs_devel-13.3.0_2023_08_10-7-arm64.hpkg`).
- Plain x86 cannot build: `build/jam/repositories/HaikuPorts/x86` dates from
  2018 and upstream has no snapshot for it (needs `gcc_syslibs_devel-5.4.0`,
  404). RenkuOS's 32-bit image is the `x86_gcc2h` hybrid (GCC 2.95 plus GCC 13
  for x86), and GCC 2.95 cannot be built on an Apple Silicon Mac: its build
  needs a 32-bit host compiler (`-m32`). CI builds it on Linux; a Linux machine
  or the CI cross-compiler container would be needed here. For a compile
  check, take jam's commands (`jam -n -a -dx '<src!...>file.o'` in
  `generated.x86`) and point the `gcc_syslibs_devel` header paths at
  `cross-tools-x86/i586-pc-haiku/include/c++/13.3.0` and
  `cross-tools-x86/lib/gcc/i586-pc-haiku/13.3.0/include{,-fixed}`.

Disk space: `/Volumes/Source` is an 18 GB image and fills up; on
2026-11-25 builds failed with 112 MB free. Keep large test images
elsewhere (the APFS ones were on "NEW FAT VOL" until it was erased on
2026-12-02; see "The USB drive").

Build host gotcha (macOS): host tools under `generated.x86_64/objects/darwin`
can stay linked to a library that is gone (in November they pointed at
MacPorts' `/opt/local/lib/libz.1.dylib` after MacPorts was removed). If a
tool aborts with "dyld: Library not loaded", find them with
`otool -L <tool> | grep /opt/local`, delete those tools, and run jam again.

### Updating from RenkuOS main

Done on 2026-11-25 (711 commits), 2026-12-02 (365 commits),
2026-12-03 (146 commits), 2026-12-18 (1,539 commits),
2026-12-19 (61 commits), 2026-12-20 and 2026-12-21 by merging
(not rebasing, so pushed history stays):

```
git fetch origin
git branch -f main origin/main
git switch macbook
git merge --no-ff origin/main
```

Watch for: new shared HID sources in `hid_shared/` that every HID driver
Jamfile lists (the `apple_spi` Jamfile must list them too; last time
`MouseReportDecoder.cpp`), and `drivers/input/Jamfile` conflicts.
Also watch for fixes RenkuOS has made too: git merges them without a
conflict, but the result can hold them twice (on 2026-12-02 the Bluetooth
server's two Command Complete cases came twice and did not compile).
Compare each RenkuOS file we edit (table below) with `origin/main`.
It happened again on 2026-12-03, in `arch_start.cpp`, and there it
compiled, so nothing showed it. Look also for a new RenkuOS driver with
the same name or for the same device as one of ours (`apple_smc`).
Build, test the nightly on the MacBook, then commit the merge; keep a
separate build fix as its own commit after it.

Always build from scratch after a merge: move `generated.x86_64/objects`
aside first (a full build takes about 7 minutes on the M1 Mac). On
2026-12-19 jam did not see that a header had changed for a source that a
driver borrows from another folder, so the image mixed old and new code
and panicked at start-up on the MacBook ("Divide Error Exception" in
`ECAMPCIControllerACPI::AcpiCrsScanCallback`). That one Jamfile is fixed
(`74f3780917`), but many others borrow sources the same way.
Also start the image in QEMU with `-machine q35` and UEFI firmware before
burning it: QEMU's default machine has no PCI Express configuration table
and did not show the crash; q35 showed exactly the same one.

Since #926 (in `main` from 2026-12-23) an x86_64 build from scratch needs
newer packages that the build server does not have as a set. Without this step
it stops with "404 Not Found" for zstd and openssl3. In `generated.x86_64`:

```
jam -q -j8 '<build>package_repo'
../.github/scripts/prepare-haikuports-security-repo.sh
jam -q -j8 @nightly-anyboot
```

Run it again after `objects` is moved away or the package list changes. The
script needs GNU `sha256sum`; the one in macOS fails with a usage message. Put
a folder with `sha256sum` linked to Homebrew's `gsha256sum` (coreutils) first
in the PATH for that one command. RenkuOS may drop the script later.

If host tools hang (`gcc`, `xcrun`, and `ls` where it is colorls), check
`xcodebuild -license check`. On 2026-12-23 it hung after an Xcode update;
downloading Xcode again, opening it and accepting the license fixed it.

## Rules we work by

- The `macbook` work stays on `personal`; never push to RenkuOS/Source.
  Since 2026-12-02 single, tested fixes may be offered to RenkuOS when the
  user asks: a clean branch from RenkuOS `main` with just that fix,
  pushed to the fork `Drake3d/Source` (remote `fork`; the user cannot
  push to RenkuOS, and renkuos-macbook is not a fork), and a PR from it
  into RenkuOS/Source with a "How this was tested" section. Leave the
  x86-only CI commit `796182f59a` out of anything offered. A PR from a
  first-time contributor's fork waits for a maintainer to approve its CI.
  PRs to RenkuOS/Source:
  - #885 EFI SMP fix: merged 2026-12-03.
  - #928 spi: SPI bus manager: merged 2026-12-16. Part 1 of 4 of the SPI
    keyboard and trackpad, split because the whole is ~4,700 lines
    (RenkuOS asks for a plan above 1,000) and fork PRs cannot stack:
    open each part after the one before it merges.
      1. SPI bus manager (merged; `c6c22ec7d8`, ~800 lines, plus `spi@x86,x86_64`
         in SYSTEM_ADD_ONS_BUS_MANAGERS in images/definitions/minimum so
         CI compiles it).
      Then #1674, the bus lock (below).
      2. pch_spi controller: OPEN as #1961 since 2026-12-23, fork branch
         `pr/pch-spi`, head `5f6cb85844`, 1,010 lines. All builds and
         boots passed on the head before, `eb854611bc`, which has the same
         code. 12akakor added the
         `oversize-approved` label on 2026-12-24, so the policy check
         passes too. High-risk path (`busses/`): two approvals.
         12akakor's review (2026-12-24): "Approve", but only as a comment,
         so it doesn't count yet. They asked where the code came from. The
         user didn't know of any Linux code, so it was compared (2026-12-24,
         first and current version) with Linux 6.12 (spi-pxa2xx*,
         intel-lpss*, pxa2xx_ssp.h) and FreeBSD 14.1 (dev/intel/spi*): no
         code in common beyond a plain `for` header. It does follow
         RenkuOS's own pch_i2c: about 60 % of pch_spi_pci.cpp, about 15 % of
         pch_spi.cpp. So all three files now carry Jérôme Duval's copyright
         line, and the commit message says so; no code changed. Reply
         posted, provenance section of the PR updated. `macbook` gets the
         line when part 2 is merged back.
         They offered to boot it on a ThinkPad X270 (Kaby Lake); the reply
         says yes. Follow-ups promised, not started: scan ACPI once for all
         ports instead of once per port, and a limit (or a snooze) for
         large slow transfers, as a transfer keeps one CPU busy. The local
         branch is `pch-spi` in /Volumes/Source/pr-work on the M1 Mac; the
         patch and the PR text are in spi-pr2/. Two commits:
         `23b895cece`, the driver, and `5f6cb85844`, SetConfig() changes a
         device's settings only under the bus lock (found by Kevin in the
         review of #1674; a race test with ThreadSanitizer reports a race
         before it and none after).
         Kevin's reviewer: no blockers. Three findings, all fixed: chip
         select is released at the device's own polarity before the port is
         set up; the driver waits, for a bounded time, until the port is no
         longer busy after the last word; ACPI names are looked up relative
         to the device. /renkuos-pr-review found no blockers either.
         Stress run with exactly this code (hrev60072_4021, 3 x 5 minutes:
         idle, CPU, CPU and disk): 0 SPI errors.
         Not tested: the other five PCI IDs, devices described by
         SpiSerialBus, active high chip selects, more than one device on a
         bus. Registers 0x200, 0x204 and 0x224 match Intel's 7th/8th Gen
         U/Y I/O datasheet, volume 2, rev. 005, sections 12.3.1, 12.3.2 and
         12.3.8; the desktop chipsets' datasheets were not checked.
         The garbled answers ("unexpected status" in the syslog), SOLVED:
         apple_spi released chip select between a command and reading its
         status. Not the cause: the charger, load, the trackpad, or
         pch_spi. Light test on 4020: 328 garbled answers in 700 switches,
         at a similar rate in every part. Timing test on 4021: with chip
         select kept asserted 109 of 109 right; released, 80 of 110 at best
         and 0 for eight of the ten delays tried. Fixed in `8311c3da5e`
         (`cs_change` false for that transfer). Light test on 4022: 0
         garbled and 0 dropped in 700. The scripts are in spi-tests/.
      3. apple_spi driver, after #1961 is merged, with the fix
         `8311c3da5e` (`5bae97f079` with `1212c00b37` and the
         driver parts of later commits, ~2,450 lines).
         Promised to Coldfirex on #1961 (2026-12-25), as commits at the
         start of part 3, tested on the MacBook together with it:
         - pch_spi refuses `cs_change` between transfers
           (B_NOT_SUPPORTED) until it is shown to work; nothing uses it.
           If Coldfirex wants it in #1961 itself, do it there.
         - clear SSCR1 and disable INTx (PCI_command_int_disable) at init.
         - let the transmit FIFO run empty after a timeout.
         - comments: a single chip select is our limit, not checked for the
           hardware; get_config() and set_config() can wait for the bus.
         - later, together with pch_i2c: match the ACPI node within the PCI
           root bridge, not by _ADR alone.
      4. Backlight (`6cd5e7ad96`), media keys (`4831765610`,
         `34b2656f58`), media_keys filter (`063b42ca33`, `c9340c97f7`,
         `2df099a602`), ~500 lines.
    Each part needs its line in the image lists instead of the personal
    AppleSPIInput package (`8825190a61` is not offered). The series
    changes only four one-line Jamfile hooks in existing RenkuOS files.
    Not built for x86_gcc2h here (no GCC 2.95 on this Mac): PR CI is the
    first gcc2 check: it passed on 2026-12-03, x86_gcc2h included.
  - #1674 spi: hold the bus lock around every transfer: MERGED by
    KevinAdams05 on 2026-12-23. History: open since
    2026-12-18 (branch `spi-bus-lock` on `fork`, from `9896f587d3`). It
    answers Kevin Adams' question on #928 about two peripherals on one
    controller. KevinAdams05 approved it on 2026-12-23 (UTC); as a kernel
    change it needs a second approval. Coldfirex (no write access) commented
    on 2026-12-19, asking about the gcc2h boot failure; the user answered
    the same day, and the checks have passed since.
    All seven checks pass since 2026-12-19 on `fc8d046d70`, which is the
    same code as `92da5a275c` with a new commit date. Do not push to the
    branch without need: it reruns the checks and cancels an approval.
    The first CI run failed on "boot x86_gcc2h": a kernel panic in
    VMTranslationMap::UnmapArea() ("page ... has mapping for area ...,
    but has no translation map entry") while the "notify" team was being
    deleted. It is intermittent and not ours: found in four other PRs
    since 2026-12-12 (#1264, #1464, #853, #1013), explained in the user's
    comment on the PR. Kevin agrees, and has filed it as issue #1832 (10
    gate runs since 2026-11-10); the cause is still open. If it returns, a maintainer can
    re-run the job.
    Not tested with two peripherals: the
    MacBook has only one on that bus.
  - #930 fs_shell: declare the UTF conversions with fs_shell's size
    types (`53cb8233e6`): merged 2026-12-05.
    Tested: on macOS fat_shell fails to build without it and fat_shell,
    bfs_shell and exfat_shell build with it.
  - #939 acpi, acpi_battery: bring back the battery on the
    MacBookPro14,1 (`f476cf1aaa`, `0f38b2a7c3`): CLOSED by the user
    2026-12-18, not merged (branch `acpi-battery-apple` on `fork`). Tested with the `5f37454366` image
    on the MacBook (battery back) and the Dell Inspiron 5559 (battery
    shows as before; the Apple-only part stays off there). Approved
    twice, but it conflicts with `main` since RenkuOS rewrote the ACPI
    enumeration (`cfb186da66`); the merge `05ea08a5bc` has the resolution.
    The user is waiting for another PR and will add to it if needed
    (probably #1439, see "Other people's PRs"); otherwise the battery is
    redone on top of RenkuOS's changes, such as its apple_smc. Both
    commits stay on `macbook`, where the battery works. Review points to
    fix if it is offered again: ignoring _STA on every Apple machine could show a
    phantom battery on a Mac mini or iMac (12akakor: judge by the design
    capacity in _BIF/_BIX instead); is_battery() does not know
    "MSHW0146", which acpi_battery also binds; a comment says presence
    can change, but `absent` is never cleared (DruSatori).
  - Three small PRs, opened 2026-12-21 from the fork `Drake3d/Source`
    (worktree /Volumes/Source/pr-small; each one commit on main
    `4e920a21cf`; Kevin's reviewer and /renkuos-pr-review: no blockers):
    1. #1789 `pr/intel-kbl-gt3-mobile` (`e47eda2f06`), MERGED by
       KevinAdams05 on 2026-12-23: 0x5926/0x5927 as
       KBYM. The `period == 0` guard was left out because #1438 has it;
       the PR says so. 0x5927 untested.
    2. #1790 `pr/pci-x86-ecam-headers` (`768976fe28`), MERGED by
       KevinAdams05 on 2026-12-24 (UTC): ecam header
       tracking. Checked both ways: without it a touched
       ECAMPCIController.h rebuilds neither ECAM object, with it both.
    3. #1791, MERGED 2026-12-25, `pr/fat-read-only-truncate` (`18d286c2ad`; same code as
       `aeb87ec91f`): approved by dcbeckman; 12akakor asked for the
       Co-Authored-By line to go and for a FAT32 run on real hardware.
       Both done on 2026-12-23 (fat-test/fat-test.sh here, all passed on
       the MacBook), pushed, description updated, reply posted. The
       approval survived the push. 12akakor approved it too on 2026-12-24
       and asked for a sentence about reverting: added to the description.
       It has the two approvals of §4 and waits for a maintainer. Content: only the
       `dosfs_open` hunk (the mkdir half is in main as d213889ecb).
       Reproduced in QEMU: main's driver panics (msdosfs_fat.c:413) on
       `cp` onto a file of a `mount -ro` FAT32 volume; the fixed one
       answers "Read-only file system" and the file is unchanged.
       On review, the same ATTR_READONLY refusal was added to the O_TRUNC
       branch of `dosfs_create()` (a name that appears between the VFS
       lookup and the create; root passes the permission check) and
       pushed 2026-12-21 with the user's yes, before any approval. Tested
       in QEMU (writable volume: read-only-attribute file refuses cp, >,
       >>; normal files fine); the race itself was not triggered. Reply
       posted. Offered as a follow-up, not started: in the same race a
       read-only file opened without O_TRUNC still gets a writable cookie
       (main has this too).
       Coldfirex re-reviewed `aeb87ec91f`: "Merge, no blockers", and agreed
       the cookie fix belongs in a follow-up. Its `boot x86_gcc2h` failed
       only because the CI runner hung 20 minutes installing QEMU and the
       job was canceled before RenkuOS started (no serial log; the gcc2h
       build passed). The user's account has read access only, so it can't
       rerun jobs; a comment asking a maintainer to rerun it was posted
       2026-12-22. By that evening all its checks showed as passed. (A duplicate of the earlier reply was deleted.)
    4. #1802 `pr/bfs-small-data-followup` (opened 2026-12-22 on main
       `d189dfbbeb`, head `face46458a`, 128 lines): the BFS follow-up
       Coldfirex asked for on #1500. Two commits: Inode::Name() treats a
       file name without a null byte as missing (checkfs then restores it),
       and Volume::Mount() checks the root and index directories in their
       block, not in fNode (since #1500 that walk read the Inode object's
       own members). A volume whose root directory fails the check is now
       refused (intended; no repair route). Tested with the new
       small_data_test.sh and bfs_shell on the Mac: 11/11 with the fix, the
       root check fails on main; kernel add-on builds without warnings. Not
       tested in a running kernel; Coldfirex offered VMs and real hardware.
       Kevin's reviewer: no blockers (two test-script nits fixed before
       pushing); /renkuos-pr-review: Merge. All 7 checks pass.
       Coldfirex reviewed `face46458a` (2026-12-22, from reading the code):
       "Merge, no blockers"; counts it as a §4 file-system path needing two
       approvals. They will run it in a kernel (x86_64 VM, x86 gcc2 VM, a
       laptop; stress runs, checkfs, our damaged root and name cases) and
       post the results there.
       Results posted the same day: in a running kernel on an x86_64 VM, a
       32-bit gcc2 VM and a Dell XPS 15 9560, all three cases behave as
       intended (main mounts the damaged root, reads the name as "victimX",
       and reads past the inode; with the PR the root is refused and both
       names are treated as missing and restored by checkfs). stress-ng
       soak (filerace, dir, rename, dentry, metamix, hdd, 2 min each): 0
       failures, checkfs clean, no panics. Thank-you reply posted. Now it
       only waits for approvals from write-access accounts.
       DruSatori approved it on 2026-12-24 (UTC). The automated review
       with it names one older, minor leak, not caused by the PR:
       Volume.cpp:285, Mount() doesn't delete `fRootNode` when its
       InitCheck() fails. Left for a follow-up. #1962 (Coldfirex) also
       changes bfs Inode.cpp.
       MERGED 2026-12-24 by KevinAdams05, who approved it after running
       small_data_test.sh (1 failure on main, 11 of 11 pass with the PR) and
       150 damaged images in bfs_shell. For the next PRs they ask for a
       one-sentence revert plan and only `Assisted-by:` for Claude. They
       also name the `fRootNode` leak as older than the PR.
    5. #1813 `pr/hda-cs8409` (opened 2026-12-22 on main `41e3a916cf`,
       worktree /Volumes/Source/pr-sound, 1,444 lines): the CS8409 sound.
       Two commits: `9cc0d55cfe` "hda: send one set of verbs at a time"
       (a per-controller mutex in hda_send_verbs(); it helps every HDA
       machine) and `c6bffc1805`, the driver. Kevin's reviewer, first pass:
       no blockers but three fixes, all made: the lock; closing the device
       now stops the amplifiers; only 24 bit, 44.1 kHz and at most four
       playback channels are accepted. Also: a value that cannot be read is
       never written back as 0 (it could clear the PLL enable), and a
       failed jack read keeps the output. Second pass: no blockers, one
       missed spot fixed. In the PR only a few log lines stay on (chips
       found, speaker/headphone switch, errors), as in the newer RenkuOS
       audio drivers; `macbook` keeps all of them on (`TRACE_CS8409`).
       Hardware in the PR: controller `8086:9d71` (PCI subsystem
       `8086:7270`), codec `1013:8409` subsystem `106b:3300`, from the
       syslog. The policy check fails only on the 1,000-line cap: a
       maintainer has to add the `oversize-approved` label (the user says
       drivers get it). The description lists which values come only from
       the macOS trace; a maintainer may compare the set-up code with the
       GPL sources. #1785 (felipedbene) will conflict a little in
       hda_codec.cpp. /renkuos-pr-review: no code blockers.
       Later the same day:
       - KevinAdams05 added the `oversize-approved` label; all 7 checks
         passed.
       - 12akakor (no write access) requested two changes, both done:
         drop the `Co-Authored-By:` line from both commits, and limit the
         hda.settings values (`apple_amp_volume 0` or a typo gave +24 dB;
         now anything that is not a whole number in range is ignored, and
         nothing louder than 0x48, the macOS level, is allowed). Also
         closed the stop race they pointed out. Their other points are
         kept for follow-ups, as the reply says: retry a failed amplifier
         write, drain `response_sem` before sending, copy only the buffer
         just filled, and send the lock commit on its own after a test on
         another real HDA machine (the Dell). They asked Kevin whether the
         GPL-sourced facts are fine under D3.
       - Mistake: rewriting the commits for that put the old main's tree
         on the newer main as parent, so the first commit undid ~18,000
         lines merged in between (md4c, Tegra, network fixes, BFS).
         Coldfirex caught it before any merge. Rebuilt on main
         `b2f4bd0324` with only the hda diffs: `c7bc10d663` (lock) and
         `9d9abd918e` (driver), 8 files, +1,471/-2; the hda folder is the
         one tested on the MacBook. Reply posted. Lesson: check
         `git diff --stat main` and each commit's size before any force
         push; worktrees share origin/main.
       - Coldfirex reviewed the clean branch (from reading the code):
         "Merge (no blockers found; needs an approval)". Optional ideas:
         copy only the newest buffer (already a follow-up), a comment
         that the driver assumes one CS8409, and the test tone and state
         dump only in trace builds. Thank-you posted: the single-codec
         comment comes with the next change to hda_cs8409.cpp (no push to
         #1813 for it), and the test tone and dump stay, as they only run
         with `apple_test_tone` or `apple_debug` and let users send a
         useful syslog without a special build.
       - 12akakor approved `9d9abd918e` on 2026-12-23 (no write access).
         They asked for the test of this code to be confirmed in the
         description: done the same day (it ran on the MacBook, with the
         headphones in and out while playing). Optional, not done: a
         short playback test on another machine with HDA sound, as the
         verb lock is used by every codec.
       - 2026-12-24: #1935 was merged and conflicted with the lock
         commit. Rebased onto main `574549a9fa` and force-pushed: head
         `23dd0f247f` (driver, unchanged), `b080ca9c2a` (lock), 8 files,
         +1,470/-2. Tested on the MacBook in build 4023 (speakers,
         headphones, recording), test note and reply posted. The push
         dismissed 12akakor's approval (they count as a write-access
         account); the reply asks them to look again. The old commits are
         in the local branch `hda-cs8409-before-rebase` on the M1 Mac.
       - 12akakor approved `23dd0f247f` and MERGED it on 2026-12-24.
    6. #2042 `pr/bfs-root-node-leak` (`882f4b361a`): frees the root node
       when it fails its check at mount (the leak named on #1802).
       Approved by KevinAdams05 and 12akakor, MERGED 2026-12-24 (evening;
       merge commit `2d1fad71eb`).
    7. #2057 `pr/bfs-failed-mount-journal` (`b9e974e5b7`, before `9beb3f63c7`):
       shuts down the journal when a mount fails later on. Before, its
       flusher thread was left behind and could panic. The reviewer agent
       found a race with that thread, so it is stopped first and the log is
       flushed twice. Tested on the MacBook with build 4026
       (usb-tests/bfs-test.sh): 150 damaged volumes refused, no thread
       left behind; a too small log 5 of 5. 12akakor approved it on
       2026-12-24; GitHub still asks for a review. Optional from that
       review: a refused mount could drop the bitmap repair instead of
       writing it. Rebased on 2026-12-25 after #1718 was merged: both changes
       in `~Journal()` are kept, and after the abort it calls
       FlushLogAndBlocks() instead of FlushDevice(), as the log entries are
       retired there now. The approvals of 12akakor, DruSatori and
       KevinAdams05 were for the version before (`989fc64664`), which GitHub
       showed as "review required" all the same. The new version was not
       tested on the MacBook. #1962 may still conflict.
    8. #2079 `pr/fat-failed-getblk` (`6aa7c44e2a`, opened 2026-12-24): no
       panic when the FAT driver can't read a block. Details in "Pulled
       and failing USB sticks". Approved by 12akakor on 2026-12-24; by
       convention it gets a second approval. Optional from that review:
       dosfs_mkdir() could return B_IO_ERROR when getblk() fails.
    9. #2080, MERGED 2026-12-26 (UTC), `pr/fat-no-panic-on-damage` (`0771f9c27d`):
       a damaged FAT volume refuses changes instead of a panic and a
       remount. Details in "Pulled and failing USB sticks". High-risk path:
       needs two approvals. Rebased on 2026-12-25 after #1791 was
       merged: `CHANGES_REFUSED` in #1791's O_TRUNC check, and the comment in
       dosfs_remove_vnode() that DruSatori asked for. The approvals of
       DruSatori and KevinAdams05 were for the version before.
    10. #2091 `pr/fat-block-overflow` (`246746dc08`, opened 2026-12-24):
       `BLOCK_TO_SECTOR()` calculates in 64 bits. On 32 bit x86, deleting a
       directory past 4 GiB discarded cached blocks 4 GiB lower, so new
       files of another directory were lost. Shown in QEMU x86_64 with a
       test-only uint32 cast (usb-tests/vm/ov-vm.sh), not on a real 32 bit
       system. fat_shell on macOS had it without any cast: don't use a
       fat_shell without this fix on images of more than 2 GiB. Not on
       `macbook`, as the 64 bit kernel is not affected.
    11. #2093 `pr/intel-tiled-no-port` (`b00959f932`, opened 2026-12-24):
       see "MacBook Air 2011". Not on `macbook` yet: main's version comes
       with the next merge once it is in.
    All six branches are in the worktree /Volumes/Source/pr-small on the
    M1 Mac.
    Review comments 2026-12-22 from Coldfirex (no write access, so not an
    approval): "Merge, no blockers" on all three. #1789: confirm both IDs
    are U-series only (Intel's list). #1790: nothing.
    #1790 and #1791 are high-risk paths (§4: busses and Jam, a file system
    write path), where REVIEW.md asks for a second approval. Each needs an
    approval from a write-access account. Don't push to these branches
    without the user's yes: a push cancels approvals. `macbook` still has
    the older versions of these commits; at the merge after they land,
    take main's version. #1790 (now merged) and #1802: approved by
    DruSatori on 2026-12-23, all checks green. Their commits still have a
    Co-Authored-By line; the user decided to leave them as they are, unless
    a reviewer asks. New commits get only `Assisted-by:`.
  - Order for what follows: SPI part 2 (see above); SPI
    part 3 once part 2 merges and RenkuOS answers the user's question
    about PRs over 1,000 lines (asked 2026-12-03, waiting). If the answer
    is no: split part 3 into 3a keyboard and driver core (~1,750) and 3b
    trackpad (~700). REVIEW.md also lists "a new self-contained driver in
    its own directory" as a class a maintainer can label
    `oversize-approved`. Part 4 last, without the media_keys filter as it
    is: RenkuOS handles those keys in Shortcuts and MediaPlayer now, and
    the filter overrides the user's Shortcuts.
  - #929 trackpad speed default: closed by the user 2026-12-03, as it
    changes every touchpad's default and was tested only on the MacBook.
    It stays on `macbook` (`b0d6a9e353`); offer again only if needed,
    with testing on other touchpads.
- Review before every PR (the user's rule since 2026-12-18), with Kevin
  Adams' tools from github.com/KevinAdams05/ClaudeSkillsAndAgents:
  - before opening: the `renkuos-code-reviewer` agent on the clean branch
    (copy `RenkuOS/CodeReview/renkuos-code-reviewer.md` to
    `~/.claude/agents/`);
  - open the PR as a draft (`gh pr create --draft`), which 12akakor asked of
    all contributors on 2026-12-25;
  - once the PR has a number: `/renkuos-pr-review <number>`, and fix what it
    finds (copy the
    folder `RenkuOS/PullRequestReview` to
    `~/.claude/skills/renkuos-pr-review`). It posts nothing;
  - when the checks are green: `gh pr ready <number>`.
  The seven PRs that were open on 2026-12-25 stay as they are.
  Both tools were current on 2026-12-25 (skill at `d3c208575f`). The skill
  checks for updates itself; compare the agent file with GitHub by hand
  before a new PR.
  They are installed on the M1 Mac only; each computer needs its own copy,
  then a new Claude Code session.
- Before preparing a PR, check RenkuOS's open PRs for the same files and
  hardware (see "Other people's PRs").
- Commit only after the user has tested on the MacBook.
- `git commit -s`, with the trailer `Assisted-by:` naming the model, for
  example `Assisted-by: Claude Opus 5.6`. No Co-Authored-By line, as
  reviewers object to it.
- Never commit Apple or Broadcom firmware; the user supplies it.
- New code is MIT with SPDX lines. Linux drivers (GPL) are used for facts
  only, never code; each file names its sources. Exception: the new
  brcmfmac PCIe files follow OpenBSD's bwfm(4) closely and carry its ISC
  notices, like the rest of that driver.
- The user handles their own logins.
- Testing: the user boots the nightly ISO (or installs a new .hpkg into
  /boot/system/packages and reboots) and sends the syslog via the FAT
  USB drive ("NEW FAT VOL"). Read it with `grep -a` (binary bytes).

## Other people's PRs (checked 2026-12-18, all 329 open ones; again 2026-12-21, 344)

New on 2026-12-25 (descriptions read, code not compared or tested):
- #2137 (ltouati): Space in Tracker opens a Quick Look previewer, through
  messages to `application/x-vnd.RenkuOS-QuickLook`. Tansu could support the
  same later.
- #2134 (Coldfirex): BFS, frees an inode whose vnode cannot be published.
  Edits `BPlusTree.cpp`, `Inode.cpp` and `Inode.h`; #2057 changes other
  files.
- #2141, #2142, #2144 (zelenoviy): x86 kernel (unmapping large ranges,
  floating-point control words across syscalls, the CPUs' time stamp
  counters). Once they are in main, test the next MacBook build with extra
  care.

New on 2026-12-21, comparing changed lines, not only files:
- #1438 (ltouati) adds the same `period == 0` guard in
  `intel_get_brightness()` as our Kaby Lake commit, on the same lines
  (returns B_UNSUPPORTED). Our brightness PR should leave the guard out.
- #1785 (felipedbene, digital-only HDA function groups) edits
  `hda_codec.cpp` next to our CS8409 hooks in
  `hda_audio_group_get_widgets()` and `hda_codec_new()`: a small textual
  conflict if both land, no clash in what they do.
- #1689/#1690 (touchpad, MouseInputDevice.cpp) and #977/#1772 (FAT
  kernel_interface.cpp) touch other parts of the same files: no conflict.
- Related to parked work: #1660 suspend to idle (camera and Wi-Fi sleep),
  #1777/#1778 Bluetooth A2DP audio, #1002/#1005-#1007 Bluetooth server
  rework.
- Many PRs (Tegra 2/AC100 and others) add lines to shared Jamfiles and
  build/jam/packages/Haiku only: one-line conflicts at most.


Most of the overlap is with ltouati, who works on the same Mac hardware.
Nobody else has an SPI keyboard or trackpad PR.

| Our work | Their PR | Plan |
|---|---|---|
| Camera | #1557: same driver name `facetimehd`, device 14e4:1570 and `/dev/video/facetimehd/0`, plus a media add-on; under review | Do not submit ours. Test theirs on the MacBook, then offer what ours adds (Camera preferences and others). |
| SMC temperatures, fans | #1618, #1619, on RenkuOS's own `apple_smc` (`drivers/power/apple_smc`, keyboard backlight, merged) | Ours is dropped: same add-on name, same device APP0001. Its source stays in `drivers/sensor/apple_smc`, not built. |
| Battery (#939) | #1439 and a part 2 (`acpi_sbs`): battery through the embedded controller | #939 is closed; wait for this one. Part 2 could replace ours or show the battery twice. |
| Volume, brightness, track keys | #1437 (hid_shared, Apple fn keys), plus Shortcuts and MediaPlayer in `main` | Do not submit the media_keys filter as it is. #1437 does not act on the SPI keyboard, whose descriptor has no fn usage. |
| Wi-Fi BCM4350 | #1358 is for the BCM4360 (14e4:43a0); #1518 edits `brcmfmac/driver.cpp` | Not a duplicate; a rebase if #1518 merges first. |
| Brightness | #1438 edits `intel_extreme/mode.cpp` | Conflicts with ours; rebase. |
| FAT | #977, #1615 edit the same file | Both merge cleanly with ours. |
| APFS | #1556 fixes userlandfs/FUSE for `apfs-fuse` | Merged on 2026-12-25. Our PR waits until we have tested against it; see `apfs-pr/in-kernel-plan.md`. |

### RenkuOS issues that touch our work (checked 2026-12-24, 62 open)

The user wants the open PRs finished first.
- #1449: a USB hub stays dead after a device behind it times out: xhci never
  aborts a timed out Address Device command. No PR found. Ask in the issue
  first, as DruSatori works on the same driver.
- #1448 (pulled USB disk): Coldfirex works on it.
- #1535: writes to NTFS sticks hang on real hardware, cause unknown.
- #1594 (pkgman with IPv6): #1847 refers to it.
- #1971: plan for hibernate, also on closing the lid; no PR yet.
- Wi-Fi firmware for a later PR: #1190 put the Raspberry Pi files into the
  tree; Atheros10kWifiFirmwares and #2019 download theirs during the build,
  pinned by SHA-256, as a package of their own. The second way would suit the
  BCM4350 (linux-firmware, LICENCE.broadcom_bcm43xx); ask the project lead
  about the license. Apple's camera firmware can't be passed on.

### Bugs from the "modern BeOS" project (checked 2026-12-25, not started)

That session collected 41 entries while running its programs and kernel work
on RenkuOS. Each was checked again by reading the source of RenkuOS main
(1 to 11 at `bec45c8f90`, 12 to 21 at `033e979ab6`, 22 to 33 at
`f26aa04d2a`); nothing was run, and no
PR or issue is open for them except where noted. The user wants the open PRs finished first.
`renkuos-bugs/simple-fixes.patch` holds that session's fixes for the entries
marked (patch), except those for PoorMan, which are only in that session's
`RENKUOS-BUGS.patch`. It applies to main and `macbook`, but has not been
built or tested on RenkuOS. The fixes for 12, 17 and 25 are not complete, see there. Give each area a PR of its own.

Confirmed, in the suggested order:

1. 32 bit: panic at start with an I/O APIC of 120 pins (seen on a Dell
   Inspiron 5559, RenkuOS 3779). `x86_descriptors_init()`
   (32/descriptors.cpp:573) reserves 98 and 99, and `ioapic_init()` then
   reserves pins 0 to 119. Since `9162db6d9c` (#244).
   - **That session's suggested fix aims at the wrong pins.** These numbers
     are counted from ARCH_INTERRUPT_BASE (32), and the system call gates are
     IDT entries 98 and 99, so 66 and 67 here. The old line (since 2011)
     reserves IDT 130 and 131, which nothing needs, and leaves the real ones
     free. Pin 66 or 67 (or an MSI given that number) would run into
     trap98/trap99.
   - So: reserve `98 - ARCH_INTERRUPT_BASE`, have the I/O APIC leave out pins
     66 and 67 on 32 bit, and let `ioapic_is_interrupt_available()` refuse
     them. 64 bit has no such gates.
   - Test: QEMU with an I/O APIC that reports 120 pins, and the Dell.
2. `reserve_io_interrupt_vectors()` (interrupts.cpp:626) calls
   `free_io_interrupt_vectors()` with the mutex held, which takes it again.
   Only after the panic in 1. (patch) Same PR as 1.
3. SoundRecorder, `ScopeView::ComputeRendering()`: reads two samples per
   frame whatever the channel count, so past the buffer with mono. (patch)
4. SoundRecorder, `VUView::_RenderLoop()`: a float level up to 127 (more above
   full scale) indexes an array of 52, on the stack. (patch) Also confirmed,
   not in the patch: 16 and 32 bit reach only 31, unsigned 8 bit is always 0,
   mono is read as stereo, and PlayFile() passes frames as the size in bytes.
5. multi_audio, `B_MULTI_GET_DESCRIPTION`: an empty list with a NULL pointer
   is refused since `2aea3b2266` (a security fix, so keep its checks for any
   count above 0). Our own media add-on always asks with a list, so only old
   BeOS programs notice. (patch)
6. ICOTranslator, saving with 32 bits: height not doubled, no mask, and the
   entry size uses the width where the height belongs. (patch)
7. WebPTranslator, saving: B_RGB24 is read as 4 bytes per pixel, past the end
   of the buffer; the unused byte of B_RGB32 becomes transparency. (patch)
   Wait for #2060 (approved, not merged), which changes the same file and
   brings a test to extend.
8. Terminal, TermParse.cpp:1880: the id of a hyperlink is up to 6 characters
   too long (`+ 3` should be `- 3`). (patch)
9. PCXTranslator, 16 colors: the palette is copied from `paletteInfo` instead
   of `colormap`. (patch) Version 5 files only, too.
10. ICOTranslator: one PNG entry makes identify() refuse the whole file. A
    feature more than a bug; no patch.
11. DeskCalc, `ExpressionTextView::SetValue()`: a result too long for the
    window whose shown decimals are all 9 is rounded wrongly. 1.9999... shows
    1/0000000, with a comma as separator 1-0000000, and that text is what the
    next calculation uses. Five comparisons (lines 277 to 342) take
    `CharAt()` for one character, but it returns the rest of the string.
    - **Comparing only the separator, as suggested, is not enough.** The
      carry code (from line 302) always drops a digit and raises the exponent,
      which is right for 9.999... but turns 99.999... into 100E1, that is
      1000. So a carry without scientific notation must keep the exponent.
    - Checked with `renkuos-bugs/deskcalc-rounding.py`, a model of the
      function, not in DeskCalc itself. To see it there: type 1.99999...
      (about 30 nines) and Enter in a narrow window. No patch. Open PRs touch
      CalcView.cpp and CalcWindow.cpp, not this file.

Added later on 2026-12-25, small programs, after 1 to 11:

12. PoorMan (web server), first of this group. `PoorManServer.cpp`:
    - The accepted connection inherits non-blocking mode from the listening
      socket, so a large file breaks off once the send buffer is full; a
      partial send() is ignored too. (patch)
    - A `Range:` request is answered with everything up to the end of the
      file. (patch, **not complete**: when the server ignores the range, for
      example because If-Range does not match, it answers 200 with the full
      length but still seeks to the start of the range. Seek to 0 when
      `got_range` is 0.)
    - Over the connection limit, the 503 is sent but the connection is never
      closed and `hc` leaks. (patch) The same leak when spawn_thread() fails
      is not in the patch.
    - "Clear log file" calls fclose(NULL) if the file can't be opened. (patch)
    - Before starting, read entry 21 of that session's list and ask the user.
13. SerialConnect, `XModemSender::BytesReceived()`: the first 'C' sends the
    first block and falls through into kNAK, which sends it again; every
    block then goes out twice. (patch)
14. SerialConnect, raw sending: `fFileSender` stays set after the file is
    sent, so typing is dropped until something is received, and that first
    data is dropped as well. The file object leaks. (patch)
15. Sudoku, `ProgressWindow`: a message still in the queue after Stop()
    shows the window again. (patch)
16. Devices: `item` still points at "Generate system information" when its
    target is set, so "Quit" goes to the view, which ignores it. (patch)
17. Pulse: `--deskbar` only stores the mode and opens the normal window;
    LoadInDeskbar() exists. (patch, **not complete**: LoadInDeskbar() also
    returns false when the replica is already there, so a second
    `Pulse --deskbar` still opens a window.)
18. MediaConverter: the details of a removed file stay, since
    `fInfoView->Update(NULL)` is never called. (patch)
19. ZipOMatic: a late line of output replaces "Stopped". (patch)
20. People, `PictureView::MouseDown()`: with a picture, the right button
    starts a drag too, so the menu opens only on the border. No patch.
21. LaunchBox: "Autostart" is saved and read back, but nothing in the tree
    uses it. No patch; decide whether to make it work or remove it.

Added in the evening of 2026-12-25 (22 to 33, read at `f26aa04d2a`; that
session's entries 29 to 41), in the suggested order:

22. RTFTranslator loses text. Reading: `\{`, `\}` and `\\` are dropped as
    unknown commands, with a space after them. Writing styled text: a line
    break becomes `\line` without a space, so the next word becomes part of
    the command and is lost. Writing plain text: the buffer has no
    terminating zero and leaks; text without styles is not escaped. (patch)
    #2077 (open) changes convert.cpp in another place.
23. Touchpad preferences: the two scroll speed sliders are saved as
    `(20 - value) * 3` but read back as `20 - step / 2`. A slider left at 14
    shows 11 the next time, and since every scroll setting saves both,
    changing any of them then makes scrolling slower. Affects the MacBook's
    trackpad too, so test it there. (patch)
24. Time, `ntp.cpp`: on 32 bit the fraction of a second always becomes 0, so
    the clock is set up to a second wrong. (patch)
25. DataTranslations: a translator can't be installed from another volume,
    the copying is a TODO. (patch, **needs work**: it writes straight into
    an existing file, so when replacing a translator a running program may
    still use the old one, and a failed copy loses it. Copy to a temporary
    name, then rename.)
26. Time, `_ShowOrHidePreview()`: Show() and Hide() are counted, and it calls
    them without looking. The list says two clicks on "Local time" do it, but
    a click on the selected button sends nothing. What does happen: with GMT
    set at the start, "Local time" never hides the preview; and after
    "Revert" on local time, one click on GMT does not show it. (patch, covers
    both)
27. Time: "Set time zone" does not enable "Revert": H_SET_TIME_ZONE never
    sends kMsgChange to the window, though CheckCanRevert() does look at the
    zone. Not in the patch; same PR as 26.
28. Both Belgian keymaps: keypad 1, 2, 3 without Num Lock have the codes of
    7, 8, 9. No other keymap has this. (patch)
29. `mvattr`: a failed open of the new attribute is not noticed (the wrong
    variable is checked), so an empty attribute is lost. `-f` with the same
    name twice deletes the attribute; from reading, one that is too large for
    the inode is emptied first and the copy loop then never ends. `-x` is
    documented but only fails, without a message. (patch, the message only)
30. MidiPlayer: the saved volume is read into `fWindowX`, so it is always 75
    at the start. (patch)
31. Workspaces: "Auto-raise" leaves "always on top" stored, which wins at the
    next start. (patch)
32. GLTeapot: closing the menu without a choice turns the object red, with no
    color marked. (patch)
33. Switcher, `PanelWindow::_UpdateShowState()`: tests the constants instead
    of `how`. **No visible effect found**: a window is only hidden before its
    first "show". So it is a cleanup. Real but rare: CaptureView uses
    `fLastTeam` and `fLastEvent` before they are set. (patch, both)

Left out: the sorting in DataTranslations (31 there). The bug is real, but
#2125 (open) removes that code. Its part is not in our copy of the patch.

Plausible, needs a test first:

- MediaPlayer can skip a playlist entry: the frame generator thread ends with
  `SetCurrentVideoTime(INT64_MAX)`, without the lock. NextFrame() takes the
  later of the audio and video times, so _CheckStopPlaying() can report the
  end of the file when a file is merely replaced. Not provoked on RenkuOS.

Already known: the missing panel port of the MacBook Air 2011, see "MacBook
Air 2011". The place is `DisplayPort::IsConnected()` (Ports.cpp:1875): it
gives up when the VBT lacks the port, before it reads the port register,
which says enabled (`dp_a: b0044004`). #1453, #1456, #1460 and #1945 change
Ports.cpp too.

Dropped: the TCP panic "bound endpoint not in hash" was issue #167, fixed by
#243 on 2026-10-31. It was seen on Haiku only.

Can't be checked from the source: a wrong disk write seen once on Haiku beta6,
never on RenkuOS (a test that overwrites a file in several pieces, remounts
and compares would be worth having); and GLUT's test23 and TuxType stopping
the whole machine under Dano's desktop, cause unknown.

## APFS in the kernel (decided 2026-12-19)

The read-only driver goes into the RenkuOS tree as a native kernel driver.
Details, test results, the next MacBook test and the PR conditions:
`apfs-pr/in-kernel-plan.md`.

- Branch `apfs-readonly`. Passed the MacBook test on 2026-12-19 with a 5 TB
  Time Machine drive, and every VM test.
- The same driver is on `macbook` since `5ee16a0b50`.
- The userland version crashed on the MacBook, through a bug in userlandfs
  that is fixed on `apfs-userland`.
- #1556 was merged on 2026-12-25. No PR before we have tested against it and
  the user says go.
- Open question to the user: optional package or in every image.
- **Images built before `5ee16a0b50` contain the old driver from before the
  reviews. Do not plug unknown APFS drives into a machine that runs them.**
  The image of 2026-12-19 (hrev60072+3425) has the new driver. The Dell needs
  it too before an unknown APFS drive is plugged in there.

## Done (all on `macbook`, tested unless noted)

- apple_spi: internal keyboard and trackpad (SPI), media keys package.
- Volume, mute, brightness (F1/F2) and media keys (F7-F9) via the
  media_keys input_server filter.
- intel_extreme: Kaby Lake ULT GT3 treated as mobile (brightness works).
- hda (CS8409): speakers, headphone jack, internal microphones. Values
  checked against the datasheets in `11798e28dd`; what is missing is in
  section 10 of sound-cs8409-design.md.
- FaceTime HD camera (5 commits): driver `facetimehd`, test tool
  `facetimehd_capture`, media add-on (CodyCam works, ~30 fps), Camera
  preferences app, package `facetimehd.hpkg`.
- Camera, 3 more commits: picture settings kept across
  restarts (~/config/settings/kernel/drivers/facetimehd); camera powered
  down 15 s after use; any even picture size up to 1280x720 (tested
  64x48 to 1280x720 at 30 fps), Mirror and Picture size settings, and
  CodyCam's Video settings with the same controls as the Camera prefs.
- Camera in a web browser (2026-12-02): online webcam tests work in
  Iceweasel, through the same media add-on as CodyCam. Other browsers the
  user tried showed no camera: they lack camera support, not a driver
  problem.
- Merged RenkuOS `main` (711 commits) on 2026-11-25; nightly tested on
  the MacBook, including a fresh install with the camera files built in.
- Merged RenkuOS `main` again (365 commits, to `2b9cf5a15e`) on
  2026-12-02 (`ccb3c2bf6f`): one Jamfile conflict, and RenkuOS now has
  our Bluetooth server fix, so ours was dropped. Its new FAT filename code
  did not build in fs_shell on macOS (size types); fixed in `53cb8233e6`,
  worth offering RenkuOS. Nightly tested on the MacBook, no issues.
- Battery back after that merge (`f476cf1aaa`, `0f38b2a7c3`): PowerStatus
  said "no supported battery". Two RenkuOS changes from the merge check
  a device's _STA and treat "not present" as final: the bus manager made
  no node for such a device (`ef3b512997`) and acpi_battery marked such a
  battery absent for good (`8782163075`). On Apple hardware the bus
  manager answers _OSI("Darwin"), and the firmware then answers the
  battery's _STA as for macOS (which reads the battery through the SMC),
  while _BIF and _BST work. Now battery devices (PNP0C0A) always get a
  node, and acpi_battery ignores _STA on Apple hardware (SMBIOS vendor,
  as for _OSI). The _STA value itself was not read on the MacBook; the
  fix rests on the battery working before the merge and on Linux. Tested
  on the MacBook: battery shown. Worth offering RenkuOS.
- Trackpad and keyboard names in Input (2026-12-02):
  - `1212c00b37`: the trackpad was published as input/mouse/spi/N, so
    input_server named it "SPI Mouse 1" and the Input preferences showed
    the mouse panel (their trackpad panel needs "Touchpad" in the name,
    which input_server gives devices under input/touchpad). Now
    input/touchpad/spi/N: "SPI Touchpad 1" with the trackpad panel (speed,
    tapping, scrolling). A speed set in the old mouse panel is not kept.
  - `b0d6a9e353`: trackpads get their own speed scale
    (kTouchpadSpeedBase = 23170 in touchpad_settings.h): the slider's
    middle and default is 185360, what 75% of the old (mouse) scale gave,
    about 2.8 times a mouse's default; the slider now changes smoothly
    (it rounded the power of two before scaling: only 7 speeds). The
    mouse add-on now takes a touchpad's speed from its touchpad settings
    (or the touchpad default), not from the per-device mouse speed, which
    started at a mouse's default. This applies to every touchpad: test
    on another laptop before offering it to RenkuOS.
  - `34b2656f58`: the media keys (a second keyboard) are published as
    input/keyboard/spi/media/N, so Input lists "SPI Keyboard 1" and
    "Media Keyboard 1" instead of two SPI keyboards. input_server's
    naming rule was left alone (changing it would rename the sony_snc,
    hyperv_kbd and soc_buttons keyboards too).
- APFS, read-only (branch `apfs`, 5 commits; see apfs-readonly-design.md):
  containers and volumes, folders, files, symlinks, hard links, extended
  attributes, compressed files (every decmpfs type: LZVN, LZFSE, zlib,
  type 4 since `9b7dae4981`), names in any Unicode form and, on
  case-insensitive volumes, any case (`bd51ec5568`), programs run from
  APFS, free space as macOS reports it; package `apfs.hpkg` (optional
  image package APFS). Tested on images and on two 4 TB macOS SSDs.
- Built-in Wi-Fi, BCM4350 (4 commits; see
  wifi-bcm4350-plan.md): the brcmfmac driver gained a PCIe side (firmware
  start, msgbuf rings on MSI, data path with a flow ring per priority)
  under its existing Wi-Fi logic, and both buses now share the chip code
  (brcmf_chip.cpp). Scans, joins WPA2 networks, DHCP, ping with no loss;
  leaving, dropped links and moving to another access point all
  reconnect; 5 GHz at 400 Mbit/s; real link rate and signal in ifconfig.
  Package `broadcom_wifi.hpkg` (optional image package BroadcomWifi).
- Apple SMC sensors (`1df69d3307`): no longer built since the merge of
  2026-12-18, so there are no temperatures or fan speeds until RenkuOS's
  #1619 merges. Do not install an old `apple_smc.hpkg` on newer images:
  RenkuOS's driver has the same name. What it was: new driver
  `drivers/sensor/apple_smc/` for the ACPI device APP0001 (ports
  0x300/0x304 from _CRS). Read only; `cat /dev/sensor/apple_smc/0` lists
  each fan (current/min/max rpm) and every sp78 temperature key, common
  ones named; one set of readings in the syslog at boot. On the MacBook:
  798 keys, 33 temperatures, one fan; idle 42 C with the fan stopped, full
  load 82 C and 1380 rpm. Package `apple_smc.hpkg` (optional image
  package AppleSMC). Install it with pkgman (see below).
- Hardware survey (2026-11-26, survey/survey.sh on "NEW FAT VOL", lost
  with the drive on 2026-12-02): the
  battery, AC adapter, lid, power button (ACPI drivers), ambient light
  sensor (acpi_als) and keyboard backlight (apple_spi) already work.
  Bluetooth was missing (now done, below); sleep still is (no system
  suspend). The list of planned drivers (planned-drivers.txt on the
  drive) was lost with it.
- Bluetooth (`eb5a1d7a42`, `3eb18cea42`, `a64f268c0d`, `dc95a9440d`,
  `f1047b0513`): the BCM4350's Bluetooth sits on the Intel LPSS UART
  URT0 (PCI 8086:9d27) as ACPI BLTH (BCM2E7C), not on USB. New driver
  `drivers/bluetooth/bcm_uart/`, an H4 transport publishing
  `/dev/bluetooth/h4/bcm_uart/0` (the server wants a folder per driver
  below h4). On open: Apple's ACPI methods power the chip (BTPD, BTPU,
  BTLP(0)); the port runs at Apple's "baud" property, 3 Mbaud (not
  Broadcom's usual 115200), 8N1 with RTS/CTS; wait for CTS (~570 ms);
  send HCI Reset (from ROM the chip refuses configuration until reset,
  and the server sends none); register with the HCI layer; receive on
  IRQ 20 into a ring (polls only if the interrupt fails). Do not set the
  16550 OUT2 bit: with it the chip never raised CTS. Chip: "BCM4350C0
  UART 37.4 MHz Gamay", Bluetooth 4.2, runs from ROM (linux-firmware
  has no patch for it). Also a fix in RenkuOS's bluetooth_server
  (`3eb18cea42`): it never answered Set Event Mask / Write Simple
  Pairing Mode, so the preferences hung on any 2.1+ controller.
  Tested on the MacBook: the preferences show the controller, discovery
  finds devices and their names, pairing with a phone (Secure Simple
  Pairing, numeric comparison), encryption, ACL data both ways. Package
  `broadcom_bluetooth.hpkg` (install with pkgman). Debugging:
  "trace_packets true" in ~/config/settings/kernel/drivers/bcm_uart.
  Overlap: DruSatori opened #2016-#2019 on 2026-12-24, `h4bcm`, an H4
  driver for the Raspberry Pi 4's Broadcom Bluetooth, with a patch file
  loader meant to be shared. Compare with it before offering ours.

## Standalone drivers and edits to RenkuOS code

Compared with RenkuOS main `7b0177e735`, the merge base before
2026-12-02 (changed-files.txt is from then too; the merge base is now
`2b9cf5a15e`). Five
drivers are standalone: only new folders, plus the build registration (one
`SubInclude` line in the parent `Jamfile`, `HaikuPackages`,
`OptionalPackages`). They can go into any RenkuOS tree by copying their
folders and adding those lines.

| Driver | Package | New code |
|---|---|---|
| APFS (read-only) | `apfs.hpkg` | `file_systems/apfs/` (with LZFSE), test shell and image scripts in `src/tests/` |
| Apple SPI keyboard and trackpad | `apple_spi_input.hpkg` | `drivers/input/apple_spi/` (the SPI bus manager, in RenkuOS, and `busses/spi/pch/`, since `c4117f02d6`, are in the system package), `input_server/filters/media_keys/` |
| FaceTime HD camera | `facetimehd.hpkg` | `drivers/video/facetimehd/`, media add-on, Camera preferences, `facetimehd_capture` |
| Apple SMC sensors (not built any more) | `apple_smc.hpkg` | `drivers/sensor/apple_smc/` |
| Bluetooth on the LPSS UART | `broadcom_bluetooth.hpkg` | `drivers/bluetooth/bcm_uart/` (needs RenkuOS's bluetooth_server from `2b9cf5a15e` on, or the fix below) |

These changed existing RenkuOS code, so they must be merged into each
tree's version of those files:

| Change | Existing files edited |
|---|---|
| CS8409 sound | `hda_codec.cpp`, `hda_multi_audio.cpp`, `hda` `Jamfile` (new `hda_cs8409.*` holds most of it) |
| BCM4350 Wi-Fi | `brcmfmac` `brcmf.cpp`, `brcmfmac.h`, `driver.cpp`, `Jamfile` (PCIe side in new files) |
| Kaby Lake brightness | `intel_extreme` `mode.cpp` and the graphics `driver.cpp` |
| EFI start-up fix | `boot/platform/efi/arch/x86_64/arch_start.cpp` |
| FAT driver fixes | `file_systems/fat/kernel_interface.cpp` (`dosfs_mkdir`, `dosfs_open`) |
| Bluetooth server fix | `servers/bluetooth/LocalDeviceImpl.cpp` (two replies); in RenkuOS `main` since the 2026-12-02 merge, so no longer an edit |
| fs_shell size types | `headers/private/fs_shell/fssh_convertutf.h` (`53cb8233e6`; build fix on macOS) |
| Battery on Macs | `bus_managers/acpi/Module.cpp` (`f476cf1aaa`), `drivers/power/acpi_battery/acpi_battery.cpp` (`0f38b2a7c3`) |
| Trackpad speed | `headers/private/input/touchpad_settings.h`, `add-ons/input_server/devices/mouse/MouseInputDevice.cpp`, `preferences/input/InputTouchpadPref.cpp`, `InputTouchpadPrefView.cpp` (`b0d6a9e353`) |

Every edited file, with line counts: changed-files.txt.

## Camera: files the user must supply

Both go in `/boot/system/non-packaged/data/firmware/facetimehd/` on the
MacBook. A fresh ISO wipes them unless the `AddFilesToHaikuImage` block in
`UserBuildConfig` (above) builds them into the image; otherwise copy them
again after reflashing. Never commit them.

- `firmware.bin` (sha256 240ef2e9...4330, 1,417,220 bytes): from
  AppleCameraInterface in macOSUpdCombo10.12.6.dmg; gzip at offset 81920,
  602,903 bytes. The pkg payload is pbzx; decode it and extract
  `*AppleCameraInterface*` with cpio.
- `1571_01XX.dat` (md5 083cf784ca19bf7d5698096eec636879, 18,652 bytes):
  from AppleCamera.sys in Boot Camp package 041-89042 (BootCampESD.pkg),
  WindowsSupport.dmg, AppleCamera64.exe (solid RAR, needs `unar`);
  `dd bs=1 skip=1937824 count=18652`.

## Wi-Fi: files the user must supply

`brcmfmac4350c2-pcie.bin` (608 KB; the MacBook's chip is revision 5) and,
for later chip revisions, `brcmfmac4350-pcie.bin`, from linux-firmware
(`brcm/`), go in `/boot/system/non-packaged/data/firmware/brcm/`. The
UserBuildConfig block above puts them into personal images. Never commit
them.

## Open items

Each item ends with its issue(s) on github.com/Drake3d/renkuos-macbook.

1. Wi-Fi: test on a Raspberry Pi 4/400 (the SDIO side now uses
   brcmf_chip.cpp). On 2026-11-26 it built for arm64 with no warnings and
   every kernel symbol it uses resolves against the arm64 kernel.so; not
   run on a Pi yet. 32-bit x86: all sources compile with GCC 13
   (i586, kernel flags, no warnings), but it is not linked and not
   compiled with GCC 2.95 (see "Other architectures"). Tested
   on the MacBook: Network preferences, 5 GHz at 400 Mbit/s, a 140 MB
   download (at least 19 Mbit/s), uploads at ~27 Mbit/s, idle. Not tried:
   sleep (RenkuOS has no system suspend). For speed tests use
   cdn.kernel.org: Cloudflare's __down sends curl 1 byte and
   speedtest.tele2.net did not answer.
   Issues: [#4](https://github.com/Drake3d/renkuos-macbook/issues/4), [#5](https://github.com/Drake3d/renkuos-macbook/issues/5).
2. CodyCam's Video settings use the generic media theme window; making it
   look like the Camera prefs needs a CodyCam change, shelved by choice
   (codycam-settings-plan.md).
   Issue: [#6](https://github.com/Drake3d/renkuos-macbook/issues/6).
3. Camera: sleep and wake (needs system suspend). RenkuOS merged suspend
   to idle (#1660) on 2026-12-22; it is in `macbook` since `7d84a7573f`,
   not tried on the MacBook yet.
   Issue: [#7](https://github.com/Drake3d/renkuos-macbook/issues/7).
4. Speakers sometimes silent until a reboot (seen once): on recurrence,
   try Media preferences > Restart media services and save the syslog.
   Cause unknown. The amplifiers recover from their own faults without
   limit, so a set-up write that failed is the likelier cause; the driver
   logs a timeout ("timed out") but does not try again. Since `b5ba0fe71a`
   (2026-12-22) codec commands from two threads can no longer collide (a
   collision could silence the speakers until playback restarted), and a
   failed read is no longer written back as 0, so this may be fixed.
   The MacBook runs the packaged hda again (2026-12-19). After a
   reinstall that keeps the partition, /boot/system/settings/packages from
   a driver test survives while the test driver does not: the packaged hda
   stays hidden and there is no sound. Run uninstall.sh from sound-test/
   on the USB drive, before or after installing, and reboot.
   Issue: [#8](https://github.com/Drake3d/renkuos-macbook/issues/8).
5. APFS: sealed volumes (every macOS 11+ System volume, and the cryptex
   images in Preboot) do not mount: their file-system tree nodes fail the
   checksum check ("bad checksum in block ..."), as sealed trees are
   protected by hashes instead; data volumes are not sealed. FileVault
   volumes; write support. Snapshots were skipped by choice (unlikely to
   be needed on RenkuOS); the started code (listing them at mount, a
   "snapshot=" mount option) is in apfs-snapshots-shelved.patch on this branch,
   untested: macOS will not create snapshots on disk images, even as root
   (fs_snapshot_create needs an Apple entitlement). A way to test them
   now: a finished Time Machine backup on the "APFS Test" drive is a
   snapshot (see "Time Machine test drive").
   Issues: [#9](https://github.com/Drake3d/renkuos-macbook/issues/9), [#10](https://github.com/Drake3d/renkuos-macbook/issues/10), [#11](https://github.com/Drake3d/renkuos-macbook/issues/11).
6. FAT driver (RenkuOS's own code): the two panics fixed in `c680fd5d2a`
   were tested on the MacBook except for overwriting a file on a volume
   mounted read-only, the exact case of the second panic. Images before
   `c680fd5d2a` still have both panics: do not mkdir -p or overwrite
   files on FAT drives with them (dragging in Tracker is safe).
   Issue: [#12](https://github.com/Drake3d/renkuos-macbook/issues/12).
7. Installing a package by copying it into /boot/system/packages can
   fail: the package daemon may read it while it is still being copied
   ("failed to init package for file") and never activates it. Use
   `pkgman install <file>.hpkg` (macbook-drivers/install.sh does).
   Issue: [#13](https://github.com/Drake3d/renkuos-macbook/issues/13).
8. Bluetooth: not tried yet: a Bluetooth mouse or keyboard
   (bluetooth_hid), audio (SCO is not supported by bcm_uart). RenkuOS's
   own gaps seen in the tests: L2CAP does not answer an information
   request for extended features ("unhandled information request type
   2"); the server decodes neither Broadcom's vendor event nor event
   0x3d; a paired phone had to pair again after the test scripts
   restarted the server (the link key may not be saved). bcm_uart.cpp is
   1210 lines; splitting the serial port code out would read better.
   Issues: [#14](https://github.com/Drake3d/renkuos-macbook/issues/14), [#15](https://github.com/Drake3d/renkuos-macbook/issues/15), [#16](https://github.com/Drake3d/renkuos-macbook/issues/16), [#17](https://github.com/Drake3d/renkuos-macbook/issues/17), [#18](https://github.com/Drake3d/renkuos-macbook/issues/18), [#19](https://github.com/Drake3d/renkuos-macbook/issues/19).
   Paused 2026-12-02: someone else is updating RenkuOS's Bluetooth.
   Fixes for #16 (answer the extended features request), #17 (the link
   key was read back wrongly from the saved file, saved only on a clean
   quit, devices listed twice) and #18 (event 0x3d named and both 0x3d
   and 0xff ignored quietly) are in bluetooth-fixes-shelved.patch on this
   branch; built, not committed. On the MacBook the phone paired, but
   after a reboot Preferences listed no device; not yet explained (test 5,
   bt-test/check6.sh on the USB drive, was not run, and was lost with the
   drive). RenkuOS changed L2CAP a lot on 2026-12-21 (merged here in
   `46ae88ba85`); the shelved patch, #16 in particular, may no longer
   apply or be needed. Check RenkuOS's
   Bluetooth changes before picking this up again.
9. GitHub Actions on this repository (2026-11-29): the inherited RenkuOS
   CI is set up and on again. `ci:` commit `796182f59a` builds x86_64 and
   x86_gcc2h only (no arm64; leave that commit out of anything offered
   to RenkuOS). RenkuOS's hrev60071/hrev60072 tags are pushed here (the
   nightly names its build from them). The `toolchain` workflow built
   ghcr.io/drake3d/cross-compiler (x86_64 in 45 min, x86_gcc2h in 34 min),
   made public; it reruns every Monday. `nightly` (daily 05:00 UTC,
   publishes a "nightly" release) and `pr-gate` are enabled again. CI
   images use CI's own UserBuildConfig: no personal packages, no
   firmware. If the nightly fails at "Brand the build" again, newer hrev
   tags from RenkuOS may be needed here.
   The nightly of 2026-12-19 failed at once ("cross-compiler ... not found"):
   the merge of 2026-12-18 pins buildtools in `.github/toolchain.pin`, and no
   compiler image existed here for that pin. After a merge that changes that
   file, run the `toolchain` workflow on `macbook` before the nightly. Done
   on 2026-12-19 (toolchain run 50485775435, 45 min). The nightly after it,
   run 50490058607, passed: `c4117f02d6` builds and boots in QEMU on x86_64
   and x86_gcc2h, published as build00025.
   No issue: CI set-up notes only.
10. Shelved by choice: picking the trackpad size from the Mac's SMBIOS
   model (all nine SPI MacBooks mapped to their pads) instead of assuming
   the 13 inch pad until the pad reports itself; built, not tested;
   trackpad-machine-model.patch on this branch.
   Issue: [#20](https://github.com/Drake3d/renkuos-macbook/issues/20) (closed).

11. Dell Inspiron 5559 (second test machine): RESOLVED 2026-12-18. Its
   I2C trackpad, silent on RenkuOS before, works with the image of
   2026-12-18 (RenkuOS main `76688df9fd`). Probably RenkuOS's new
   Precision Touchpad handler in i2c_hid, or its pch_i2c fixes; not
   checked which. The same image boots there with the pch_spi driver. No
   log was saved, so it is not known whether the Dell has an LPSS SPI
   port enabled.

12. IPv6 on the MacBook (2026-12-20): with IPv6 on, Wi-Fi was slow,
   HaikuDepot did not load and SoftwareUpdater timed out; with IPv6 off
   in Network preferences it downloads. Likely cause, not proven on the
   MacBook: the installed image (hrev60072+3488) sends IPv6 internet
   traffic from its link-local address. QEMU packet captures show that
   address with this image and the right one with hrev60072+3524, which
   has RenkuOS/Source#1268. A real IPv6 download was not tested: the
   M1 Mac's network has no IPv6. The connection in use also drops out at
   times, which can look the same.
   Decision (user): stay on IPv4, which works, and wait until all of
   RenkuOS's IPv6 PRs are merged; then merge, rebuild from scratch and
   test with IPv6 on. Open on 2026-12-20: issue #1594 (pkgman does not
   fall back to IPv4), PRs #1724 (on-link neighbours) and #1462
   (net_server IPv4 autoconfiguration), all in RenkuOS/Source.
   2026-12-24: #1724, #1665 (a TCP connect fails at once when the network
   reports the host unreachable) and #1815 (pkgman falls back to IPv4) are
   merged and in build 4024. Still open: #1462, and issue #1594 is not
   closed yet. Not retested with IPv6 on.
13. Wi-Fi chip stuck after a session that ended suddenly (2026-12-20):
   in the next starts brcmfmac logged "chip does not answer (chip ID
   reads all ones)" and there was no Wi-Fi device. The PCI subsystem ID
   read 106b:0131 instead of 106b:0170; restarting did not clear it.
   Wi-Fi came back after the advice to shut down fully (not restart),
   unplug and wait 30 s, then reset the SMC if needed; which step did it
   was not recorded. How that session ended is not known either. Idea,
   not started: have the driver wake or reset the chip and try again
   instead of giving up.

Done since the merge check list: the input selector and display moves
work on the merged tree, and the MacBook runs the packaged hda and fat
again (the test copies are gone with the 2026-11-26 image).

## Notes in this branch

- camera-facetimehd-design.md: camera hardware, sources, phase results.
- sound-cs8409-design.md: CS8409 audio design and provenance, the datasheet
  check (section 9) and what is missing (section 10).
- wifi-bcm4350-plan.md: Wi-Fi plan and the result of each phase.
- spi-pr2/: the SPI controller PR #1961 as of 2026-12-24: the patch and the PR text.
- spi-tests/: tests for the SPI keyboard, run on the MacBook from a USB
  drive. run.sh (with count.sh and capslight.c, which has to be compiled
  first) switches the caps lock light and counts garbled answers;
  stress-run.sh is the 15 minute stress run.
- renkuos-bugs/: simple-fixes.patch, untested fixes for the bugs from the
  "modern BeOS" project (see that section), and deskcalc-rounding.py, which
  shows the DeskCalc one.
- apfs-pr/: in-kernel-plan.md (the current APFS direction); userland-plan.md
  (the version before it) and hold-and-talking-points.md (the review of the
  kernel driver), both kept for reference.
- todo-next-week.md: the to-do list for the week of 2026-11-30.
- bluetooth-fixes-shelved.patch: the paused Bluetooth fixes (#16-#18).
- apfs-snapshots-shelved.patch, trackpad-machine-model.patch: shelved
  changes (`git apply` them on `macbook` to pick them up again).
- changed-files.txt: every existing RenkuOS file we changed, with line
  counts, grouped by feature.
- codycam-settings-plan.md: shelved plan for CodyCam's settings window.
- exfat-test/: the scripts that showed the exFAT driver bug.
- fat-test/: fat-test.sh, the FAT32 checks for #1791. Run it on RenkuOS from
  a copy outside the FAT32 stick, as it unmounts the stick:
  `bash ~/fat-test.sh /NEWFATVO`.
- usb-tests/: bfs-test.sh and fat-pull.sh ERASE partitions on the stick
  NEW-TEST.
  bfs-test.sh (#2042, #2057, #1828) and fat-pull.sh (#2079, #1892; it asks
  for four pulls; its argument is the build number it expects, default
  4028). Both save their results next to the script, so start them from
  another stick. bfs-test.sh also needs its damaged volume images next to
  it; they are not in git, but on NEWFATVO in bfs-test/. vm/fp-run.sh runs fat-pull.sh in QEMU and pulls the
  virtual stick itself; it expects the layout of the M1 Mac's scratch
  folder and a bfs_shell for the host.
  fat-damage/run.sh (#2080) erases nothing: it uses the damaged FAT16 image
  next to it (20 of 400 files marked free) and, if there is one, a partition
  named FATPULL, where it deletes the folders pull*. It is on NEWFATVO in
  fat-damage/; its argument is the build number, default 4029. The same in
  QEMU: vm/dg-run.sh `<iso> <tag> [dg-vm.sh|dgr-vm.sh]` (dgr-vm.sh replaces
  damaged files). It needs broken.img, a disk image with the unpacked
  damaged.img as its partition at sector 2048.
  vm/jr-run.sh `<iso> <tag> <script> <disk images>...` (#2057) runs jr-vm.sh
  (refused mounts of damaged BFS volumes; needs the lk-*.img images of the
  M1 Mac's scratch folder) or nu-vm.sh (normal BFS use on an empty image that
  starts with BFSUSE, then checkfs). On macOS, the tree's grow_test.sh needs
  a `head` that knows `-c 150M`, or it tests with empty files.
  vm/ov-vm.sh (#2091) runs in the same way, with a 6 GiB FAT32 volume that
  has /dira at cluster 3000 and /dirb at cluster 1051576 (4 KiB clusters).
  vm/fat-nextfree.py `<image> <cluster>` sets where fat_shell puts the next
  directory.
- apfs-readonly-design.md: APFS driver design, results, and the places
  where real volumes differ from Apple's reference.

## MacBook Air 2011 (13 inch, MacBookAir4,2)

A second Mac of the user, with RenkuOS's own builds, not ours
(hrev60072+3779 on 2026-12-24). Intel HD 3000 (8086:0116), 1440x900, EFI
boot.

- The problem: with intel_extreme the picture was cut into columns of 128
  pixels; only fail-safe video worked.
- The cause: Apple's firmware starts with an X-tiled frame buffer behind
  fences. The accelerant disables the fences, but clears the tile mode only
  in Pipe::Enable(), through a port. The VBT does not list the internal
  DisplayPort, so there is no port ("No ports connected").
- The fix, #2093: program_pipe_color_modes() clears the tile mode as well.
  Tested on the Air: the picture is right; plane A control 0x98004400
  before, 0x98004000 after.
- The test, air-video/run.sh, needs an intel_extreme.accelerant next to it.
  It installs that in /boot/system/non-packaged/add-ons/accelerants for one
  start, saves the log after a minute, and turns fail-safe video on again.
  `result` copies the result, `keep` keeps the driver, `remove` removes it.
  It accepts hrev60072+3779 to +4223, the versions the driver was checked
  against. The driver used is on the stick NEWFATVO, folder air-video.
- When #2093 is in the RenkuOS version on the Air: `run.sh remove`, as the
  file there would keep hiding the driver of the package. That turns
  fail-safe video on, so switch it off again in
  ~/config/settings/kernel/drivers/kernel.
- Still open: the driver does not find the panel, so probably no
  brightness, no screen off, and only 1440x900 looks right. Accepting the
  port is a bigger change: the VBT also says 1280x800, which is wrong.
- The "modern BeOS" project (Dano) uses the same accelerant on this Air, and
  logged "engine locked up" there, so 2D acceleration is a question too.

## arm64 on Apple Silicon (future project)

The user offered DruSatori help with arm64, for once the MacBook Pro work
is done and running. The current PRs come first.

- Where RenkuOS is (2026-12-24): Tier 2. Every PR builds and starts arm64,
  but a failure does not block. Nightlies have an arm64 disk image and an
  ISO (made for Parallels Desktop on Apple Silicon). Most arm64 work is by
  DruSatori, with about 16 arm64 PRs open.
- A first way to help: test Dru's open PRs in a VM on the M1 Mac.
- The build folder on the M1 Mac: worktree /Volumes/Source/arm64, plain
  origin/main (`a6a0963b5c`), output in generated.arm64. Its
  build/jam/repositories/HaikuPorts/arm64 is changed by packages.sh, as in
  the PR check: don't commit that.
- The steps, scripts in arm64/ (the paths in them are this Mac's; shim/ is a
  folder with a `sha256sum` for macOS):
  1. In generated.arm64: `../configure -j6 --cross-tools-source
     ../../buildtools --build-cross-tools arm64 --distro-compatibility
     default --no-downloads`. Buildtools are at 33d46bf5c3, the project's
     pin.
  2. packages.sh gets the 361 packages (930 MB) from the RenkuOSPorts
     release `arm64-packages`, and checks them.
  3. build.sh <log> builds @nightly-mmc, giving haiku-mmc.image.
  4. vm.sh <image> <name> [hvf|tcg] starts it in QEMU, hvf being directly on
     the processor.
- State 2026-12-24: all four steps work. `a6a0963b5c` (hrev60072+4223)
  reaches the Welcome window with hvf in 41 s, no panics.

### RenkuOS on the Mac itself (goal, not started)

The goal is the same as for the MacBook Pro: all devices working on the M1
Pro Mac (MacBookPro18,1, chip t6000), next to macOS, in about 50 GB.

- Not possible yet. arm64 knows only the GIC interrupt controllers, its FIQ
  handler panics (Apple's timer should arrive as FIQ), and there are no
  drivers for Apple's DART, USB or SSD. The boot loader does know Apple's
  serial port. No PR found for Apple's chips: tell Dru before starting.
- Order: 1. interrupts (AIC2 on this chip) and timer; 2. DART and USB, to
  run from a stick; 3. keyboard and trackpad; 4. SSD, then the partition.
- Boot setup: Asahi's installer, choice "UEFI environment only" (m1n1,
  U-Boot and an EFI partition, about 3 GB), starts any EFI system from USB
  or the SSD. Aurora Silicon (beta of 2026-12-22, built on Asahi) has such
  a choice only in its source, not on its download page; its advantage is
  M4 to M6. Look again when it is out of beta.
- Space: Asahi keeps 38 GB free for macOS. Local Time Machine snapshots
  blocked any shrinking on 2026-12-24. Nothing found about macOS 27.4 (a
  beta is on this Mac). Full backup first.
- Sources (user's decision 2026-12-24: stay on the RenkuOS side, not the
  Haiku side, which does not allow LLM work; so not Sam Roberts' Haiku
  branch). File headers checked that day:
  - OpenBSD sys/arch/arm64/dev, ISC, can be ported with the Ported-from
    trailers: aplintc (interrupts), apldart, aplns (SSD), aplsart, rtkit,
    aplspi, aplhidev (keyboard, trackpad). Not checked yet whether they
    cover the t6000.
  - Asahi Linux mailbox, rtkit, sart: GPL-2.0 or MIT, can be ported as MIT.
  - Asahi's aic, dart, nvme, spi, pinctrl, spi-hid, and the m1n1 files
    looked at: GPL, for facts only.

## Power saving and sleep (future project)

The user's plan (2026-12-23): once all our own additions are merged into
RenkuOS, we may lead this work. Until then: watch what others add, and look
at the first item below. The sleep issue in this repository is #7.

State of RenkuOS main on 2026-12-23, read in the code:
- Works: slower and resting CPUs when idle, screen off through the screen
  saver settings (if the graphics driver can), and closing the lid (#530):
  screen off, scheduler in power saving mode, Wi-Fi down; undone on opening.
  It does not sleep. No test of the lid on this MacBook is on record.
- The power button only shuts down. Deskbar's "Suspend" is built only with
  APM and does nothing.
- Sleep: only suspend to idle (#1660, merged 2026-12-22, `systemsleep`). No
  driver is suspended (the device manager never calls the `suspend` and
  `resume` hooks) and none registers as a wake source, so only a timeout
  ends it. Its author measured no saving yet. The author plans the
  devices' suspend, then the drivers, then wake sources, as separate PRs.
- ACPI sleep states are used for power off only. No automatic sleep, no
  hibernate found.

To do:
1. HWP (the CPU's own speed control) is off on the MacBook since build 4020;
   in 3772 it was on ("HWP active" in the syslog). It came with #1538, which
   tells the firmware through `_OSC` or `_PDC` before it turns HWP on, to
   prevent freezes on some laptops. Here both fail: "SSDT ... Table is
   already loaded" (AE_ALREADY_EXISTS) in `_PR.CPU0.GCAP`, so HWP stays off.
   intel_pstates sets the speed itself instead, with the same maximum
   (boost 36). The effect on battery and speed is not measured. Next: find
   out why the table counts as loaded. Don't just skip the check: it is
   there to prevent freezes.
2. Close the lid on the MacBook: does the backlight go off, and do Wi-Fi and
   the screen come back?
3. Later, for sleep: our drivers need suspend and resume (keyboard, sound,
   camera, Wi-Fi), and the lid, power button or keyboard must wake it.
4. The screen turns off when idle and comes back with the mouse or keyboard
   (seen by the user, 2026-12-24). By default the screen saver starts after
   15 minutes, and the display is turned off 5 minutes later.
   The backlight stays on: the user saw it with the screen black, though
   maybe before those 20 minutes. The code agrees: set_display_power_mode()
   (accelerants/intel_extreme/dpms.cpp) switches the panel only with
   HEAD_MODE_LVDS_PANEL, which is never set on chips with DDI, like ours
   (Sunrise Point). To confirm: ScreenSaver preferences, start after 30
   seconds, turn off after 1 minute, look in a dark room.
   The user decided: we fix it after the current PRs. Look at #1460 first:
   it changes the same place, for Haswell only; build on it if it is merged.
5. Idea (the user, 2026-12-24): a Power preferences panel. There is none in
   the tree, and no PR or issue for one was found (searched again on
   2026-12-25). Not started, not decided.
   The settings are spread out today:
   - screen off when idle: ScreenSaver preferences
   - brightness: Screen preferences
   - power saving mode of the scheduler: ProcessController, `power`
   - battery and low battery warnings: PowerStatus
   - closing the lid: only the text file ~/config/settings/power_daemon
     (`lid_closed_low_power`, `lid_closed_disable_wifi`)
   A first version could be the lid settings, as they have no window at all;
   sleep and hibernate follow when RenkuOS has them. Check first that
   power_daemon notices changed settings. Ask the RenkuOS developers before
   starting: ltouati works on the lid and plans hibernate (#1971).

Open PRs to watch, with every PR check and every merge of main:
(Last looked at 2026-12-25, 22:52 UTC: no new ones; #1460 needs a review and
fails the policy check.)
- #1746 (ltouati): MERGED 2026-12-25. Suspend and resume hooks for graphics
  drivers.
- #1467 (ltouati): MERGED 2026-12-24. Automatic brightness from an ACPI
  light sensor. Not checked whether the MacBook has one it can use.
- #1460 (ltouati): backlight off with the lid closed, clamshell mode
  (Haswell only).
- #1697 (ltouati): MERGED 2026-12-24, in build 4024. Wi-Fi now stays
  connected with the lid closed, and the machine stays reachable on the
  network. For the old behavior, set `lid_closed_disable_wifi true` in
  ~/config/settings/power_daemon. Not tested on the MacBook.
- #1787 (felipedbene): MERGED 2026-12-25. intel_pstates without HWP, for
  firmware that turns the hardware coordination off (2013 Mac Pro). Not
  checked whether the MacBook's firmware does.
- The follow-ups of #1660 by atomozero: not opened yet.

## Pulled and failing USB sticks (2026-12-24)

What started it: with build 4025, plugging in the test stick NEW-TEST hung
USB on the MacBook, and Tracker then hit a panic in the FAT driver
(`updatefats` + 0x85, page fault at 0x8).

- The USB hang: stall recovery in xhci. DruSatori's #1828 fixes it; in build
  4026 the same stick works (10 stalls recovered, 0 failed). Result posted
  on #1828 (open).
- The panic: getblk() reads the block in our port, so it can fail, and
  updatefats() and extendfile() did not check. Fixed in #2079, with two more
  changes, as files were lost or overwritten once the panic was gone: put
  the blocks already got when a cluster can be read only in part, and
  discard a new directory's blocks before its cluster is freed.
- Programs hung after a pull: usb_disk_io() refused requests without
  finishing them. DruSatori's #1892 fixes it. Our results (17 unplugs in 7
  VM runs, two on the MacBook) are posted there; the PR is open.
- MacBook test of build 4028 with usb-tests/fat-pull.sh: ordinary use, a pull
  before creating directories and a pull while creating them passed, 200 of
  200 older files right. Round 3 left no saved result. Round 4 stopped in
  the FAT driver's own panic (see below) when it deleted the directory left
  from round 2. The script doesn't delete that directory any more; this
  version has not run on the MacBook.

The damaged stick (#2080): `msdosfs_integrity_error()` called panic(), then a
thread unmounted the volume by force and mounted it read-only.
- Only removing the panic() was not enough. The reviewer agent found that the
  thread could wait forever against a user's unmount and hold up every later
  mount, and could run on after the driver was unloaded.
- Now the volume stays mounted and refuses new changes
  (`mnt_integrity_error`). Data accepted before is still written back,
  clusters of deleted files are not freed, and the dirty mark stays.
- Found in a second round, and fixed: replacing a damaged file with a rename
  deleted the old file and then refused the rest. Operations check the flag
  only before their first change.
- Tested in QEMU (usb-tests/vm/dg-run.sh) and on the MacBook with build 4029
  (usb-tests/fat-damage/run.sh): all passed, with a damaged image file. Not
  repeated there with a damaged USB stick, as NEW-TEST was formatted.
- The damage on the stick most likely came from losing power during writes
  (not proven); 661 copies of a volume taken during writes in QEMU show none.

Open, not started, nobody's PR found for them:
1. `vfs_get_vnode_cache()` uses `partition->Device()->ModifiedQueue()`
   without checking Device(), which is NULL while the disk is being
   removed: panic at 0x118 when a file is created at that moment. Seen once
   in QEMU; described in our comment on #1892.
2. `_dosfs_fsync()` in FAT divides `pm_fatblk`, which counts 512 byte
   blocks, by the bytes per sector, so it syncs from near sector 0 and
   leaves out the end of the last FAT copy. `BLOCK_TO_SECTOR(fatVolume,
   fatVolume->pm_fatblk)` would be right (independent of
   #2091). All architectures; from reading the code, not tested.
3. After a pull, the volume stays mounted until a restart and the log fills
   with "could not write back". DruSatori's #1916 (changes requested)
   works on unmounting removed volumes.
4. RenkuOS's FAT driver doesn't look at the dirty mark when it mounts, so a
   damaged volume is writable again after it is plugged in anew, until the
   damage is found again. The next clean unmount then clears the mark.

In the panic screen the MacBook's own keyboard does not work: take a photo
and hold the power button.

## Checking file systems that are not BFS (idea, not started)

Read in the tree on 2026-12-22, nothing tested:
- BFS replays its journal at mount, and checkfs works on it, mounted. It is
  the only file system that offers checking or repairing.
- FAT sets its "not clean" mark while mounted for writing; we found nothing
  that looks at it at the next mount. No check, no repair.
- exFAT is read-only and ignores the mark. PR #1309 (write support) keeps
  a volume with the mark read-only.
- Shutdown syncs, but we found no step that unmounts volumes, so a FAT
  stick may stay marked after a normal shutdown. That has to be solved
  first, or every shutdown would lead to a check or a warning.
Possible steps, smallest first: unmount removable volumes at shutdown;
a log line or notification when a marked volume is mounted; a check that
only reports, for checkfs and DriveSetup; repair last, as it can lose data.
Nobody has an open PR for this (searched 2026-12-22). Wait until #1309 and
the unplug fixes below have landed, then look again.
Related issues: #1448 (unplugging a USB disk during writes loses data on the
boot disk as well; seen with BFS in QEMU; Coldfirex is fixing it in a chain
of PRs), #1552 (forced unmount during writes can panic later), #1449 (above).
Until those are fixed: always unmount before pulling a stick.

## Updating the MacBook without a new ISO (the "REPO" drive)

Watch #2133 (DruSatori, opened 2026-12-25, "exfat: let the automounter ask
about mounting read/write"): it may change how the REPO stick mounts.

Since 2026-12-21 a USB drive holds two local pkgman
repositories: `renku_local` (the system packages: haiku, haiku_devel, the
loader and so on; vendor "Haiku Project") and `macbook_local` (apfs,
apple_spi_input, broadcom_wifi, broadcom_bluetooth, facetimehd; vendor
RenkuOS). Two, because a repository takes packages of one vendor only.
The script `renku-repo.sh` and a README.md are on the drive; the drive is
not in git (copies on the M1 Mac in /Volumes/Source/working/repo-drive).
The stick is a SanDisk 3.2Gen1 (USB 0781:55ab), named `REPO`. Its history
on 2026-12-21:
- exFAT (named `repo`): the MacBook's `pkgman update` failed with a
  checksum error on the 40 MB haiku package, although the copy on the
  stick matched the build.
- FAT32: one update worked, then mounting failed most of the time (read-only
  or read-write), on both USB-C ports. The MacBook's syslog shows USB errors
  right after the stick is plugged in, before the file system is read:
  a stall, then USB transaction and check-sum errors, timeouts, failed
  reads ("could not read block 32 ... Device not ready"). On this Mac two
  packages had come back cut to 32 KB, and fsck found a bad long-filename
  entry. The NEW FAT VOL stick (a different SanDisk, 0781:55b1) shows no
  errors on the same ports. "FAT 1 doesn't match active FAT" in the log is
  only a warning; the FAT driver mounts anyway.
- exFAT again: published, checked after a remount (all 19 packages match,
  fsck clean), then mounted on the MacBook and `pkgman update` worked.
The stick or its USB link was the suspect then; the checksum errors turned
out to be the exFAT driver (below).

On 2026-12-22 the MacBook again got a checksum error on the haiku package
(pkgman refused it; nothing was installed), while the file on the stick
read correctly on this Mac. A new stick (SanDisk Ultra T C, 0781:5596,
30 GB, GPT + FAT32) did not show up on the MacBook at all. The old stick
was erased again as exFAT (MBR), the build and `dock_local` published,
checked after a remount, and then `pkgman update` worked. The first time
it was plugged into the running MacBook it did not show up; it was taken
out, the MacBook restarted without it, and plugged in again once RenkuOS
had started: then it mounted. So for now: if the stick does not show up,
unplug it, restart, and plug it in after start-up, then `pkgman update`.
The same evening build 3770 gave a checksum error again, while every file
on the stick matched the build on this Mac. Erased once more (README,
script and `dock_local` saved and put back), Spotlight indexing turned off
on the stick (it blocked unmounting), republished, 21/21 checked after a
remount; then the update worked. Build 3771 gave errors once more, with the
same pattern.

The cause of the checksum errors, found and fixed on 2026-12-22 in
`b975192953`: a bug in RenkuOS's exFAT driver, not the stick or its USB
link. exfat.h tested the stream entry's flags with 0x3, but bit 0 is set for
every file that has clusters; only bit 1 (0x2, "NoFatChain") means that the
file is in one piece. So a file in several pieces was read as if it were in
one, and gave other files' data from the second piece on. Right after an
erase every file is in one piece; publishing over old packages leaves split
ones. Checked three ways:
- Four publishes on a disk image of the stick's size: 0, 2, 10 and 4
  packages were laid out so that the old driver misreads them, the haiku
  package in the last three.
- The driver itself in exfat_shell on the M1 Mac: 13 of 13 split files wrong
  before the fix, all right after it.
- On the MacBook: split test files on the stick failed `sha256sum -c` before
  the update and were all OK after it (hrev60072_3772).
So the stick needs no erase before a publish any more, as long as the
MacBook runs 3772 or later. Confirmed on 2026-12-23: build 4020 was published
over 3772 without an erase, and the update worked. An older build, or an official RenkuOS image
without the fix, needs a freshly erased stick. RenkuOS `main` still has the
bug; 12akakor's open PR #1309 (exFAT write support, approved by KevinAdams05)
has the same fix. No PR of ours unless that one stalls; take main's version
at the merge. The tools are in exfat-test/ here: scan.py lists the files of
an unmounted exFAT image (read only) that the old driver misreads, mk.sh
makes split test files (they appear only after a remount).

The USB errors in the syslog from the FAT32 days, and the stick not showing
up when plugged in while running, are separate and not explained. If the
update fails again: save the syslog (taken right after plugging in),
`renku-repo.sh serve` shares the packages over the network, without USB, or
try NEW FAT VOL renamed `REPO` (the MacBook's `file:///REPO/...` paths then
stay the same).

The stick showing up late (a minute or so, seen by the user on
2026-12-22) is not a file system check: RenkuOS has none for exFAT. USB
retries are more likely; RenkuOS issue #1449 describes "unable to set
address: Operation timed out" on xHCI, with sticks that stay away. Not
confirmed for ours: needs a syslog from such a moment.

Package versions come from the last commit (`build/haiku-revision`). While
a merge is not committed yet (it is committed only after the MacBook test),
a new build keeps the old version, and pkgman sees nothing to update.
Then: `rm generated.x86_64/build/haiku-revision` and build with
`HAIKU_REVISION=hrev<tag>+<count> jam ...`, where count is what the merge
will get (`git rev-list --count ^<tag> HEAD MERGE_HEAD` plus one).

`dock_local` is made by hand, not by the script: `package_repo create` with
a repo.info (name dock_local, vendor "RenkuOS") and the Dock hpkg, then a
repo.sha256. It holds Dock 1.0.0~beta4-1 since 2026-12-22.
publish checks each copy with cmp, but that reads macOS's cache: to really
check the stick, unmount and mount it again, then compare.

After each image build on the M1 Mac (and the q35/UEFI check):

```
/Volumes/REPO/renku-repo.sh publish
```

It copies the newest build's packages from generated.x86_64 and rebuilds
the repository files (only the newest build is kept). `serve` shares the
drive over HTTP on port 8080 instead; `info` prints the add-repo lines.

On the MacBook, once (drive plugged in): `mountvolume REPO`, then
`pkgman add-repo file:///REPO/x86_64/renku_local` and the same for
`macbook_local` (answer yes to overwrite). After every publish:
`pkgman update`, check that haiku and the drivers come from the local
repositories, restart. Done for the first time on 2026-12-21; it worked.

Our packages win over the official Renku repository only while their
version is higher, which holds as long as RenkuOS `main` is merged in
regularly. Do not `pkgman hold` the haiku packages while using this: a hold
blocks these updates too (`pkgman unhold` undoes it). New ISOs are still
needed for a fresh installation or another machine.

## The test stick NEW-TEST

250 GB SanDisk, holds nothing worth keeping. Partitions: BFSTEST1 (2 GB) and
BFSTEST2 to BFSTEST4 (256 MB each), all BFS. The tests find them by name.
fat-pull.sh turns the first one into FAT, named FATPULL. The user formatted
it again after the test of 2026-12-24; for the BFS test it must be BFS and
named BFSTEST1 (not checked). Don't confuse it with the
REPO stick, which has the same model name.

## The USB drive ("NEW FAT VOL")

Its `macbook-drivers/` still has the old `apple_smc.hpkg`, which
install.sh installs: remove it before using install.sh on an image from
2026-12-18 or later.

Erased by mistake on 2026-12-02 and formatted again as FAT32 (MBR), named
NEW FAT VOL: Haiku reads exFAT but cannot write it, and the MacBook saves
syslogs and test results to this drive. Restored: firmware.bin and
1571_01XX.dat at the top; `macbook-drivers/` with the six packages as of
`53cb8233e6`, the camera and Wi-Fi firmware, a new install.sh (copies the
firmware, installs the packages with pkgman) and README.txt; and
battery-check.sh (saves the battery state to the drive). Lost: the old
syslogs, bt-test (the Bluetooth test scripts and logs), survey/survey.sh,
planned-drivers.txt, camera-test, the APFS test images and the copy of
BOOTX64.EFI (each image build makes a new one).

## Time Machine test drive ("APFS Test")

Retired 2026-12-02: the stick went bad (see the end of this section).
It was a 32 GB USB drive (SanDisk), APFS container with one volume "APFS Test",
role Backup, case-sensitive; macOS mounts it as "APFS Test 1". It holds
the first Time Machine backup of the M1 Mac, stopped after 1.2 GB on
2026-12-02, so it has no snapshot: the files sit in
`2026-12-02-154009.inprogress/Data/...` (a mirror of the Mac's data
volume, mostly /usr/local). Time Machine is set back as before (no
destination, no exclusions).

Tested on 2026-12-02 with the APFS driver in apfs_shell on the Mac, from
`/Volumes/Source/working/tm-test/` (not in git): apfs-check.sh (mount and
list) and apfs-extract.sh (copy everything out); both need sudo. The
driver mounted it (9194 files, 624 folders, 253 symlinks, 0 snapshots)
and copied all 1.2 GB out in 33 s with no error; all 9090 files whose
originals the user can read are identical to them, all 253 symlinks
match, an owner-only folder kept its mode.

On the MacBook (2026-12-02) the stick was not recognised at all, and the
user found the stick itself bad: shelved until a new drive. For the next
one: make a fresh Time Machine backup on it (excluding folders by hand),
then run `apfs-tm-test/run.sh` on the FAT drive on the MacBook (mounts it
read-only, counts, and saves a SHA-256 of every file and every symlink
target to compare with the originals on the Mac). Make run.sh save its
output when the mount fails too; now it only prints it.

Two things learned:
- Run apfs_shell on `/dev/diskN`, not `/dev/rdiskN`: macOS's raw devices
  refuse reads that are not whole sectors, and apfs_shell's file cache
  asks for the exact bytes of a file's last part ("Invalid argument" on
  the first file). Haiku's file cache reads whole pages, so the driver on
  RenkuOS is not affected.
- The driver logs "container (7456758 blocks) is larger than the device
  (30540464640 bytes)", 2.4 MB short, while diskutil gives the partition
  as exactly the container's size: probably apfs_shell measuring the
  device short, or a sign of the stick going bad. Recheck with the new
  drive.

A small, complete Time Machine backup (to get a real snapshot) did not
work by script: `tmutil addexclusion -p` for 129 paths was accepted and
`tmutil isexcluded` agreed, but backupd still planned all 857 GB. Exclude
folders by hand in Time Machine's Options instead, and stop the backup
once it is done.

## APFS test images

Were on "NEW FAT VOL" in `apfs-test/` (plain, multi, stress, attrs, comp),
with a README of MacBook test steps, until the drive was erased; rebuild
them when needed. `make_test_images.sh` in
`src/tests/add-ons/kernel/file_systems/apfs/` rebuilds them on a Mac
(comp.dmg by hand, as described there). Attach test images on the Mac
only with `hdiutil attach -readonly`: a normal mount changes them.
