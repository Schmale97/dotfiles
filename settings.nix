# Values for you and each of your Macs. This is the only file you should need
# to edit before running the bootstrap on a new Mac.
{
  fullName = "Callum Smale";
  email = "71267909+Schmale97@users.noreply.github.com";

  # Optional work git identity, used for repos under `dir`.
  # Set to null to disable, e.g.
  #   work = { dir = "~/Work/"; email = "you@company.com"; };
  work = null;

  # Public SSH keys allowed to log in to the server, e.g. your laptop's
  # `cat ~/.ssh/id_ed25519.pub`. Public keys are safe to commit.
  # Once this list has at least one key, password logins over SSH are turned off.
  authorizedKeys = [
    # "ssh-ed25519 AAAA... callum@laptop"
  ];

  # Obsidian notes: a private GitHub repo cloned to ~/<dir> on every Mac and
  # synced in the background. The bootstrap creates the repo if it's missing.
  notes = {
    repo = "Schmale97/notes";
    dir = "Notes";
  };

  # One entry per Mac. The name becomes the computer name and local hostname,
  # and is what you rebuild with (`darwin-rebuild switch --flake ~/.dotfiles#<name>`).
  #   user: the macOS short user name on that Mac (run `whoami` there)
  #   role: "server" = the always-on dev machine (Xcode, iOS tools, SSH server)
  #         "client" = a machine you work from and SSH into the server with
  hosts = {
    mac-mini = {
      user = "callum";
      role = "server";
    };

    # Placeholder: rename to your laptop's name and fix the user name.
    macbook = {
      user = "callum";
      role = "client";
    };
  };
}
