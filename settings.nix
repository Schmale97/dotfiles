# Machine-specific values. This is the only file you should need to edit
# before running the bootstrap on a new Mac.
{
  # Your macOS short user name: run `whoami` on the Mac to check.
  user = "callum";
  fullName = "Callum Smale";
  email = "71267909+Schmale97@users.noreply.github.com";

  # Used for the computer name, the local hostname and the flake target
  # (`darwin-rebuild switch --flake ~/.dotfiles#mac-mini`).
  hostname = "mac-mini";

  # Where this repo is cloned. Neovim and Rex configs are symlinked straight
  # here so you can edit them without rebuilding.
  dotfiles = "/Users/callum/.dotfiles";

  # Optional work git identity, used for repos under `dir`.
  # Set to null to disable, e.g.
  #   work = { dir = "~/Work/"; email = "you@company.com"; };
  work = null;

  # Public SSH keys allowed to log in to this Mac, e.g. your laptop's
  # `cat ~/.ssh/id_ed25519.pub`. Public keys are safe to commit.
  # Once this list has at least one key, password logins over SSH are turned off.
  authorizedKeys = [
    # "ssh-ed25519 AAAA... callum@laptop"
  ];
}
