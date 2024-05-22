#!/usr/bin/env zsh
curl https://sh.rustup.rs -sSf | sh -s -- --no-modify-path -y

rustup completions zsh > ~/.zfunc/_rustup
rustup component add rustfmt