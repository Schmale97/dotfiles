#!/usr/bin/env bash
# Installs the pinned Android SDK packages into ANDROID_HOME and creates an
# emulator. Safe to run again. Asks you to accept Google's SDK licences.
#
# Build tools aren't listed: Gradle downloads the versions each project needs.
set -euo pipefail

ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
API=37 # Android 17. Bump when you want a newer platform/emulator image.
IMAGE="system-images;android-$API;google_apis_playstore;arm64-v8a"
AVD="pixel-api$API"

PACKAGES=(
  "platform-tools" # adb
  "emulator"
  "cmdline-tools;latest"
  "platforms;android-$API"
  "$IMAGE"
)

command -v sdkmanager >/dev/null ||
  { echo "sdkmanager not found: run 'rebuild' first (android-commandlinetools cask)." >&2; exit 1; }

mkdir -p "$ANDROID_HOME"

echo "==> Android SDK licences (read, then accept)"
sdkmanager --sdk_root="$ANDROID_HOME" --licenses

echo "==> Installing SDK packages"
sdkmanager --sdk_root="$ANDROID_HOME" "${PACKAGES[@]}"

if "$ANDROID_HOME/emulator/emulator" -list-avds | grep -qx "$AVD"; then
  echo "==> Emulator $AVD already exists"
else
  echo "==> Creating emulator $AVD"
  # "no" answers the "custom hardware profile?" prompt
  echo no | "$ANDROID_HOME/cmdline-tools/latest/bin/avdmanager" create avd \
    --name "$AVD" --package "$IMAGE" --device pixel_8
fi

echo "==> Done. Start it with: emulator -avd $AVD   (then check: flutter doctor)"
