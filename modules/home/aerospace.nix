# AeroSpace itself is installed in modules/darwin/aerospace.nix; this links its
# config. Symlinked to the repo and auto-reloaded, so edits apply immediately.
{ config, settings, ... }:
{
  xdg.configFile."aerospace/aerospace.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${settings.dotfiles}/config/aerospace/aerospace.toml";
}
