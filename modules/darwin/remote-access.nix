# The Mac mini as an always-on box you can reach from a laptop, phone or iPad
# (SSH, Rex sessions, Tailscale).
{ lib, settings, ... }:
let
  # Only lock out passwords once there's a key to log in with; otherwise a
  # fresh install would leave SSH with no way in.
  keyOnly = settings.authorizedKeys != [ ];
in
{
  # macOS's built-in SSH server ("Remote Login" in System Settings).
  services.openssh = {
    enable = true;
    allowUsers = [ settings.user ];
  };

  users.users.${settings.user}.openssh.authorizedKeys.keys = settings.authorizedKeys;

  # sshd uses the first value it reads for each setting, and macOS ships its own
  # 100-macos.conf, so this file sorts first to make sure these settings win.
  environment.etc."ssh/sshd_config.d/050-hardening.conf" = lib.mkIf keyOnly {
    text = ''
      PasswordAuthentication no
      KbdInteractiveAuthentication no
      PermitRootLogin no
      MaxAuthTries 3
    '';
  };

  power = {
    sleep.computer = "never";
    restartAfterPowerFailure = true;
  };
}
