#!/bin/bash
#
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#

# 1. Modify default IP to 192.168.1.20
sed -i 's/192.168.1.1/192.168.1.20/g' package/base-files/files/bin/config_generate

# 2. Change default hostname & banner from OpenWrt/ImmortalWrt to WrtMax
sed -i 's/ImmortalWrt/WrtMax/g' package/base-files/files/bin/config_generate
sed -i 's/OpenWrt/WrtMax/g' package/base-files/files/bin/config_generate
sed -i 's/ImmortalWrt/WrtMax/g' include/version.mk 2>/dev/null || true
sed -i 's/OpenWrt/WrtMax/g' include/version.mk 2>/dev/null || true

# 3. Set Argon as default theme
sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile

# 4. Set default language to English and remove Chinese defaults
sed -i "s/luci.main.lang=.*/luci.main.lang='en'/g" feeds/luci/modules/luci-base/root/etc/config/luci
sed -i '/zh_cn/d' package/lean/default-settings/files/zzz-default-settings 2>/dev/null || true
sed -i '/zh-cn/d' package/emortal/default-settings/files/99-default-settings 2>/dev/null || true
sed -i "s/option lang 'auto'/option lang 'en'/g" feeds/luci/modules/luci-base/root/etc/config/luci

# 5. Update Argon theme branding text to WrtMax
find package/luci-theme-argon feeds/luci/themes/luci-theme-argon -type f \( -name "*.htm" -o -name "*.lua" -o -name "*.js" \) -exec sed -i 's/OpenWrt/WrtMax/g; s/ImmortalWrt/WrtMax/g' {} + 2>/dev/null || true

# 6. Ensure executable permissions on custom files
chmod +x files/etc/uci-defaults/* 2>/dev/null || true
chmod +x files/usr/libexec/rpcd/* 2>/dev/null || true
