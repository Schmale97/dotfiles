# GUI apps and a few macOS-specific tools come from Homebrew. nix-darwin
# generates the Brewfile and runs `brew bundle` on every switch. Command-line
# tools that Nix packages well live in modules/home instead.
{ ... }:
{
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = true;
      upgrade = true;
      # Anything installed through brew but not listed here is uninstalled on
      # switch, so this file always matches the machine. Change to "none" if
      # you want to experiment with `brew install` by hand.
      cleanup = "uninstall";
    };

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
    ];

    casks = [
      # Terminal + multiplexer (also puts the `rex` CLI on your PATH)
      "rex-app"

      # Google's coding agent (`agy`). Reads AGENTS.md like other agents.
      "antigravity-cli"

      # Docker engine and Linux VMs
      "orbstack"

      # Remote access to the Mac mini (pairs with Rex's iOS app)
      "tailscale-app"

      # Carried over from the old Brewfile
      "google-chrome"
      "nordpass"
      "nordvpn"
      "postman"
      "spotify"
    ];

    # Mac App Store apps, as "Name" = id. Sign in to the App Store first.
    # Xcode is deliberately not here: scripts/xcode.sh pins its version.
    masApps = { };
  };
}
