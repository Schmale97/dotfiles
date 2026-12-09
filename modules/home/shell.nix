# zsh, prompt and everyday CLI tools. Replaces symlinks/zshrc, symlinks/zshenv,
# antidote and the bat/starship symlinks from the old dotbot setup.
{ pkgs, settings, ... }:
let
  pm = "${settings.dotfiles}/scripts/node_package_managers.zsh";
in
{
  programs.zsh = {
    enable = true;
    autocd = true;

    # These used to be antidote plugins.
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    historySubstringSearch.enable = true; # bound to the up/down arrows

    history = {
      size = 5000;
      save = 4000;
      ignoreAllDups = true;
      extended = true;
    };

    shellAliases = {
      cat = "bat";
      rm = "trash"; # built into macOS 15+
      trail = "<<<\${(F)path}";
      ftrail = "<<<\${(F)fpath}";
      lh = ''fc -RI; echo "loaded and showing..."; history;'';

      # Refuse the wrong package manager for a project (checks the lockfile)
      npm = "${pm} npm";
      pnpm = "${pm} pnpm";
      yarn = "${pm} yarn";
      pn = "pnpm";

      # Apply changes to this repo
      rebuild = "sudo darwin-rebuild switch --flake ${settings.dotfiles}#${settings.hostname}";
    };

    initContent = ''
      setopt histNoStore
      setopt incAppendHistoryTime
      setopt globDots
    '';
  };

  home.sessionVariables = {
    NULLCMD = "bat";
    MANPAGER = "sh -c 'col -bx | bat -l man -p'";
  };

  home.sessionPath = [ "$HOME/.cargo/bin" ];

  home.packages = with pkgs; [
    ripgrep
    fd
    jq
    httpie
  ];

  # Kept as a TOML file so it stays easy to edit; includes the Firebase module.
  programs.starship = {
    enable = true;
    settings = builtins.fromTOML (builtins.readFile ../../config/starship.toml);
  };

  programs.bat = {
    enable = true;
    config.map-syntax = [
      ".*ignore:Git Ignore"
      ".env.*:DotENV"
    ];
  };

  # Maintained successor to exa; adds ls/ll/la/lt aliases.
  programs.eza = {
    enable = true;
    git = true;
    icons = "auto";
  };

  programs.fzf.enable = true;
  programs.zoxide.enable = true; # `z <part of a path>` to jump around

  # Loads per-project environments from .envrc / flake.nix automatically.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
