# AGENTS.md

Guidance for AI coding agents working in this repo. Humans: see README.md.

## What this repo is

The declarative setup for an Apple Silicon Mac mini (aarch64-darwin) used for iOS development
with Neovim + Rex. nix-darwin configures the system, home-manager configures the user, and
nix-darwin drives Homebrew for GUI apps. `settings.nix` holds the per-machine values; nothing
else should hard-code the user name, hostname or paths.

Each Mac in `settings.hosts` has a role. The `server` (the Mac mini) does the development and
gets the iOS tooling, runtimes and SSH server; a `client` (the laptop) gets the shared shell,
editor and apps and SSHes into the server. Modules that only make sense on the server are
imported under `settings.role == "server"` (`modules/darwin/ios.nix`, `remote-access.nix`,
`modules/home/dev.nix`). Put anything new in the shared files only if a client needs it too.

## Where things go

Decide in this order and use the first match:

1. **The language or platform has an official version manager** → use it, don't wrap it.
   - Rust → `rustup` (from Nix) + the project's `rust-toolchain.toml`. Do not add `rust` to mise.
   - Xcode / Swift → `xcodes` + `.xcode-version` (see `scripts/xcode.sh`). Never install Xcode
     through `masApps`.
   - Python → uv (in `modules/home/dev.nix`) + `.python-version` / `uv.lock`. Not mise.
   - Flutter → FVM + `.fvmrc`. Not mise.
   - Android SDK packages → the pinned list in `scripts/android.sh`.
   - Go → the `go` / `toolchain` lines in `go.mod`.
2. **A runtime without a standard manager** (Node, pnpm, Java, Gradle, Terraform...)
   → mise, in `programs.mise.globalConfig` in `modules/home/dev.nix` (server only). Global npm CLIs use the
   `npm:<package>` backend there. Never `npm install -g`.
3. **A GUI app** → `homebrew.casks` in `modules/darwin/homebrew.nix`. Check the cask name exists.
4. **iOS/Swift command-line tools** (swiftlint, swiftformat, xcbeautify, xcodegen, fastlane,
   xcode-build-server) → `homebrew.brews` in `modules/darwin/ios.nix` (server only). Homebrew tracks Apple's toolchain more reliably
   than nixpkgs for these.
5. **Mac App Store-only apps** → `homebrew.masApps` (`"Name" = id;`).
6. **Any other CLI tool** → `home.packages` in the most relevant `modules/home/*.nix`.
   Prefer a home-manager `programs.<name>` module when one exists (it also writes the config).
7. **macOS settings** → `modules/darwin/macos-defaults.nix`, via `system.defaults` options;
   use `CustomUserPreferences` only when no option exists. Never add `defaults write` scripts.
8. **App config files**
   - Config Nix can generate → the home-manager module's settings.
   - Config edited often by hand (Neovim, Rex, AeroSpace) → a file under `config/`, linked with
     `config.lib.file.mkOutOfStoreSymlink "${settings.dotfiles}/config/..."` so it stays
     editable without a rebuild.
9. **Personal preferences for AI agents** (writing style, commit style, safety rules)
   → `config/agents/global.md`, which becomes `~/.claude/CLAUDE.md` and `~/.gemini/GEMINI.md`.
   Rules specific to this repo stay in this file.
10. **Colours** → Catppuccin, set once in `modules/home/theme.nix` (catppuccin/nix plus
   pinned theme inputs); Neovim's is in `config/nvim/init.lua`. Don't hard-code colours in
   individual tools. Avoid ports that read files during evaluation (import from derivation):
   use a pinned `flake = false` input instead, as for starship.
11. **Notes** → Obsidian vault in `~/Notes`, a separate private repo synced by
   `modules/home/notes.nix`. Never put notes content in this repo.
12. **Can't be automated** (sign-ins, privacy permissions, FileVault, device pairing)
   → the manual checklist in README.md. Don't try to script around macOS's security prompts.

## Checking a change

You may be running on Linux or on the Mac itself.

- Always: `git add -A` first. Flakes ignore untracked files.
- Evaluate **every host** (works on any OS), e.g. for `mac-mini` and `macbook`:
  `nix eval --raw .#darwinConfigurations.<host>.config.system.build.toplevel.drvPath`
- Inspect generated output, e.g.
  `nix eval --raw .#darwinConfigurations.<host>.config.homebrew.brewfile`
- Check for warnings (both should print `[]`):
  `nix eval --json .#darwinConfigurations.<host>.config.warnings` and
  `.#darwinConfigurations.<host>.config.home-manager.users.<user>.warnings`
- On the Mac only: `darwin-rebuild build --flake .#<host>` builds without applying.
- Shell scripts: `shellcheck bootstrap.sh scripts/*.sh`.
- Format Nix with `nixfmt`; Lua with `stylua`.

## Rules

- Don't run `darwin-rebuild switch`, `rebuild`, `brew` installs or `scripts/xcode.sh` unless the
  user asks: they change the live machine.
- Don't edit `system.stateVersion` or `home.stateVersion`.
- Don't run `nix flake update` unless asked; `flake.lock` pins every version deliberately.
- Never commit secrets, tokens, SSH keys or signing certificates. Machine-specific
  non-secret values belong in `settings.nix`.
- Use current option names (e.g. `programs.git.settings`, `programs.zsh.initContent`), not
  deprecated aliases; a warning in the eval output means something needs renaming.
- `bootstrap.sh` and `scripts/xcode.sh` must stay safe to run more than once.
- Keep comments short and explain *why* a choice was made, matching the existing files.
- When adding or moving something, update README.md if it changes how the user works.
- Give every new Neovim key mapping a `desc`: that's what puts it in the generated cheat sheet
  (`scripts/cheatsheet.py`). New commands or scripts the user runs by hand go in the
  `commands` list in `modules/home/cheatsheet.nix`.
