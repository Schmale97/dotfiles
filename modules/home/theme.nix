# One colour scheme everywhere: Catppuccin Frappé. Change `flavor` (latte,
# frappe, macchiato, mocha) or `accent` here and every tool below follows.
{
  lib,
  settings,
  catppuccin-xcode,
  catppuccin-starship,
  ...
}:
{
  # catppuccin/nix themes every supported program that's enabled: starship,
  # bat, delta, eza, fzf (and fzf-tab), lazygit, atuin, zsh syntax highlighting.
  catppuccin = {
    enable = true;
    autoEnable = true;
    flavor = "frappe";
    accent = "mauve";

    # Neovim's config is plain Lua (config/nvim/init.lua), which loads the
    # catppuccin.nvim plugin itself; keep the module out of it.
    nvim.enable = false;

    # The module's starship port downloads its palette while evaluating (slow,
    # and breaks evaluating the config without building). Set it below from a
    # pinned flake input instead.
    starship.enable = false;
  };

  programs.starship.settings = {
    palette = "catppuccin_frappe";
  }
  // lib.importTOML "${catppuccin-starship}/themes/frappe.toml";

  # Xcode (server only): install the theme; modules/darwin/ios.nix selects it.
  home.file = lib.mkIf (settings.role == "server") {
    "Library/Developer/Xcode/UserData/FontAndColorThemes/Catppuccin Frappé.xccolortheme".source =
      "${catppuccin-xcode}/themes/Catppuccin Frappé.xccolortheme";
  };
}
