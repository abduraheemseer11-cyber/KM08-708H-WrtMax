# KT KM08-708H OpenWrt build (Linux 5.15)

- Source: official OpenWrt, branch `openwrt-23.05` (Linux 5.15 series).
- Target: `ramips/mt7621`, device profile `mercury_km08-708h`.
- Device support is added by `patches/mercury-km08-708h.patch`, based on the device-support patch referenced in [openwrt/openwrt#19607](https://github.com/openwrt/openwrt/pull/19607).
- Run: GitHub Actions → **OpenWrt Builder** → **Run workflow**.
- The build workflow removes stale kernel-version selections from the supplied `.config`, runs `make defconfig`, and checks that Linux 5.15 and the KM08-708H profile remain selected.

## Important installation warning

The patch notes describe installation from stock firmware using UART/serial access and TFTP. Do not flash an image using the stock web interface unless the device-specific installation method has been independently confirmed. Read the device-support patch and the upstream pull-request notes before flashing. A wrong image or installation method can brick the router.

## Repository layout

- `.config` — user build configuration; kernel selection is resolved by OpenWrt 23.05 `make defconfig`.
- `.github/workflows/openwrt-builder.yml` — firmware build workflow.
- `.github/workflows/update-checker.yml` — source update checker and build trigger.
- `patches/mercury-km08-708h.patch` — KM08-708H device support patch.
- `diy-part1.sh`, `diy-part2.sh` — optional customization scripts.
- `LICENSE` — original MIT license.

The update checker only detects source commits and dispatches the builder; the firmware build and device-patch application happen in **OpenWrt Builder**.
