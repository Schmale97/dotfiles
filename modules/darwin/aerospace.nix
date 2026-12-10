# AeroSpace tiling window manager (every Mac). Its config is in
# config/aerospace/aerospace.toml, linked by modules/home/aerospace.nix.
{ ... }:
{
  homebrew = {
    taps = [ "nikitabobko/tap" ];
    casks = [ "nikitabobko/tap/aerospace" ];
  };

  # Settings AeroSpace's guide recommends.
  system.defaults = {
    # One Space across all displays: AeroSpace's workspaces replace Spaces, and
    # macOS is buggier with focus when each display has its own. Takes effect
    # after logging out and back in.
    spaces.spans-displays = true;
    # Mission Control is otherwise unreadable with AeroSpace's hidden windows.
    dock.expose-group-apps = true;
    # Ctrl+Cmd+drag anywhere on a window to move it (handy for floating ones).
    NSGlobalDomain.NSWindowShouldDragOnGesture = true;
  };
}
