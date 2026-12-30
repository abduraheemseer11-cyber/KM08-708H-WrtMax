KT KM08-708H OpenWrt configuration update

Replace the repository's existing diy-part2.sh with the included file.
No change to config.txt is required for the requested runtime LAN/DHCP/Wi-Fi settings.

The script adds a first-boot UCI defaults script to files/etc/uci-defaults/.

Requested settings:
- LAN address: 192.168.1.20/24
- IPv4 DHCP disabled
- DHCPv6/RA/NDP disabled
- WAN and WAN6 interfaces removed
- 2.4 GHz: AbduRaheem_2G, open, channel 6, HT20, country PA
- 5 GHz: AbduRaheem_5G, open, channel 36, VHT20, country PA
- Requested txpower value: 36 dBm

Important: the regulatory domain (Panama/PA), driver, and radio hardware may
limit the actual transmit power below 36 dBm. The configuration cannot override
regulatory or hardware limits. Open Wi-Fi networks have no password and are
accessible to anyone within range.

After flashing, connect to the LAN port or Wi-Fi and access:
http://192.168.1.20

Because DHCP is disabled, configure a static client address in 192.168.1.0/24
(e.g. 192.168.1.10/24) if your computer does not already have one.
