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

echo "=================================================="
echo " DIY-PART2: Applying .config fixes"
echo "=================================================="

# 1) حل تعارض ثيمات Argon (الإبقاء على argon وحذف argon-mod)
sed -i 's/^CONFIG_PACKAGE_luci-theme-argon-mod=y/# CONFIG_PACKAGE_luci-theme-argon-mod is not set/' .config

# 2) تصحيح حجم rootfs (400MB غير مناسب لجهاز NAND 128MB -> 104MB)
sed -i 's/^CONFIG_TARGET_ROOTFS_PARTSIZE=400/CONFIG_TARGET_ROOTFS_PARTSIZE=104/' .config

# 3) تعطيل MIPS16 (يسبب فشل بناء بعض الحزم)
sed -i 's/^CONFIG_USE_MIPS16=y/# CONFIG_USE_MIPS16 is not set/' .config

# 4) تفعيل luci-app-upnp إذا كان معطلاً
sed -i 's/^# CONFIG_PACKAGE_luci-app-upnp is not set/CONFIG_PACKAGE_luci-app-upnp=y/' .config

# 5) ضمان تفعيل وحدات rpcd المطلوبة لـ LuCI
for mod in file iwinfo rpcsys ucode; do
    sed -i "s/^# CONFIG_PACKAGE_rpcd-mod-${mod} is not set/CONFIG_PACKAGE_rpcd-mod-${mod}=y/" .config
done

# 6) (اختياري) تغيير عنوان IP الافتراضي
# أزل علامة # عن السطر التالي إذا أردت تغيير IP من 192.168.1.1 إلى 192.168.50.1
#sed -i 's/192.168.1.1/192.168.50.1/g' package/base-files/files/bin/config_generate

echo "=================================================="
echo " DIY-PART2: Done"
echo "=================================================="
