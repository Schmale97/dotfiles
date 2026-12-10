# Server only: everything needed to build and run iOS apps. Lists here are
# merged with the ones in homebrew.nix.
{ ... }:
{
  homebrew = {
    taps = [ "xcodesorg/made" ];

    brews = [
      # Installs and switches between Xcode versions (see scripts/xcode.sh)
      "xcodesorg/made/xcodes"

      # iOS tooling. These come from Homebrew because its bottles track the
      # Swift toolchain more reliably than nixpkgs does.
      "swiftlint"
      "swiftformat"
      "xcbeautify"
      "xcodegen"
      "fastlane"
      # Lets sourcekit-lsp (Swift in Neovim) understand .xcodeproj projects
      "xcode-build-server"
      # iOS dependencies for Flutter plugins and Capacitor
      "cocoapods"
    ];

    casks = [
      # Docker engine and Linux VMs
      "orbstack"
    ];
  };

  system.defaults.CustomUserPreferences."com.apple.dt.Xcode" = {
    ShowBuildOperationDuration = true;
    IDEIndexerActivityShowNumericProgress = true;
    # Catppuccin Frappé (installed by modules/home/theme.nix), light and dark
    XCFontAndColorCurrentTheme = "Catppuccin Frappé.xccolortheme";
    XCFontAndColorCurrentDarkTheme = "Catppuccin Frappé.xccolortheme";
  };
}
