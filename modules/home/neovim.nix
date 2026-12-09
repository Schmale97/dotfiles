{ config, pkgs, settings, ... }:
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

  # Language servers, formatters and the tree-sitter CLI. Swift's language
  # server (sourcekit-lsp) comes with Xcode.
  home.packages = with pkgs; [
    tree-sitter
    lua-language-server
    stylua
    nixd
    nixfmt
    typescript-language-server
    prettierd
  ];
}
