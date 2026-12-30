#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

set -e

# Install first-boot defaults for the Mercury KT KM08-708H.
# These UCI defaults are applied on the router's first boot after flashing.
mkdir -p files/etc/uci-defaults
cat > files/etc/uci-defaults/99-km08-708h-defaults <<'UCI_DEFAULTS'
#!/bin/sh

# LAN management address
uci set network.lan.proto='static'
uci set network.lan.ipaddr='192.168.1.20'
uci set network.lan.netmask='255.255.255.0'

# Remove routed WAN interfaces; keep LAN (and the system loopback).
uci -q delete network.wan
uci -q delete network.wan6

# Disable IPv4 DHCP and all IPv6 DHCP/RA services on LAN.
uci set dhcp.lan.ignore='1'
uci set dhcp.lan.dhcpv6='disabled'
uci set dhcp.lan.ra='disabled'
uci set dhcp.lan.ndp='disabled'
uci set dhcp.odhcpd.maindhcp='0'

# Configure wireless radios and their AP interface sections.
# Prefer explicit band information; use the common radio0=2.4GHz,
# radio1=5GHz ordering only as a fallback for this dual-band platform.
for radio in $(uci -q show wireless | sed -n "s/^wireless\.\([^.=]*\)=wifi-device$/\1/p"); do
    band="$(uci -q get wireless."$radio".band 2>/dev/null || true)"
    hwmode="$(uci -q get wireless."$radio".hwmode 2>/dev/null || true)"
    if [ "$band" = "2g" ] || [ "$hwmode" = "11g" ]; then
        ssid='AbduRaheem_2G'
        channel='6'
        htmode='HT20'
    elif [ "$band" = "5g" ] || [ "$hwmode" = "11a" ]; then
        ssid='AbduRaheem_5G'
        channel='36'
        htmode='VHT20'
    elif [ -z "$band" ] && [ -z "$hwmode" ] && [ "$radio" = "radio0" ]; then
        ssid='AbduRaheem_2G'
        channel='6'
        htmode='HT20'
    elif [ -z "$band" ] && [ -z "$hwmode" ] && [ "$radio" = "radio1" ]; then
        ssid='AbduRaheem_5G'
        channel='36'
        htmode='VHT20'
    else
        continue
    fi

    uci set wireless."$radio".disabled='0'
    uci set wireless."$radio".country='PA'
    uci set wireless."$radio".channel="$channel"
    uci set wireless."$radio".htmode="$htmode"
    # Requested value. The regulatory domain and radio hardware may cap it.
    uci set wireless."$radio".txpower='36'

    for iface in $(uci -q show wireless | sed -n "s/^wireless\.\([^.=]*\)=wifi-iface$/\1/p"); do
        [ "$(uci -q get wireless."$iface".device 2>/dev/null || true)" = "$radio" ] || continue
        uci set wireless."$iface".mode='ap'
        uci set wireless."$iface".network='lan'
        uci set wireless."$iface".ssid="$ssid"
        uci set wireless."$iface".encryption='none'
        uci -q delete wireless."$iface".key
        uci set wireless."$iface".disabled='0'
    done
done

uci commit network
uci commit dhcp
uci commit wireless

# Stop the DHCP server services. dnsmasq remains available for DNS if configured.
/etc/init.d/odhcpd disable 2>/dev/null || true
/etc/init.d/odhcpd stop 2>/dev/null || true

exit 0
UCI_DEFAULTS
chmod 0755 files/etc/uci-defaults/99-km08-708h-defaults
