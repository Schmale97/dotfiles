# SSH client config. The key itself is generated per machine by bootstrap.sh
# and never stored in this repo.
{ lib, settings, ... }:
let
  # Every server in settings.nix except this machine, so `ssh mac-mini` works
  # from the laptop with the right user. The name resolves over Tailscale.
  servers = lib.filterAttrs (
    name: host: host.role == "server" && name != settings.hostname
  ) settings.hosts;
in
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = lib.mapAttrs (name: host: {
      HostName = name;
      User = host.user;
    }) servers
    // {
      "*" = {
        IdentityFile = "~/.ssh/id_ed25519";
        # Keep the key's passphrase in the macOS keychain and load it into the
        # agent on first use, so you type it once rather than on every push.
        AddKeysToAgent = "yes";
        UseKeychain = "yes";
        ServerAliveInterval = 60;
      };
    };
  };
}
