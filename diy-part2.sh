#!/bin/bash
# WrtMax branding and Argon theme selection.
set -euo pipefail
cd "$(dirname "$0")"

# Keep the distribution identity consistent in both release branches.
if grep -q '^CONFIG_VERSION_DIST=' .config; then
  sed -i 's/^CONFIG_VERSION_DIST=.*/CONFIG_VERSION_DIST="WrtMax"/' .config
else
  echo 'CONFIG_VERSION_DIST="WrtMax"' >> .config
fi

# Select Argon instead of the stock Bootstrap theme.
sed -i '/^CONFIG_PACKAGE_luci-theme-bootstrap=y$/d' .config
if grep -q '^CONFIG_PACKAGE_luci-theme-argon=' .config; then
  sed -i 's/^CONFIG_PACKAGE_luci-theme-argon=.*/CONFIG_PACKAGE_luci-theme-argon=y/' .config
else
  echo 'CONFIG_PACKAGE_luci-theme-argon=y' >> .config
fi
