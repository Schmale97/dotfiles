#!/usr/bin/env bash
# Sets up a fresh Mac from this repo. Safe to run again.
#
#   curl -fsSL https://raw.githubusercontent.com/Schmale97/dotfiles/master/bootstrap.sh | bash -s -- <host>
#
# <host> is a name from `hosts` in settings.nix (e.g. mac-mini). After the first
# run the Mac is renamed to match, so later runs can leave it out.
set -euo pipefail

REPO_URL="https://github.com/Schmale97/dotfiles.git"
DOTFILES="${DOTFILES:-$HOME/.dotfiles}"

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
die() { printf '\n\033[1;31mError: %s\033[0m\n' "$*" >&2; exit 1; }

[[ "$(uname -s)" == "Darwin" ]] || die "This script is for macOS."
[[ "$(uname -m)" == "arm64" ]] || die "This config targets Apple Silicon (aarch64-darwin)."

# 1. Xcode command line tools (git, clang) ---------------------------------------
if ! xcode-select -p >/dev/null 2>&1; then
  step "Installing Xcode command line tools (accept the dialog that appears)"
  xcode-select --install || true
  until xcode-select -p >/dev/null 2>&1; do sleep 10; done
fi

# 2. This repo -----------------------------------------------------------------------
if [[ ! -d "$DOTFILES/.git" ]]; then
  step "Cloning dotfiles into $DOTFILES"
  git clone "$REPO_URL" "$DOTFILES"
fi
cd "$DOTFILES"

# Which entry in settings.nix this Mac is, and check it matches.
HOST="${1:-$(scutil --get LocalHostName)}"
host_field() {
  awk -v h="$HOST" -v k="$1" '
    $1 == h && $2 == "=" && $3 == "{" { inside = 1; next }
    inside && $1 == "};" { exit }
    inside && $1 == k { gsub(/[";]/, "", $3); print $3; exit }
  ' settings.nix
}
ROLE="$(host_field role)"
if [[ -z "$ROLE" ]]; then
  hosts="$(awk '$2 == "=" && $3 == "{" && $1 != "hosts" { printf "%s ", $1 }' settings.nix)"
  die "No host \"$HOST\" in settings.nix (found: $hosts). Run with a name, e.g. bash -s -- mac-mini, or add this Mac to settings.nix."
fi
[[ "$(host_field user)" == "$(whoami)" ]] ||
  die "settings.nix has user = \"$(host_field user)\" for $HOST but you are \"$(whoami)\". Edit $DOTFILES/settings.nix and run this again."
[[ "$DOTFILES" == "$HOME/.dotfiles" ]] ||
  die "The config expects this repo at ~/.dotfiles, not $DOTFILES."
step "Setting up $HOST as a $ROLE"

# 3. Homebrew (nix-darwin drives it, but doesn't install it) ----------------------------
if [[ ! -x /opt/homebrew/bin/brew ]]; then
  step "Installing Homebrew"
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

# 4. Nix (Determinate Systems installer: flakes on, clean uninstall) ----------------------
if ! command -v nix >/dev/null 2>&1 && [[ ! -x /nix/var/nix/profiles/default/bin/nix ]]; then
  step "Installing Nix"
  curl -fsSL https://install.determinate.systems/nix | sh -s -- install --no-confirm
fi
# shellcheck disable=SC1091
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh

# 5. Apply the configuration -------------------------------------------------------------
if command -v darwin-rebuild >/dev/null 2>&1; then
  step "Applying configuration"
  sudo darwin-rebuild switch --flake "$DOTFILES#$HOST"
else
  # nix-darwin refuses to overwrite shell files it doesn't recognise, and the
  # Nix installer edits them, so move them aside on the very first run.
  for f in /etc/zshrc /etc/bashrc /etc/zshenv; do
    if [[ -e "$f" && ! -L "$f" ]]; then
      sudo mv "$f" "$f.before-nix-darwin"
    fi
  done
  step "Applying configuration for the first time (this takes a while)"
  sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake "$DOTFILES#$HOST"
fi

# 6. Things that need the new environment ---------------------------------------------------
PATH="/etc/profiles/per-user/$(whoami)/bin:/run/current-system/sw/bin:$PATH"
export PATH

if [[ "$ROLE" == "server" ]]; then
  step "Installing language runtimes with mise"
  mise install --yes

  if ! rustup toolchain list 2>/dev/null | grep -q stable; then
    step "Installing the stable Rust toolchain"
    rustup default stable
  fi
  rustup component add rust-analyzer # Rust language server for Neovim

  if [[ ! -e "$HOME/fvm/default" ]]; then
    step "Installing Flutter (stable) with FVM"
    fvm install stable </dev/tty
    fvm global stable </dev/tty
  fi
fi

# 7. SSH key for GitHub --------------------------------------------------------------------
# One key per machine, generated here and never copied around. Prompts read
# from the terminal because stdin is this script when run through curl | bash.
if [[ ! -f "$HOME/.ssh/id_ed25519" ]]; then
  step "Creating an SSH key (choose a passphrase; macOS keychain remembers it)"
  mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
  ssh-keygen -t ed25519 -C "$(whoami)@$HOST" -f "$HOME/.ssh/id_ed25519" </dev/tty
  ssh-add --apple-use-keychain "$HOME/.ssh/id_ed25519" </dev/tty
fi

if ! gh auth status >/dev/null 2>&1; then
  step "Signing in to GitHub (say yes when asked to upload your SSH key)"
  gh auth login --hostname github.com --git-protocol ssh --web </dev/tty
fi

# Point this repo at SSH now that a key exists, so pushes don't need a token.
git -C "$DOTFILES" remote set-url origin "git@github.com:Schmale97/dotfiles.git"

# 8. Notes vault (needs the GitHub sign-in above) ----------------------------------------------
step "Setting up notes"
notes-init

step "Done"
echo
echo "Open a new terminal (Rex is in /Applications) to pick up the new shell."
echo "Still to do by hand (see README.md for details):"
if [[ "$ROLE" == "server" ]]; then
  cat <<EOF
  1. Sign in to the App Store, then run: rebuild
  2. Install Xcode:            $DOTFILES/scripts/xcode.sh
  3. Xcode > Settings > Accounts: add your Apple ID
     Android SDK + emulator:   $DOTFILES/scripts/android.sh
     Sign in to clouds:        gcloud auth login, supabase login, vercel login
  4. Open Tailscale and sign in
  5. System Settings > General > Sharing: turn on Screen Sharing
  6. Grant any permissions apps ask for (Rex, OrbStack...)
  7. Open nvim once to install plugins, then run :checkhealth
EOF
else
  cat <<EOF
  1. Open Tailscale and sign in (same account as the server)
  2. Add this Mac's key to authorizedKeys in settings.nix, commit and push,
     then on the server: git pull && rebuild
       $(cat "$HOME/.ssh/id_ed25519.pub")
  3. Test it: ssh <server name from settings.nix>
EOF
fi
