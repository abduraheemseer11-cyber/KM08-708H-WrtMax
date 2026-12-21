# WrtMax Firmware for Mercury KM08-708H (Raisecom MSG1500-X-00)

Custom OpenWrt/ImmortalWrt firmware tailored for **Mercury KM08-708H** (`DEVICE_raisecom_msg1500-x-00`) with **WrtMax** branding and **Quick Setup** interface.

## Default Configuration
- **System Name & Theme:** `WrtMax` (Argon Theme, English UI only)
- **LAN IPv4 Address:** `192.168.1.20` (All physical ports including WAN are bridged into `br-lan`)
- **Interfaces:** `LAN` only (`WAN` and `WAN6` removed; DHCPv4 & DHCPv6 servers disabled)
- **Firewall:** Only port `80` (HTTP) is open by default (port `443` HTTPS rule is pre-configured and disabled until enabled manually)
- **2.4GHz Wireless:**
  - **ESSID:** `AbduRaheem_2G` (Open / No password)
  - **Channel / Width:** Channel `6` (2437 MHz) / `20MHz`
  - **Country / TX Power:** `CA` (Canada) / Maximum
  - **Mode:** `Access Point`
- **5GHz Wireless:**
  - **ESSID:** `AbduRaheem_5G` (Open / No password)
  - **Channel / Width:** Channel `36` (5180 MHz) / `40MHz`
  - **Country / TX Power:** `CA` (Canada) / Maximum
  - **Mode:** `Access Point (WDS)`

## Quick Setup Menu
Available as the first item in the LuCI sidebar:
- Configure **IPv4 Address**
- Configure **2.4GHz & 5GHz** (`Mode`, `ESSID`, `Channel`, `Width`, `Maximum transmit power`)
- **Add VLAN:** Automatically creates `br-lan.<VID>` (802.1q), bridge `Pro<VID>`, unmanaged interface `VLAN<VID>` (`proto='none'`), and binds both 2.4GHz and 5GHz wireless interfaces to `VLAN<VID>`.

## Access Credentials
- **Web Interface:** `http://192.168.1.20` *(Set a static IP such as `192.168.1.10` on your device)*
- **Username:** `root`
- **Password:** `password`
