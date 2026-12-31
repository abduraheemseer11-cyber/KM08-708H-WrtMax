# KT KM08-708H — Dual-version OpenWrt firmware builder

This repository builds firmware for the **Mercury / KT KM08-708H** router in two independent GitHub Actions jobs. Both jobs start in parallel on every manual run and on a source-update dispatch:

| Build | OpenWrt branch | Configuration |
|---|---|---|
| OpenWrt 23.05 | `openwrt-23.05` | `.config-23.05` |
| OpenWrt 25.12 | `openwrt-25.12` | `.config-25.12` |

Both builds use target `ramips/mt7621` and profile `mercury_km08-708h`. The workflow applies the device-support patch only when the selected source branch does not already contain the device definition. It then runs `make defconfig` separately against each branch and stops if the device profile is not retained.

## Run

1. Open **GitHub → Actions → OpenWrt Builder**.
2. Select **Run workflow**.
3. One run starts two parallel jobs: OpenWrt 23.05 and OpenWrt 25.12.
4. Download each firmware artifact separately. The artifact names include the OpenWrt version and workflow run number.

Each build also publishes a separate GitHub Release tag, so the parallel jobs do not overwrite the same release.

## Configuration files

`.config-23.05` and `.config-25.12` are separate starting configurations copied from the project's previous `.config`. The matching OpenWrt branch resolves unsupported or changed Kconfig symbols with its own `make defconfig`. Edit both files when you want the same setting in both releases; edit only one when the setting should differ by version.

## Device support patch

`patches/mercury-km08-708h.patch` contains the KM08-708H DTS, image definition, LED mapping, and upgrade-platform entry. The build verifies the profile after patching and after `make defconfig`.

## Update checker

The scheduled update checker monitors both `openwrt-23.05` and `openwrt-25.12`. If either branch hash changes, it dispatches one builder run, which builds both versions.

## Important installation warning

The device-support patch documents installation through UART/U-Boot and TFTP. Do **not** assume that a factory image can be installed through the stock web interface. Confirm the device-specific recovery/install procedure and make a verified backup before flashing. An incorrect image or installation method can brick the router.

## LuCI appearance and branding

Both release builds add the upstream `luci-theme-argon` feed, select Argon instead of Bootstrap, and set the distribution name to **WrtMax**. The `files/` overlay installs a WrtMax SVG logo for Argon and a first-boot UCI default that selects `/luci-static/argon` as the active LuCI theme.
