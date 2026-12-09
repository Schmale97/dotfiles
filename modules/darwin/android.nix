# Server only: Android tooling for Flutter, Capacitor and native Android apps.
# The SDK itself is installed by scripts/android.sh into ANDROID_HOME (set in
# modules/home/dev.nix), the same folder Android Studio uses.
{ ... }:
{
  homebrew.casks = [
    "android-studio"
    # sdkmanager, so scripts/android.sh can install the pinned SDK packages
    # without clicking through Android Studio
    "android-commandlinetools"
  ];
}
