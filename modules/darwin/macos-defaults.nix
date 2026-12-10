# macOS settings that would otherwise be clicked through in System Settings.
# Search for more at https://nix-darwin.github.io/nix-darwin/manual/
{ ... }:
{
  system.defaults = {
    NSGlobalDomain = {
      # Dark mode, to match the Catppuccin Frappé theme (modules/home/theme.nix)
      AppleInterfaceStyle = "Dark";
      AppleShowAllExtensions = true;

      # Fast key repeat, and hold-to-repeat instead of the accent popup
      # (important for hjkl in Neovim).
      KeyRepeat = 2;
      InitialKeyRepeat = 15;
      ApplePressAndHoldEnabled = false;

      # No "smart" text substitutions (they mangle code and commands).
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticDashSubstitutionEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;
      NSAutomaticQuoteSubstitutionEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;

      NSDocumentSaveNewDocumentsToCloud = false;
    };

    dock = {
      autohide = true;
      show-recents = false;
      mru-spaces = false; # don't reorder Spaces by recent use
      tilesize = 48;
    };

    finder = {
      AppleShowAllFiles = true;
      ShowPathbar = true;
      ShowStatusBar = true;
      FXPreferredViewStyle = "clmv"; # column view
      FXDefaultSearchScope = "SCcf"; # search the current folder
      FXEnableExtensionChangeWarning = false;
      _FXShowPosixPathInTitle = true;
    };

    screencapture.location = "~/Pictures/Screenshots";

    loginwindow.GuestEnabled = false;

    CustomUserPreferences = {
      "com.apple.desktopservices" = {
        # No .DS_Store files on network shares or USB drives
        DSDontWriteNetworkStores = true;
        DSDontWriteUSBStores = true;
      };
    };
  };

  # Built-in firewall. Signed apps (including macOS's SSH and Screen Sharing,
  # and Tailscale) can still accept connections; stealth mode stops the Mac
  # answering pings and port probes from devices that aren't allowed in.
  networking.applicationFirewall = {
    enable = true;
    enableStealthMode = true;
    allowSigned = true;
    allowSignedApp = true;
  };

  # Caps Lock becomes Escape: much nicer in Neovim.
  system.keyboard = {
    enableKeyMapping = true;
    remapCapsLockToEscape = true;
  };
}
