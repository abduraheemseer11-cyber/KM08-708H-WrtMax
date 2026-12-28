#!/bin/bash
#
# Copyright (c) 2019-2020 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#

# 1. Modify default IP to 192.168.1.20
sed -i 's/192.168.1.1/192.168.1.20/g' package/base-files/files/bin/config_generate
sed -i 's/192.168.1.20/192.168.1.20/g' package/base-files/files/bin/config_generate

# 2. Modify default Hostname to AbduRaheem
sed -i 's/ImmortalWrt/AbduRaheem/g' package/base-files/files/bin/config_generate
sed -i 's/OpenWrt/AbduRaheem/g' package/base-files/files/bin/config_generate
sed -i 's/LEDE/AbduRaheem/g' package/base-files/files/bin/config_generate

# 3. Replace ImmortalWrt with WrtMax in system banner, os-release, and LuCI
find package/ feeds/ -type f \( -name "*.lua" -o -name "*.htm" -o -name "*.js" -o -name "*.po" -o -name "banner*" -o -name "os-release" -o -name "openwrt_release" \) -exec sed -i 's/ImmortalWrt/WrtMax/g' {} + 2>/dev/null || true
sed -i 's/ImmortalWrt/WrtMax/g' include/version.mk 2>/dev/null || true
sed -i 's/ImmortalWrt/WrtMax/g' package/base-files/files/etc/banner 2>/dev/null || true
sed -i 's/ImmortalWrt/WrtMax/g' package/base-files/files/etc/openwrt_release 2>/dev/null || true

# 4. Set default WiFi SSIDs (2.4GHz -> AbduRaheem_2G, 5GHz -> AbduRaheem_5G)
MAC80211_SH="package/kernel/mac80211/files/lib/wifi/mac80211.sh"
if [ -f "$MAC80211_SH" ]; then
    sed -i 's/set wireless\.default_radio${devidx}\.ssid=.*/set wireless.default_radio${devidx}.ssid=$([ "$band" = "5g" ] \&\& echo "AbduRaheem_5G" || echo "AbduRaheem_2G")/g' "$MAC80211_SH"
fi

# Ensure WiFi SSIDs and TX power are applied cleanly on first boot via uci-defaults
mkdir -p package/base-files/files/etc/uci-defaults
cat << 'EOF' > package/base-files/files/etc/uci-defaults/99-custom-wifi-settings
#!/bin/sh
for radio in radio0 radio1; do
    if uci -q get wireless.${radio} >/dev/null; then
        band=$(uci -q get wireless.${radio}.band)
        hwmode=$(uci -q get wireless.${radio}.hwmode)
        if [ "$band" = "5g" ] || [ "$hwmode" = "11a" ]; then
            uci set wireless.default_${radio}.ssid='AbduRaheem_5G'
        else
            uci set wireless.default_${radio}.ssid='AbduRaheem_2G'
        fi
        uci set wireless.${radio}.disabled='0'
    fi
done
uci commit wireless
exit 0
EOF
chmod +x package/base-files/files/etc/uci-defaults/99-custom-wifi-settings
