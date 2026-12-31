#!/bin/bash
# Add the upstream Argon LuCI theme feed before feeds are updated.
set -euo pipefail
cd "$(dirname "$0")"
FEEDS_FILE="openwrt/feeds.conf.default"
if ! grep -qE '^[[:space:]]*src-git[[:space:]]+argon[[:space:]]' "$FEEDS_FILE"; then
  echo 'src-git argon https://github.com/jerrykuku/luci-theme-argon.git' >> "$FEEDS_FILE"
fi
