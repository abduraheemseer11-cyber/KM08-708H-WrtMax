#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part1.sh
# Description: OpenWrt DIY script part 1 (Before Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Ensure the helloworld feed exists exactly once and is uncommented
if grep -qE '^[[:space:]]*#?[[:space:]]*src-git[[:space:]]+helloworld' feeds.conf.default; then
    sed -i -E 's|^[[:space:]]*#?[[:space:]]*(src-git[[:space:]]+helloworld.*)|\1|' feeds.conf.default
else
    echo 'src-git helloworld https://github.com/fw876/helloworld' >> feeds.conf.default
fi
