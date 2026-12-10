{
  config,
  lib,
  pkgs,
  settings,
  ...
}:
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    # Neovim's config is plain Lua in config/nvim, managed by lazy.nvim, so
    # home-manager must not write its own init.lua.
    sideloadInitLua = true;
  };

  # Symlinked straight to the repo (not copied into the read-only Nix store),
  # so you can edit the Lua and restart Neovim without a rebuild, and
  # lazy.nvim can write lazy-lock.json. Commit the lock file.
  xdg.configFile."nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${settings.dotfiles}/config/nvim";

  # Language servers and formatters. Every Mac gets what's needed to edit
  # config and notes; the project languages are server only. A few come from
  # elsewhere: sourcekit-lsp with Xcode, rust-analyzer with rustup, and Dart's
  # server with Flutter.
  home.packages =
    with pkgs;
    [
      tree-sitter
      lua-language-server
      stylua
      nixd
      nixfmt
      yaml-language-server
      vscode-langservers-extracted # HTML, CSS, JSON
      prettierd
    ]
    ++ lib.optionals (settings.role == "server") [
      typescript-language-server
      astro-language-server
      tailwindcss-language-server
      basedpyright
      ruff
      terraform-ls
      dockerfile-language-server
      docker-compose-language-service
    ];
}
