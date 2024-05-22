#!/usr/bin/env zsh

if exists nvm ; then
  echo "nvm exists, skipping install"
else
  PROFILE=/dev/null bash -c 'curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.3/install.sh | bash'
fi
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" # This loads nvm
if [ $(nvm current) = "none" ]; then
  nvm install --lts
  nvm use default
else
  echo "Current node verison $(nvm current)"
fi
corepack enable
corepack prepare pnpm@latest --activate

# # Install Global NPM Packages
pnpm install firebase-tools --global
pnpm install trash-cli --global
pnpm install turbo --global
pnpm install @ionic/cli --global

echo "Global NPM Packages Installed:"
pnpm list --global