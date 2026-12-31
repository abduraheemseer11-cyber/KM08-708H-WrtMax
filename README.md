# KT KM08-708H OpenWrt build

- Source: official OpenWrt, branch `openwrt-25.12`.
- The device is not supported upstream yet. It is added by `patches/mercury-km08-708h.patch`,
  taken from [openwrt/openwrt#19607](https://github.com/openwrt/openwrt/pull/19607) (open, not merged).
- Run: Actions > OpenWrt Builder > Run workflow.
- Flashing from stock firmware requires serial access and TFTP. Read the PR notes first.

## WrtMax defaults

Defined in `files/` (change them there):

| Setting | Value |
|---|---|
| LAN IP | 192.168.1.20/24, gateway and DNS 192.168.1.1 |
| DHCP / DHCPv6 | not included |
| Interfaces | LAN only (the WAN socket is bridged into LAN) |
| 2.4 GHz | AbduRaheem_2G, open, channel 6, HT20, PA, txpower 32 |
| 5 GHz | AbduRaheem_5G, open, channel 36, VHT40, PA, txpower 31 |
| Services | HTTP (80) and SSH (22) |

Set a root password after the first login.
Flash `sysupgrade.bin` **without keeping settings**, otherwise old settings stay.

---

**English** | [中文](https://p3terx.com/archives/build-openwrt-with-github-actions.html)

# Actions-OpenWrt

[![LICENSE](https://img.shields.io/github/license/mashape/apistatus.svg?style=flat-square&label=LICENSE)](https://github.com/P3TERX/Actions-OpenWrt/blob/master/LICENSE)
![GitHub Stars](https://img.shields.io/github/stars/P3TERX/Actions-OpenWrt.svg?style=flat-square&label=Stars&logo=github)
![GitHub Forks](https://img.shields.io/github/forks/P3TERX/Actions-OpenWrt.svg?style=flat-square&label=Forks&logo=github)

A template for building OpenWrt with GitHub Actions

## Usage

- Click the [Use this template](https://github.com/P3TERX/Actions-OpenWrt/generate) button to create a new repository.
- Generate `.config` files using [Lean's OpenWrt](https://github.com/coolsnowwolf/lede) source code. ( You can change it through environment variables in the workflow file. )
- Push `.config` file to the GitHub repository.
- Select `Build OpenWrt` on the Actions page.
- Click the `Run workflow` button.
- When the build is complete, click the `Artifacts` button in the upper right corner of the Actions page to download the binaries.

## Tips

- It may take a long time to create a `.config` file and build the OpenWrt firmware. Thus, before create repository to build your own firmware, you may check out if others have already built it which meet your needs by simply [search `Actions-Openwrt` in GitHub](https://github.com/search?q=Actions-openwrt).
- Add some meta info of your built firmware (such as firmware architecture and installed packages) to your repository introduction, this will save others' time.

## Credits

- [Microsoft Azure](https://azure.microsoft.com)
- [GitHub Actions](https://github.com/features/actions)
- [OpenWrt](https://github.com/openwrt/openwrt)
- [coolsnowwolf/lede](https://github.com/coolsnowwolf/lede)
- [Mikubill/transfer](https://github.com/Mikubill/transfer)
- [softprops/action-gh-release](https://github.com/softprops/action-gh-release)
- [Mattraks/delete-workflow-runs](https://github.com/Mattraks/delete-workflow-runs)
- [dev-drprasad/delete-older-releases](https://github.com/dev-drprasad/delete-older-releases)
- [peter-evans/repository-dispatch](https://github.com/peter-evans/repository-dispatch)

## License

[MIT](https://github.com/P3TERX/Actions-OpenWrt/blob/main/LICENSE) © [**P3TERX**](https://p3terx.com)
