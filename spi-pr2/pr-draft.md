DRAFT. #1674 is merged. Before opening: find the cause of the garbled keyboard light answers in the 2026-12-23 stress run (HANDOFF.md), rebase, and update the stress run result below.

Title: pch_spi: add a driver for Intel LPSS SPI controllers (2/4: MacBook SPI keyboard and trackpad)

---

Adds a driver for the general purpose SPI ports of Intel Sunrise Point and Union Point chipsets (Skylake, Kaby Lake). It plugs into the SPI bus manager from #928 and is part 2 of the plan there; the Apple keyboard and trackpad driver is part 3.

- The controller is found on PCI, its peripherals through ACPI: first the controller's own children, then any device whose `SpiSerialBus` resource names it.
- Apple's firmware leaves `SpiSerialBus` out and gives the settings as `_DSM` properties. An Apple device right below the controller is therefore taken without it, and its driver reads the properties.
- Transfers are programmed I/O with the FIFO polled. There are no interrupts and no DMA. The bus manager's lock (#1674) serializes them.
- A separate commit closes a gap Kevin Adams found in the review of #1674: `SetConfig()` changed a device's settings without the bus lock, so a message waiting for the bus could use half changed settings. Reading, changing and using them now all happen under the lock.
- Chip selects other than 0, LSB-first transfers and speeds below what the port can divide down to are refused.

It is ~930 lines, as one new driver in its own directory, plus four lines to build and package it, and ~35 lines in the bus manager. Splitting it would leave parts that do nothing on their own.

## Who is affected

The driver ships in the system package for x86 and x86_64, so it also loads on other Skylake and Kaby Lake machines that have these ports enabled. There it takes the port out of reset and looks through ACPI for SPI devices. No SPI peripheral driver is in RenkuOS yet, so nothing is sent to any device.

## How this was tested

- **Hardware:** MacBookPro14,1 (2017, 13"), SPI controller PCI 8086:9d2a, with the Apple keyboard and trackpad (ACPI APP000D) on it, using the driver of part 3. Boots and works normally.
- **Stress run** on the same machine: 5 minutes each idle, with 8 busy loops on its 4 logical CPUs, and with the same plus constant disk I/O, while typing and using the trackpad. No timeouts, overruns or bad packets in the syslog in any phase. At boot, the input driver (part 3, not in this PR) logs one unexpected status and two dropped packets while it sets the device up; it did so before these changes too, and recovers.
- **Settings under the lock:** the stress run is from before that commit. With it, the keyboard and trackpad work normally on the MacBookPro14,1. The bus manager's code was also run on a Mac against a stub controller, with two threads sending and one changing settings: ThreadSanitizer reports a data race before the commit and none after it.
- **Other machines:** a Dell Inspiron 5559 (Skylake) boots the same image and works normally. Its syslog was not checked, so it is not known whether it has one of these ports enabled.
- **Build:** x86_64 `@nightly-anyboot`, with the driver in the system package. Not built locally for x86_gcc2h, which relies on this PR's CI.
- **Not covered:** only the 9d2a port was tested. The other five PCI IDs, word sizes other than 8 bits and more than one peripheral on a bus were not.

## Provenance

Written for RenkuOS. Register names follow the PXA2xx SSP documentation. The PCI IDs are the ones in `src/data/ids/pci.ids`, and the 120 MHz input clock is the one `pch_i2c` uses. The clock, reset and chip select registers (0x200, 0x204, 0x224) and their bits were checked against Intel's "7th and 8th Generation Intel Processor Family I/O for U/Y Platforms" datasheet, volume 2, revision 005, sections 12.3.1, 12.3.2 and 12.3.8. That datasheet covers the tested port; the desktop chipsets' datasheets were not checked.

## Revert plan

`git revert` of the two commits; each can also be reverted alone. Nothing in RenkuOS depends on the driver yet, and it has no settings or on-disk state.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
