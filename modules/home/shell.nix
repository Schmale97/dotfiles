# zsh, prompt and everyday CLI tools. Replaces symlinks/zshrc, symlinks/zshenv,
# antidote and the bat/starship symlinks from the old dotbot setup.
{
  lib,
  pkgs,
  settings,
  ...
}:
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

    initContent = lib.mkMerge [
      # fzf-tab: Tab opens a fuzzy-searchable menu. It has to load after
      # compinit (570) and before autosuggestions (700) wrap the widgets.
      (lib.mkOrder 600 "source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh")
      ''
        setopt histNoStore
        setopt incAppendHistoryTime
        setopt globDots
      ''
    ];
  };

  home.sessionVariables = {
    NULLCMD = "bat";
    MANPAGER = "sh -c 'col -bx | bat -l man -p'";
  };

  home.sessionPath = [ "$HOME/.cargo/bin" ];

  home.packages = with pkgs; [
    zsh-completions # extra completions for many CLIs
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

  # Ctrl+T (files) and Alt+C (folders); Ctrl+R belongs to atuin below.
  programs.fzf = {
    enable = true;
    historyWidget.command = "";
  };

  # Completions with descriptions for 1,000+ CLIs (git, gh, gcloud, terraform,
  # flutter, docker...), on top of the ones each tool ships.
  programs.carapace.enable = true;

  # Searchable shell history, synced between your Macs once you run
  # `atuin login` (or `atuin register`). Ctrl+R opens it; the up arrow stays
  # as prefix search.
  programs.atuin = {
    enable = true;
    flags = [ "--disable-up-arrow" ];
    settings = {
      style = "compact";
      inline_height = 20;
    };
  };
  programs.zoxide.enable = true; # `z <part of a path>` to jump around

  # Loads per-project environments from .envrc / flake.nix automatically.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
