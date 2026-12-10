# dotfiles

My Mac setup as code: [nix-darwin](https://github.com/nix-darwin/nix-darwin) for the system,
[home-manager](https://github.com/nix-community/home-manager) for my user, and Homebrew (driven by
nix-darwin) for GUI apps. Built for an Apple Silicon Mac mini used for development with
Neovim + Rex, plus a MacBook I work from. The mini covers backends (Rust, Node, Python), apps
(native iOS and Android, Flutter, Capacitor), web (Astro) and deploying with Terraform, gcloud,
Supabase and Vercel.

## My machines

Each Mac is an entry in `hosts` in `settings.nix` with a role:

| | Server (`mac-mini`) | Client (`macbook`, placeholder name) |
|---|---|---|
| Shell, git, Neovim, Rex, Tailscale, apps | ✓ | ✓ |
| AeroSpace, firewall, Claude Code + Antigravity with global rules | ✓ | ✓ |
| Obsidian notes in `~/Notes`, synced through git | ✓ | ✓ |
| Languages and SDKs (see [Languages](#languages-and-where-versions-come-from)), Xcode, Android Studio, OrbStack, cloud CLIs | ✓ | |
| SSH server, never sleeps | ✓ | |
| `ssh mac-mini` set up | | ✓ |

The development happens on the server; the laptop connects to it:

- **Terminal work**: Rex on the laptop attaches to sessions on the mini (or `ssh mac-mini`), so
  Neovim, builds and agents keep running when the laptop closes.
- **Simulator, Xcode's UI, Instruments**: these can't be shown over SSH. Use Screen Sharing
  (Finder → Go → Connect to Server → `vnc://mac-mini`), which works over Tailscale.
- **Physical iPhones**: plug them into the mini, or use wireless debugging on the same network.

To add another Mac, add an entry to `hosts` and run the bootstrap with its name.

## Setting up a new Mac

1. Sign in to your Apple ID and run Software Update.
2. Run:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/Schmale97/dotfiles/master/bootstrap.sh | bash -s -- mac-mini
   ```

   Use the name of the host you're setting up (`mac-mini` or `macbook`). The first run clones the
   repo to `~/.dotfiles`. If the user name in `settings.nix` doesn't match, it stops and asks you
   to edit it; do that and run `~/.dotfiles/bootstrap.sh <host>` again. It then installs Xcode's
   command line tools, Homebrew and Nix, applies the config, renames the Mac to match, and sets
   up an SSH key for GitHub.

3. Work through the manual checklist below.

## Day to day

| Task | Command |
|---|---|
| Apply changes after editing (on each Mac) | `rebuild` |
| Update everything (nixpkgs, home-manager, nix-darwin) | `nix flake update --flake ~/.dotfiles && rebuild` |
| Roll back to the previous generation | `sudo darwin-rebuild --rollback` |
| Add a GUI app | add it to `casks` in `modules/darwin/homebrew.nix`, then `rebuild` |
| Add a CLI tool | `home.packages` in `modules/home/shell.nix` (every Mac) or `dev.nix` (server only), then `rebuild` |
| Change a runtime version | edit `programs.mise.globalConfig` in `modules/home/dev.nix` |
| Change your rules for AI agents | edit `config/agents/global.md`, then `rebuild` |
| Sync notes now (otherwise every 5 minutes) | `notes-sync` |
| Change window manager keys | edit `config/aerospace/aerospace.toml` (reloads by itself) |
| Find a package or option | [search.nixos.org](https://search.nixos.org/packages), [nix-darwin options](https://nix-darwin.github.io/nix-darwin/manual/), [home-manager options](https://home-manager-options.extranix.com/) |

### Where does a new tool go?

| It's... | Put it in | Why |
|---|---|---|
| A language whose ecosystem has its own version manager (Rust, Swift/Xcode, Python, Flutter, Go) | That manager: rustup, xcodes, uv, FVM, `go.mod` | It already pins versions and does more than switch them; wrapping it adds conflicts |
| Another runtime (Node, Java, Terraform...) or a global npm CLI | mise, in `modules/home/dev.nix` | No standard manager, so mise replaces the nvm/sdkman/tfenv patchwork |
| A GUI app | `casks` in `modules/darwin/homebrew.nix` | Homebrew has far more Mac apps than Nix |
| An iOS command-line tool | `brews` in `modules/darwin/ios.nix` (server only) | Homebrew tracks Apple's toolchain better |
| Any other CLI tool | `home.packages`, or a `programs.<name>` module | Pinned by `flake.lock`, rolls back cleanly |
| A macOS setting | `modules/darwin/macos-defaults.nix` | No more `defaults write` scripts |
| Config you tweak often (Neovim, Rex, AeroSpace) | `config/`, symlinked | Edit without rebuilding |
| A preference for every AI agent | `config/agents/global.md` | Loaded by Claude Code and Antigravity in every project |
| Something macOS won't let you script | The manual checklist below | Sign-ins and permissions need a human |

AI agents get the same rules, plus how to check changes, in [AGENTS.md](./AGENTS.md).

Nix only sees files that git tracks, so `git add` any **new** file before running `rebuild`.

Commit `flake.lock` and `config/nvim/lazy-lock.json`: together they pin every version.

## Layout

```
flake.nix                    entry point; pins nixpkgs, nix-darwin, home-manager
settings.nix                 name, email, SSH keys, and the hosts with their roles
bootstrap.sh                 fresh-Mac setup
modules/darwin/              system: macOS defaults, firewall, Homebrew apps, AeroSpace, Touch ID sudo
  ios.nix, remote-access.nix   server only: iOS tools, SSH server, power settings
modules/home/                user: zsh, starship, git, SSH, Neovim, Rex, AeroSpace, agent rules
  dev.nix                      server only: mise runtimes, Rust, Terraform
config/nvim/init.lua         Neovim (lazy.nvim): LSP, completion, tree-sitter, xcodebuild.nvim
config/rex/init.lua          Rex key bindings
config/aerospace/            AeroSpace window manager (keys listed at the top)
config/agents/global.md      your rules for every AI agent, in every project
  modules/home/notes.nix     Obsidian vault sync (notes-init, notes-sync, background job)
config/starship.toml         prompt, including the Firebase project module
scripts/xcode.sh             installs and selects the Xcode in .xcode-version
AGENTS.md, CLAUDE.md         rules and checks for AI coding agents
```

`config/nvim`, `config/rex/init.lua` and `config/aerospace` are symlinked straight to this repo,
so edits apply without a rebuild. Restart Neovim, run `rex config check && rex config reload`,
or just save (AeroSpace reloads itself). `config/agents/global.md` is copied into
`~/.claude/CLAUDE.md` and `~/.gemini/GEMINI.md`, so `rebuild` after editing it.

## Manual checklist

These can't be fully automated on macOS. Server-only items are marked (server).

- [ ] **App Store**: sign in, then `rebuild` (needed for anything in `masApps`).
- [ ] **Xcode** (server): run `scripts/xcode.sh`. It asks for your Apple ID the first time. Once you know
      which version you want, replace `latest` in `.xcode-version` with it (e.g. `27.1`).
- [ ] **Xcode accounts** (server): Xcode → Settings → Accounts → add your Apple ID. For signing
      certificates, use `fastlane match` if you have a match repo, otherwise let Xcode manage them.
- [ ] **Devices** (server): plug in each iPhone/iPad, trust the Mac, and turn on Developer Mode.
- [ ] **Android** (server): run `scripts/android.sh` (accept Google's licences when asked), open
      Android Studio once to finish its setup, then check everything with `flutter doctor`.
- [ ] **Clouds** (server): `gcloud auth login` and `gcloud auth application-default login`,
      `supabase login`, `vercel login`, `firebase login`.
- [ ] **Tailscale**: open it and sign in with the same account on every Mac. Pair Rex's iOS
      app by scanning its QR code.
- [ ] **AeroSpace**: open it once and grant Accessibility access, then log out and back in
      (needed for the single-Space setting). Keys are listed at the top of its config.
- [ ] **Agents**: run `claude` and `agy` once each to sign in.
- [ ] **Theme** (Catppuccin Frappé, for the apps that can't be set from config):
      - Rex: choose Catppuccin Frappé in Rex's theme settings.
      - Obsidian: Settings → Appearance → Themes → Manage → install **Catppuccin**; then
        install the **Style Settings** plugin and pick Frappé under Catppuccin. Both live in the
        vault's `.obsidian` folder, so this syncs to your other Macs.
      - Android Studio (server): Settings → Plugins → Marketplace → **Catppuccin Theme**, then
        Settings → Appearance → Theme → Catppuccin Frappé.
- [ ] **Shell history sync**: `atuin register` on the first Mac, `atuin login` on the others.
- [ ] **Screen Sharing** (server): System Settings → General → Sharing → Screen Sharing.
- [ ] **Permissions**: grant what Rex, OrbStack and others ask for (Accessibility, Full Disk
      Access...). macOS won't let these be scripted.
- [ ] **SSH from the laptop**: the bootstrap prints the laptop's public key at the end. Add it
      to `authorizedKeys` in `settings.nix`, push, then `git pull && rebuild` on the mini.
- [ ] **FileVault**: System Settings → Privacy & Security → FileVault.
- [ ] **Neovim**: open `nvim` once so lazy.nvim installs plugins, then run `:checkhealth` and
      `:checkhealth xcodebuild`. In each Xcode project, run `:XcodebuildSetup` once.

## Languages and where versions come from

Global versions are only defaults. Each project pins its own in the file shown, and the tool
switches automatically when you `cd` in.

| Stack | Managed by | Project pins it in |
|---|---|---|
| Rust | rustup | `rust-toolchain.toml` |
| Node, pnpm | mise | `.nvmrc` / `.node-version`, `packageManager` in package.json, or `mise.toml` |
| Python | uv (`uv python install`, `uv add`, `uv run`) | `.python-version`, `pyproject.toml` + `uv.lock` |
| Flutter / Dart | FVM (`fvm use 3.x`) | `.fvmrc` |
| Swift / iOS | xcodes (`scripts/xcode.sh`) | `.xcode-version` |
| Android SDK | `scripts/android.sh` (sdkmanager) | Gradle downloads each project's build tools |
| Java (Gradle/Android) | mise | `mise.toml` |
| Terraform | mise | `.terraform-version` |
| Capacitor, Astro, Vercel/Firebase CLIs | Node via mise | `package.json` |

In JS projects, use `ni` (install), `ni <pkg>` (add), `nr <script>` (run) and `nlx` (one-off)
instead of choosing npm, pnpm, yarn or bun: they pick whichever the project's lockfile uses.
To enforce one for everyone working on a project, add
`"preinstall": "npx only-allow pnpm"` to its `package.json`.

Cloud CLIs: `gcloud` (with the GKE auth plugin), `supabase` (its local stack runs on
OrbStack), `vercel`, `firebase`. Each signs in once per Mac and keeps its token outside this repo.

**Android phone**: turn on Developer options → USB debugging, plug it into the mini and accept
the prompt; `adb devices` should list it. For wireless debugging (same Wi-Fi as the mini),
use Developer options → Wireless debugging → Pair, then `adb pair <ip:port>` and `adb connect`.
Flutter and Android Studio then show it as a device.

**Shell**: Tab opens a fuzzy menu (fzf-tab, with carapace's completions), Ctrl+R searches
history synced across your Macs (atuin), Ctrl+T finds files, and `git diff` uses delta.

## Theme

Everything uses **Catppuccin Frappé**, set in one place: `modules/home/theme.nix` (change
`flavor` to latte, macchiato or mocha, or the `accent`, and rebuild). It covers the prompt,
bat, delta, eza, fzf and the Tab menu, lazygit, atuin, zsh syntax highlighting, Neovim
(`config/nvim/init.lua`, plus its plugins), Xcode, and macOS dark mode.

Three apps keep their themes in their own settings, so set them once by hand (see the checklist):
Rex, Obsidian and Android Studio.

## Notes

Obsidian notes live in `~/Notes`, a clone of the private `Schmale97/notes` repo, instead of
paying for Obsidian Sync. The bootstrap runs `notes-init`, which clones the repo (or creates it
on GitHub the first time). Then open the folder in Obsidian with **Open folder as vault**.

A background job on every Mac runs `notes-sync` every 5 minutes: it commits local changes,
pulls the other Macs' changes and pushes. If two Macs edit the same note between syncs, both
sets of lines are kept (git's union merge, set in the vault's `.gitattributes`), so you may need
to tidy the note up, but nothing is lost. If a sync can't finish, you get a macOS notification
and the job waits until you run `notes-sync` in a terminal and sort it out. Logs:
`~/Library/Logs/notes-sync.log`.

In Neovim (including over SSH on the mini): `<space>nt` today's note, `<space>nn` new note,
`<space>nf` find a note, `<space>ns` search, `<space>nb` backlinks.

**Cheat sheet**: every `rebuild` on the mini regenerates `Reference/Setup cheat sheet.md` in
the vault from the configs themselves: commands, shell keys, aliases, Neovim mappings,
AeroSpace and Rex bindings, and lazygit's main keys (`scripts/cheatsheet.py`,
`modules/home/cheatsheet.nix`). Don't edit it (it's overwritten); keep your own notes
elsewhere and link to `[[Setup cheat sheet]]`.

Obsidian's own settings and plugins live in the vault's `.obsidian` folder, so they sync too.
This doesn't cover the iPhone: Obsidian on iOS can't use this git sync.

## Remote access

**GitHub**: `bootstrap.sh` creates an ed25519 key on each Mac (with a passphrase, stored in the
macOS keychain), signs in with `gh` and uploads the key. Private keys never go in this repo;
every machine gets its own, so you can revoke one without touching the others.

**SSH into the mini**: Remote Login is on, limited to your user. Once `authorizedKeys` in
`settings.nix` has a key, password logins are switched off, and only holders of a listed key
can get in. Until then, passwords still work, so add your laptop's key early.

Once the laptop is bootstrapped (as a client) and its key is in `authorizedKeys`:

```bash
ssh mac-mini    # user and key come from the generated ~/.ssh/config
```

The name resolves over Tailscale (MagicDNS), so it works at home and away. If you set up a
laptop by hand instead, `cat ~/.ssh/id_ed25519.pub` gives you the key to add.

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
