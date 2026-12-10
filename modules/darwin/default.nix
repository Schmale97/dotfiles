# System-level configuration (nix-darwin).
{
  lib,
  pkgs,
  self,
  settings,
  ...
}:
{
  imports = [
    ./homebrew.nix
    ./macos-defaults.nix
    ./aerospace.nix
  ]
  ++ lib.optionals (settings.role == "server") [
    ./ios.nix
    ./android.nix
    ./remote-access.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true; # some dev tools have non-free licences

  # Nix is installed with the Determinate Systems installer, which manages the
  # Nix daemon and nix.conf itself (flakes are on by default), so nix-darwin
  # must not try to manage Nix as well.
  nix.enable = false;

  networking = {
    hostName = settings.hostname;
    computerName = settings.hostname;
    localHostName = settings.hostname;
  };

  users.users.${settings.user}.home = "/Users/${settings.user}";
  # Options that apply to a user (Dock, Finder, Homebrew...) apply to this one.
  system.primaryUser = settings.user;

  # Makes /etc/zshrc load the Nix environment. Your own shell config lives in
  # modules/home/shell.nix.
  programs.zsh.enable = true;

  # Touch ID for sudo, including inside Rex/tmux sessions.
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  fonts.packages = [ pkgs.nerd-fonts.fira-mono ];

  environment.systemPackages = [ pkgs.git ];

  # Records which commit of this repo the running system was built from.
  system.configurationRevision = self.rev or self.dirtyRev or null;

  # Leave this alone after the first install, even when nix-darwin updates.
  system.stateVersion = 7;
}
