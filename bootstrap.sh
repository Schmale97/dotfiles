#!/usr/bin/env bash
# Sets up a fresh Mac from this repo. Safe to run again.
#
#   curl -fsSL https://raw.githubusercontent.com/Schmale97/dotfiles/master/bootstrap.sh | bash
#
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

# Read the values the flake will use, and make sure they match this Mac.
setting() { sed -nE "s/^ *$1 = \"([^\"]*)\";.*/\1/p" settings.nix | head -1; }
USER_IN_SETTINGS="$(setting user)"
HOST="$(setting hostname)"
DOTFILES_IN_SETTINGS="$(setting dotfiles)"
[[ "$USER_IN_SETTINGS" == "$(whoami)" ]] ||
  die "settings.nix has user = \"$USER_IN_SETTINGS\" but you are \"$(whoami)\". Edit $DOTFILES/settings.nix and run this again."
[[ "$DOTFILES_IN_SETTINGS" == "$DOTFILES" ]] ||
  die "settings.nix has dotfiles = \"$DOTFILES_IN_SETTINGS\" but the repo is at $DOTFILES. Edit settings.nix and run this again."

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

step "Installing language runtimes with mise"
mise install --yes

if ! rustup toolchain list 2>/dev/null | grep -q stable; then
  step "Installing the stable Rust toolchain"
  rustup default stable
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

step "Done"
cat <<EOF

Open a new terminal (Rex is in /Applications) to pick up the new shell.

Still to do by hand (see README.md for details):
  1. Sign in to the App Store, then run: rebuild
  2. Install Xcode:            $DOTFILES/scripts/xcode.sh
  3. Xcode > Settings > Accounts: add your Apple ID
  4. Open Tailscale and sign in
  5. Grant any permissions apps ask for (Rex, OrbStack...)
  6. Add your laptop's public key to authorizedKeys in settings.nix, then: rebuild
  7. Open nvim once to install plugins, then run :checkhealth
EOF
