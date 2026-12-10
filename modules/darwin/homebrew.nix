# GUI apps and a few macOS-specific tools come from Homebrew. nix-darwin
# generates the Brewfile and runs `brew bundle` on every switch. Command-line
# tools that Nix packages well live in modules/home instead.
# This file is for every Mac; server-only additions live in ios.nix.
{ ... }:
{
  homebrew = {
    enable = true;
    # Puts Homebrew's bin folder on PATH and loads its zsh completions
    # (rex, aerospace, xcodes...). Off by default in nix-darwin.
    enableZshIntegration = true;

    onActivation = {
      autoUpdate = true;
      upgrade = true;
      # Anything installed through brew but not listed here is uninstalled on
      # switch, so this file always matches the machine. Change to "none" if
      # you want to experiment with `brew install` by hand.
      cleanup = "uninstall";
    };

    casks = [
      # Terminal + multiplexer (also puts the `rex` CLI on your PATH). On a
      # client it attaches to sessions running on the server.
      "rex-app"

      # Coding agents. Casks rather than Nix because they ship updates almost
      # daily and update themselves. Global rules: modules/home/agents.nix.
      "claude-code"
      "antigravity-cli" # Google's agent (`agy`)

      # Private network between your devices; how the laptop reaches the mini
      "tailscale-app"

      # Notes app. The vault syncs through git, not paid Obsidian Sync: see
      # modules/home/notes.nix.
      "obsidian"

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
