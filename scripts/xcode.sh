#!/usr/bin/env bash
# Installs and selects the Xcode version in .xcode-version, then gets it ready
# for iOS work. Safe to run again. Asks for your Apple ID the first time.
set -euo pipefail

cd "$(dirname "$0")/.."
version="$(tr -d '[:space:]' < .xcode-version)"

if [[ "$version" == "latest" ]]; then
  echo "==> Installing the latest Xcode (pin a version in .xcode-version once you know it)"
  xcodes install --latest --experimental-unxip || true # exits non-zero if already installed
  version="$(xcodes installed | tail -1 | awk '{print $1}')"
elif xcodes installed | grep -qE "^${version//./\\.}( |\.0 )"; then
  echo "==> Xcode $version is already installed"
else
  echo "==> Installing Xcode $version"
  xcodes install "$version" --experimental-unxip
fi

echo "==> Selecting Xcode $version"
xcodes select "$version"

echo "==> Accepting the licence and running first-launch setup"
sudo xcodebuild -license accept
sudo xcodebuild -runFirstLaunch

echo "==> Downloading the iOS simulator runtime"
xcodebuild -downloadPlatform iOS

echo "==> Done: $(xcodebuild -version | head -1)"
