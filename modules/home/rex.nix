# Rex itself is installed by Homebrew (cask "rex-app"); this links its config.
{ config, settings, ... }:
{
  # Symlinked to the repo so you can edit it live. Rex doesn't watch the file:
  # run `rex config check` then `rex config reload` after editing.
  xdg.configFile."rex/init.lua".source =
    config.lib.file.mkOutOfStoreSymlink "${settings.dotfiles}/config/rex/init.lua";
}
