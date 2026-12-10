# Your user account (home-manager): shell, dotfiles, CLI tools.
{ lib, settings, ... }:
{
  imports = [
    ./shell.nix
    ./git.nix
    ./ssh.nix
    ./neovim.nix
    ./rex.nix
    ./aerospace.nix
    ./agents.nix
    ./notes.nix
    ./cheatsheet.nix
    ./theme.nix
  ]
  ++ lib.optionals (settings.role == "server") [ ./dev.nix ];

  home.username = settings.user;
  home.homeDirectory = "/Users/${settings.user}";

  home.sessionVariables.DOTFILES = settings.dotfiles;

  # Folders that should always exist
  home.file."Repositories/.keep".text = "";
  home.file."Pictures/Screenshots/.keep".text = "";

  programs.home-manager.enable = true;

  # Leave this alone after the first install, even when home-manager updates.
  home.stateVersion = "26.11";
}
