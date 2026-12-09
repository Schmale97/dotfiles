# SSH client config. The key itself is generated per machine by bootstrap.sh
# and never stored in this repo.
{ ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      IdentityFile = "~/.ssh/id_ed25519";
      # Keep the key's passphrase in the macOS keychain and load it into the
      # agent on first use, so you type it once rather than on every push.
      AddKeysToAgent = "yes";
      UseKeychain = "yes";
      ServerAliveInterval = 60;
    };
  };
}
