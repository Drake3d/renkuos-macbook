# RenkuOS on the MacBookPro14,1 — to do, week of 2026-11-30

Ordered so that each day starts with what is quick or needed by later
items. GitHub issue numbers are on github.com/Drake3d/renkuos-macbook.
"MacBook" means a test round on the machine (USB drive in, results back).

## Monday — check the weekend's automation, small loose ends

- [x] Check the first scheduled nightly (05:00 UTC): it passed and the
      "nightly" release on GitHub has both images.
- [x] Check the weekly `toolchain` run (Monday 04:17 UTC) passed too.
- [x] USB drive: fix the one line in `macbook-drivers/README.txt` that
      still says "wifi branch"; decide whether to delete the old
      `macbook-drivers.zip` in the drive's top folder.
- [x] Delete the stale local branches `apfs` and `apple-spi-input`
      (everything in them is on `macbook`).
- [x] Notes: link each open item in HANDOFF.md to its GitHub issue
      (#4–#20).

## Tuesday — quick MacBook checks that close issues

- [ ] #12 FAT: overwrite a file on the USB drive mounted read-only;
      expect "Read-only file system", no crash. Closes the issue if so.
- [ ] #14 Bluetooth: pair a Bluetooth mouse or keyboard, if one is at
      hand, and use it (bluetooth_hid).
- [ ] #8 Speakers: nothing to do unless it happens again; if it does,
      Media preferences > Restart media services, then save the syslog.

## Wednesday — RenkuOS Bluetooth stack fixes (small, one MacBook round)

Paused 2026-12-02: someone else is updating RenkuOS's Bluetooth. The
fixes are shelved in bluetooth-fixes-shelved.patch (see HANDOFF.md, item 8).

- [ ] #17 Find why the paired phone's link key was not kept after the
      Bluetooth server restarted; fix it.
- [ ] #16 Answer L2CAP's information request for extended features.
- [ ] #18 Decode (or quietly ignore) event 0x3d and Broadcom's vendor
      event in the server.
- [ ] Test all three together: pair the phone, restart the server,
      reconnect without pairing again; no "unhandled" lines in the log.

## Thursday — tidy-ups

- [ ] #19 Split `bcm_uart.cpp` (1,210 lines): serial port code in its
      own file. No change in behaviour; one MacBook round to confirm.
- [ ] #13 Look into the package daemon not activating packages copied
      in with `cp` (it reads them while still being copied).
- [ ] Commit, push, update notes and close the issues done this week.

## Friday — choose the next bigger piece

- [ ] Decide on the next larger project and plan it:
      - #9 APFS sealed volumes (macOS 11+ System volumes), or
      - #15 Bluetooth audio (SCO), or
      - #4 Wi-Fi on a Raspberry Pi (needs a Pi), or
      - offering more fixes to RenkuOS (allowed since 2026-12-02; the EFI
        SMP fix #885, fs_shell #930 and SPI part 1 #928 are merged; the
        SPI lock #1674 is merged; the battery #939 is closed, waiting for another PR; SPI
        part 2 is open as #1961; the FAT read-only fix is #1791; see "Other
        people's PRs" in HANDOFF.md first; leave the x86-only CI commit
        796182f59a out)
- [ ] New image from `macbook` at the end of the week if anything
      changed, and install it.

## Waiting or in progress (2026-12-20)

- [x] Nightly: compiler images rebuilt, and the nightly passes again
      (HANDOFF.md, open item 9).
- [x] #1674 SPI lock merged (2026-12-23).
- [x] Stress run with the settings fix (2026-12-23, hrev60072_4020): the bus
      is clean, 2 garbled answers to the keyboard light command.
- [x] Cause of those answers found and fixed (`8311c3da5e`): 0 garbled in 700
      on the MacBook (hrev60072_4022, 2026-12-23), pushed.
- [x] SPI part 2 rebased, reviewed, fixed, tested (hrev60072_4021) and opened
      as #1961 (2026-12-23).
- [x] #1961: label added, 12akakor's question about the code's origin
      answered, pch_i2c's copyright line added and pushed (2026-12-24).
- [ ] #1961: approved by DruSatori (2026-12-24); 12akakor's approval was a
      comment. Coldfirex: no blockers, question answered (2026-12-25). Waits
      for the merge.
      Watch for their boot test on a ThinkPad X270.
- [ ] Follow-ups promised on #1961: scan ACPI once for all SPI ports; limit
      large slow transfers.
- [ ] SPI part 3 (keyboard and trackpad driver) once #1961 is merged; include
      `8311c3da5e` and what we promised Coldfirex (HANDOFF.md, SPI series).
- [ ] IPv6: wait until RenkuOS's IPv6 PRs are merged (HANDOFF.md, item 12),
      then merge `main`, build from scratch and test with IPv6 on. Build 4024
      has all but #1462. Until
      then the MacBook stays on IPv4.
- [x] Merges `86d829f215` and `46ae88ba85` (RenkuOS `cc50fe7341`) pushed
      2026-12-21.
- [x] `46ae88ba85` installed on the MacBook with pkgman from the "repo"
      drive (2026-12-21): restarted fine.
- [x] `247e0ec3f8` (RenkuOS `4e920a21cf`) built, installed from the
      REPO stick and pushed (2026-12-21).
- [x] `8214c9ed4f` (RenkuOS `d189dfbbeb`) built, installed from the REPO
      stick and pushed (2026-12-22).
- [x] `7d84a7573f` (RenkuOS `41e3a916cf`) and the sound fixes `b5ba0fe71a`
      built, installed from the REPO stick (hrev60072_3769), sound tested
      and pushed (2026-12-22).
- [x] `40fa57f740` (hda.settings limits) tested (hrev60072_3770) and
      pushed (2026-12-22).
- [x] `50714db765` (SPI settings under the bus lock) tested
      (hrev60072_3771) and pushed (2026-12-22).
- [x] #1813 sound PR: rebased, tested on the MacBook, approved and merged
      (2026-12-24).
- [ ] Follow-ups promised on #1813: retry a failed amplifier write, drain
      `response_sem` before sending, copy only the newest buffer, the lock
      commit as its own PR after a test on the Dell, and a comment that
      the driver assumes one CS8409 (promised to Coldfirex).
- [x] REPO stick checksum errors: an exFAT driver bug, fixed in
      `b975192953`, tested (hrev60072_3772) and pushed (2026-12-22). No
      erase needed before a publish any more.
- [ ] #1309 (12akakor, exFAT write support) has the same fix: when it is
      merged, take main's version. If it stalls, offer the one-line fix.
- [x] `dock_local` rebuilt on REPO with Dock 1.0.0~beta4-1 (2026-12-22).
- [ ] From now on: after each build, publish it to the REPO drive and
      update the MacBook with `pkgman update` (HANDOFF.md).
- [x] Three small PRs opened 2026-12-21: #1789 (Kaby Lake brightness),
      #1790 (PCI ecam headers), #1791 (FAT read-only O_TRUNC panic).
- [x] Review comments on #1789-#1791 read (Coldfirex: no blockers);
      #1791 got the suggested dosfs_create check, pushed, reply posted.
- [x] #1791: checks rerun and green, approved by dcbeckman; 12akakor's two
      requests (no Co-Authored-By, a FAT32 run on the MacBook) done, pushed
      and answered (2026-12-23). The approval survived the push.
- [x] #1789 merged (2026-12-23).
- [x] #1790 merged (2026-12-24).
- [x] #1791 merged (2026-12-25).
- [x] #1790 and #1802: the Co-Authored-By line stays (the user, 2026-12-23).
- [x] `f3b093b853` (RenkuOS `f3caf70166`) built, installed from the REPO stick
      (hrev60072_4020), tested and pushed (2026-12-23).
- [x] `730466ff39` (RenkuOS `574549a9fa`) built, installed from the REPO stick
      (hrev60072_4023), sound and recording tested, pushed (2026-12-24).
- [x] `f221489fcd` (RenkuOS `bac79fed01`) built, installed from the REPO stick
      (hrev60072_4024), sound and recording tested, pushed (2026-12-24).
- [ ] Next merge of RenkuOS main: take main's version of #2042, and of #1791,
      #2057, #2079, #2080, #1828 and #1892 once they land.
- [x] #1802 BFS small data follow-up: approved by DruSatori and KevinAdams05,
      merged (2026-12-24).
- [ ] New PRs: put a one-sentence revert plan in the description, and only
      `Assisted-by:` for Claude (KevinAdams05).
- [x] BFS fix for the `fRootNode` leak: #2042, merged (2026-12-24).
- [ ] #2057 (BFS journal after a failed mount): rebased onto main with #1718,
      changed after a review, pushed as `b9e974e5b7` (2026-12-26), needs two
      new approvals and the promised MacBook test (transfer/START-HERE.md). If GitHub
      still says "review required" after that, ask a maintainer. Follow-up asked by both: drop the bitmap repair of a
      refused mount instead of writing it.
- [ ] #2079 (FAT panic when a block can't be read): approved by 12akakor
      and DruSatori (2026-12-24), waits for the merge. Both ask for
      B_IO_ERROR in dosfs_mkdir() as a follow-up.
- [ ] #2091 (FAT past 4 GiB on 32 bit): approved by DruSatori
      (2026-12-24) and 12akakor (2026-12-25), waits for the merge. Once
      #2079 is in too, the comment in dosfs_mkdir() about the overflow is
      outdated: remove it with a follow-up.
- [ ] #2093 (garbled screen on the 2011 MacBook Air): approved by
      DruSatori (2026-12-24), waits for the merge. Once it is in the RenkuOS version on the Air, remove
      the test driver there (HANDOFF.md, "MacBook Air 2011").
- [ ] New PRs: open as draft, run /renkuos-pr-review, fix, then mark ready
      (12akakor, 2026-12-25; HANDOFF.md, "Rules we work by").
- [ ] Later: let intel_extreme find the internal panel of that Air
      (brightness, screen off).
- [ ] FAT fsync() leaves out the end of the FAT (HANDOFF.md, "Pulled and
      failing USB sticks"): fix it once some of the FAT PRs are merged.
- [x] arm64: first build and VM start on the M1 Mac (2026-12-24).
- [ ] After the MacBook Pro work: help Dru with arm64, and RenkuOS on the
      M1 Pro Mac itself (HANDOFF.md, "arm64 on Apple Silicon").
- [ ] Later: issue #1449 (dead USB hub).
- [x] Builds 4025 to 4028 (2026-12-24): 4026 and 4028 tested on the MacBook
      and pushed as `913c3e6a4b`, with #1828 and #1892 by DruSatori.
- [x] MacBook results posted on #1828 and #1892 (2026-12-24).
- [x] FAT driver's panic on a damaged stick: fixed, build 4029 tested on the
      MacBook, pushed as `dd933e6f18` (2026-12-24).
- [x] #2080 (that fix): rebased onto main with #1791 and DruSatori's comment
      added, pushed as `0771f9c27d` (2026-12-25).
- [x] #2080 merged (2026-12-26 UTC).
- [ ] Decide on the crash when a file is created during a pull (HANDOFF.md,
      "Pulled and failing USB sticks").
- [ ] Maybe: a follow-up so FAT respects the dirty mark when mounting.
- [x] NEW-TEST: the 2 GB partition was formatted again (2026-12-24); check
      that it is BFS and named BFSTEST1 before the next BFS test.
- [ ] Maybe: follow-up FAT PR so dosfs_create() gives no writable cookie
      for an existing read-only file (offered on #1791, not started).
- [x] Shell backup kit retired (2026-12-21); a Renku Backup app is being
      built in its own repository (Drake3d/renku-backup).
- [ ] Bluetooth: compare our bcm_uart with DruSatori's h4bcm (#2016-#2019)
      before offering ours.
- [ ] Idea: let brcmfmac recover a stuck Wi-Fi chip (HANDOFF.md, item 13).
- [ ] Idea (the user's, 2026-12-22): check FAT and exFAT volumes that were
      not unmounted cleanly, as BFS does. Not now: about 30 file system PRs
      are open. See HANDOFF.md, "Checking file systems that are not BFS".

## Possible work: bugs from the "modern BeOS" project (2026-12-25)

After the current PRs, on the user's go. Details, order and a correction to
the first fix are in HANDOFF.md, under the same name.

- [ ] Kernel, 32 bit: panic at start with a 120-pin I/O APIC, and the lock
      taken twice after it. One PR; test on the Dell.
- [ ] SoundRecorder: reads past the buffer with mono files, writes past the
      level array with float sound, and the wrong meter scale.
- [ ] multi_audio: accept an empty channel list again.
- [ ] ICOTranslator: 32-bit icons saved wrongly. Maybe later: PNG inside.
- [ ] WebPTranslator: saving 24-bit and B_RGB32 pictures; after #2060.
- [ ] Terminal: wrong length of hyperlink ids.
- [ ] PCXTranslator: palette of 16-color pictures.
- [ ] DeskCalc: wrong rounding of a row of nines; the carry needs a fix too.
- [ ] PoorMan: large files break off, byte ranges, connections left open.
- [ ] SerialConnect: XMODEM sends every block twice; typing blocked after a
      raw transfer.
- [ ] Small ones, one PR each: Sudoku progress window, Devices "Quit", Pulse
      `--deskbar`, MediaConverter details, ZipOMatic "Stopped", People right
      click, LaunchBox "Autostart".
- [ ] RTFTranslator: braces, backslashes and words after a line break lost.
- [ ] Touchpad preferences: scroll speed sliders come back lower. Test on the
      MacBook.
- [ ] Time, one PR: network time up to a second off on 32 bit, the preview,
      and "Revert" after setting the zone.
- [ ] DataTranslations: installing from another disk; the patch needs work.
- [ ] More small ones, one PR each: Belgian keymaps, mvattr, MidiPlayer
      volume, Workspaces "always on top", GLTeapot menu, Switcher (cleanup).
- [ ] MediaPlayer: try to make a playlist skip a file on RenkuOS first.

## Power saving and sleep (see HANDOFF.md, same title)

- [ ] Find out why HWP is off on the MacBook since build 4020 (#1538's `_OSC`
      and `_PDC` fail there), and suggest a fix.
- [ ] Test closing the lid on the MacBook. Since build 4024 Wi-Fi should stay
      connected with the lid closed (#1697).
- [ ] After the current PRs: switch the backlight off when the screen turns
      off (HANDOFF.md, "Power saving and sleep", item 4). Optional before:
      confirm it with the 1 minute test there.
- [ ] Idea for later: a Power preferences panel, lid settings first
      (HANDOFF.md, "Power saving and sleep", item 5).
- [ ] Watch the power PRs: #1460 (#1697, #1746 and #1787 are merged) and the follow-ups of
      #1660.
- [ ] Once all our additions are merged: decide whether we lead this work.

## APFS driver (kernel driver since 2026-12-19; PR waits for our test)

See apfs-pr/in-kernel-plan.md.

- [x] Ask about the direction: it goes into the tree as a kernel driver.
- [x] Test the userland driver on the MacBook: it crashed; cause found, fixed.
- [x] Test the kernel driver on the MacBook: passed 2026-12-19.
- [ ] Decide: optional package, or in every image.
- [x] Push the newest APFS commits to the personal repository as a backup.
- [x] #1556 merged (2026-12-25).
- [ ] On the user's go: rebase, test against #1556, 32-bit build, review, PR.
- [x] Replace the old in-kernel driver on `macbook` (`5ee16a0b50`).
- [x] Build a new ISO from `macbook`: works on the MacBook (2026-12-19).
- [x] Merge RenkuOS `main` `5e6e94a9e7`, build a new ISO from scratch: works
      on the MacBook (2026-12-19, hrev60072+3488, built 11:22).
- [ ] Try that newer ISO on the Dell, once it is available again.
- [ ] Decide whether the userlandfs and fs_shell fixes go to RenkuOS first.

## Sound (see sound-cs8409-design.md, sections 9 and 10)

- [x] Check the driver's values against the datasheets; test on the MacBook.
- [x] Sound PR #1813 opened (2026-12-22), with the review fixes.
- [ ] Retry failed set-up and log amplifier faults (#8); the verb lock may
      already have fixed it.
- [ ] Headphones without the undocumented registers and the PLL.
- [ ] Amplifiers off after a long silence.
- [ ] Headset microphone.
- [x] New image from `macbook` installed, sound-test/uninstall.sh run:
      sound works (2026-12-19).

## Parked (no action planned)

- #5 32-bit gcc2 build (needs Linux), #7 sleep (needs system suspend),
  #6 CodyCam window and #20 trackpad size (shelved by choice),
  #10 FileVault and #11 APFS write support (large).
