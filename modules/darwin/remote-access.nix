# The Mac mini as an always-on box you can reach from a laptop, phone or iPad
# (SSH, Rex sessions, Tailscale).
{ ... }:
{
  # macOS's built-in SSH server ("Remote Login" in System Settings).
  services.openssh.enable = true;

  power = {
    sleep.computer = "never";
    restartAfterPowerFailure = true;
  };
}
