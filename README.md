# dotfiles

My Mac setup as code: [nix-darwin](https://github.com/nix-darwin/nix-darwin) for the system,
[home-manager](https://github.com/nix-community/home-manager) for my user, and Homebrew (driven by
nix-darwin) for GUI apps. Built for an Apple Silicon Mac mini used for iOS development with
Neovim + Rex.

## Setting up a new Mac

1. Sign in to your Apple ID and run Software Update.
2. Run:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/Schmale97/dotfiles/master/bootstrap.sh | bash
   ```

   The first run clones the repo to `~/.dotfiles`. If your macOS user name isn't `callum`, it
   stops and asks you to edit `settings.nix`; do that and run `~/.dotfiles/bootstrap.sh` again.
   It then installs Xcode's command line tools, Homebrew and Nix, and applies the config.

3. Work through the manual checklist below.

## Day to day

| Task | Command |
|---|---|
| Apply changes after editing | `rebuild` |
| Update everything (nixpkgs, home-manager, nix-darwin) | `nix flake update --flake ~/.dotfiles && rebuild` |
| Roll back to the previous generation | `sudo darwin-rebuild --rollback` |
| Add a GUI app | add it to `casks` in `modules/darwin/homebrew.nix`, then `rebuild` |
| Add a CLI tool | add it to `home.packages` in `modules/home/dev.nix`, then `rebuild` |
| Change a runtime version | edit `programs.mise.globalConfig` in `modules/home/dev.nix` |
| Find a package or option | [search.nixos.org](https://search.nixos.org/packages), [nix-darwin options](https://nix-darwin.github.io/nix-darwin/manual/), [home-manager options](https://home-manager-options.extranix.com/) |

### Where does a new tool go?

| It's... | Put it in | Why |
|---|---|---|
| A language with an official version manager (Rust, Swift/Xcode, Go) | That manager: `rustup` + `rust-toolchain.toml`, `xcodes` + `.xcode-version`, `go.mod` | The official tool already pins versions; wrapping it adds conflicts |
| Another language runtime (Node, Java, Python...) or a global npm CLI | mise, in `modules/home/dev.nix` | No official manager, so mise replaces the nvm/pyenv/sdkman patchwork |
| A GUI app | `casks` in `modules/darwin/homebrew.nix` | Homebrew has far more Mac apps than Nix |
| An iOS command-line tool | `brews` in `modules/darwin/homebrew.nix` | Homebrew tracks Apple's toolchain better |
| Any other CLI tool | `home.packages`, or a `programs.<name>` module | Pinned by `flake.lock`, rolls back cleanly |
| A macOS setting | `modules/darwin/macos-defaults.nix` | No more `defaults write` scripts |
| Config you tweak often (Neovim, Rex) | `config/`, symlinked | Edit without rebuilding |
| Something macOS won't let you script | The manual checklist below | Sign-ins and permissions need a human |

AI agents get the same rules, plus how to check changes, in [AGENTS.md](./AGENTS.md).

Nix only sees files that git tracks, so `git add` any **new** file before running `rebuild`.

Commit `flake.lock` and `config/nvim/lazy-lock.json`: together they pin every version.

## Layout

```
flake.nix                    entry point; pins nixpkgs, nix-darwin, home-manager
settings.nix                 user, hostname, email, optional work git identity
bootstrap.sh                 fresh-Mac setup
modules/darwin/              system: macOS defaults, Homebrew apps, SSH, power, Touch ID sudo
modules/home/                user: zsh, starship, git, mise runtimes, Neovim, Rex
config/nvim/init.lua         Neovim (lazy.nvim): LSP, completion, tree-sitter, xcodebuild.nvim
config/rex/init.lua          Rex key bindings
config/starship.toml         prompt, including the Firebase project module
scripts/xcode.sh             installs and selects the Xcode in .xcode-version
AGENTS.md, CLAUDE.md         rules and checks for AI coding agents
```

`config/nvim` and `config/rex/init.lua` are symlinked straight to this repo, so edits apply
without a rebuild. Restart Neovim, or run `rex config check && rex config reload`.

## Manual checklist

These can't be fully automated on macOS:

- [ ] **App Store**: sign in, then `rebuild` (needed for anything in `masApps`).
- [ ] **Xcode**: run `scripts/xcode.sh`. It asks for your Apple ID the first time. Once you know
      which version you want, replace `latest` in `.xcode-version` with it (e.g. `27.1`).
- [ ] **Xcode accounts**: Xcode → Settings → Accounts → add your Apple ID. For signing
      certificates, use `fastlane match` if you have a match repo, otherwise let Xcode manage them.
- [ ] **Devices**: plug in each iPhone/iPad, trust the Mac, and turn on Developer Mode.
- [ ] **Tailscale**: open it and sign in. Then pair Rex's iOS app by scanning its QR code.
- [ ] **Permissions**: grant what Rex, OrbStack and others ask for (Accessibility, Full Disk
      Access...). macOS won't let these be scripted.
- [ ] **SSH from your laptop**: add the laptop's public key to `authorizedKeys` in
      `settings.nix` and `rebuild` (see [Remote access](#remote-access)).
- [ ] **FileVault**: System Settings → Privacy & Security → FileVault.
- [ ] **Neovim**: open `nvim` once so lazy.nvim installs plugins, then run `:checkhealth` and
      `:checkhealth xcodebuild`. In each Xcode project, run `:XcodebuildSetup` once.

## Remote access

**GitHub**: `bootstrap.sh` creates an ed25519 key on each Mac (with a passphrase, stored in the
macOS keychain), signs in with `gh` and uploads the key. Private keys never go in this repo;
every machine gets its own, so you can revoke one without touching the others.

**SSH into the mini**: Remote Login is on, limited to your user. Once `authorizedKeys` in
`settings.nix` has a key, password logins are switched off, and only holders of a listed key
can get in. Until then, passwords still work, so add your laptop's key early.

On the laptop:

```bash
ssh-keygen -t ed25519            # if it has no key yet
cat ~/.ssh/id_ed25519.pub        # paste into authorizedKeys, then rebuild on the mini
ssh callum@mac-mini              # over Tailscale (MagicDNS name) or the local network
```

Check the settings sshd actually uses with `sudo sshd -T | grep -iE 'passwordauth|kbdinteractive|permitroot'`.

**Keep SSH off the public internet.** Don't forward port 22 on your router; reach the mini
from outside your home over Tailscale instead. Then SSH is only reachable from your own devices,
and the traffic is encrypted twice (WireGuard, then SSH).

## Migrating from the old dotbot setup

The previous version (dotbot + Brewfile + antidote) is in the git history. What moved where:

| Old | New |
|---|---|
| `install`, `install.conf.yaml` (dotbot) | `bootstrap.sh` + home-manager |
| `Brewfile` | Nix packages + `modules/darwin/homebrew.nix` |
| antidote + `zsh_plugins.txt` | `programs.zsh` autosuggestion / syntaxHighlighting / historySubstringSearch |
| `symlinks/zshrc`, `zshenv` | `modules/home/shell.nix` |
| `symlinks/gitconfig` + work-email prompt | `modules/home/git.nix` + `work` in `settings.nix` |
| nvm, openjdk, global npm packages | mise in `modules/home/dev.nix` |
| `exa` | `eza` |
| `trash-cli` from npm | macOS's built-in `trash` |
| Alacritty + tmux | Rex |
| Docker CLI | OrbStack |

## License

[MIT](./LICENSE.md)
