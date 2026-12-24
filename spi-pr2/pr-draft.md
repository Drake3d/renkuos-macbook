Title: pch_spi: add a driver for Intel LPSS SPI controllers (2/4: MacBook SPI keyboard and trackpad)

---

Adds a driver for the general purpose SPI ports of Intel Sunrise Point and Union Point chipsets (Skylake, Kaby Lake). It plugs into the SPI bus manager from #928 and is part 2 of the plan there; the Apple keyboard and trackpad driver is part 3.

- The controller is found on PCI, its peripherals through ACPI: first the controller's own children, then any device whose `SpiSerialBus` resource names it.
- Apple's firmware leaves `SpiSerialBus` out and gives the settings as `_DSM` properties. An Apple device right below the controller is therefore taken without it, and its driver reads the properties.
- Transfers are programmed I/O with the FIFO polled. There are no interrupts and no DMA. The bus manager's lock (#1674) serializes them.
- A separate commit closes a gap Kevin Adams found in the review of #1674: `SetConfig()` changed a device's settings without the bus lock, so a message waiting for the bus could use half changed settings. Reading, changing and using them now all happen under the lock.
- Chip select is released at the polarity of the device before each message, and only after the port has finished its last word.
- Chip selects other than 0, LSB-first transfers and speeds below what the port can divide down to are refused.

It is ~1,000 changed lines: one new driver in its own directory (~960), four lines to build and package it, and ~40 lines in the bus manager. That is just over the size limit. Splitting it would leave parts that do nothing on their own, so I ask for the `oversize-approved` label.

## Who is affected

The driver ships in the system package for x86 and x86_64, so it also loads on other Skylake and Kaby Lake machines that have these ports enabled. There it takes the port out of reset and looks through ACPI for SPI devices. No SPI peripheral driver is in RenkuOS yet, so nothing is sent to any device.

## How this was tested

- **Hardware:** MacBookPro14,1 (2017, 13"), SPI controller PCI 8086:9d2a, with the Apple keyboard and trackpad (ACPI APP000D) on it, using the driver of part 3. Boots and works normally.
- **Stress run** on the same machine, with exactly this code in a build of `main` (f3caf70166) that also has the part 3 driver: 5 minutes each idle, with 8 busy loops on its 4 logical CPUs, and with the same plus constant disk I/O, while typing and using the trackpad. No timeouts, receive overruns, failed transfers or bad packets in any phase, and no panic.
- **Known, in the part 3 driver (not in this PR):** outside the stress run, that driver logs an "unexpected status" for many commands and a few dropped packets, for example at boot. The keyboard still replies to the commands. The cause is that driver's own request to release chip select between a command and reading its status. In a test build that kept chip select asserted there, the status was right 109 times out of 109; with chip select released, all ten combinations of delays tried gave wrong answers. Part 3 will come with that fixed.
- **Settings under the lock:** the stress run includes that commit. The bus manager's code was also run on a Mac against a stub controller, with two threads sending and one changing settings: ThreadSanitizer reports a data race before the commit and none after it.
- **Other machines:** a Dell Inspiron 5559 (Skylake) booted an image with an earlier revision of this driver and worked normally. Its syslog was not checked, so it is not known whether it has one of these ports enabled.
- **Build:** x86_64 `@nightly-anyboot` of this branch alone, with the driver in the system package. The image boots in QEMU (q35, UEFI), which has no such port. Not built locally for x86_gcc2h, which relies on this PR's CI.
- **Not covered:** only the 9d2a port was tested. The other five PCI IDs, word sizes other than 8 bits, active high chip selects, devices described by `SpiSerialBus` (the MacBook uses Apple's `_DSM` properties) and more than one peripheral on a bus were not.

## Provenance

Written for RenkuOS. The PCI and ACPI set-up and the module boilerplate follow our own `pch_i2c` driver, so the three driver files keep Jérôme Duval's copyright line. No Linux code was used as a source. As a check, the driver was compared with Linux 6.12 (`spi-pxa2xx*`, `intel-lpss*`, `pxa2xx_ssp.h`) and FreeBSD 14.1 (`sys/dev/intel/spi*`): no code in common beyond a plain `for` loop header.

Register names follow the PXA2xx SSP documentation. `LPSS_RESETS_*` match `PCH_SUP_RESETS_*` in `pch_i2c_hardware.h`; `LPSS_CS_SW_MODE` and `LPSS_CS_HIGH` are similar to Linux's names. The PCI IDs are the ones in `src/data/ids/pci.ids`, and the 120 MHz input clock is the one `pch_i2c` uses. The clock, reset and chip select registers (0x200, 0x204, 0x224) and their bits were checked against Intel's "7th and 8th Generation Intel Processor Family I/O for U/Y Platforms" datasheet, volume 2, revision 005, sections 12.3.1, 12.3.2 and 12.3.8. That datasheet covers the tested port; the desktop chipsets' datasheets were not checked.

## Revert plan

`git revert` of the two commits; each can also be reverted alone. Nothing in RenkuOS depends on the driver yet, and it has no settings or on-disk state.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
