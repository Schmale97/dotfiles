# Generates "Reference/Setup cheat sheet.md" in the Obsidian vault from the
# configs themselves (scripts/cheatsheet.py), so it always matches the setup.
# Only the server writes it; other Macs get it through notes sync, so two
# Macs never fight over the file.
{
  config,
  lib,
  pkgs,
  settings,
  ...
}:
let
  notesDir = "${config.home.homeDirectory}/${settings.notes.dir}";

  data = pkgs.writeText "cheatsheet-data.json" (
    builtins.toJSON {
      host = settings.hostname;
      aliases = config.home.shellAliases // config.programs.zsh.shellAliases;

      # Things that aren't aliases or key mappings, so can't be read from config.
      commands = [
        {
          name = "rebuild";
          desc = "Apply changes to the dotfiles repo (on each Mac)";
        }
        {
          name = "nix flake update --flake ~/.dotfiles && rebuild";
          desc = "Update every pinned package";
        }
        {
          name = "sudo darwin-rebuild --rollback";
          desc = "Go back to the previous system";
        }
        {
          name = "notes-sync";
          desc = "Sync notes now (otherwise every 5 minutes)";
        }
        {
          name = "z <part of a path>";
          desc = "Jump to a folder you've visited (zoxide)";
        }
        {
          name = "lazygit";
          desc = "Git in a full-screen terminal UI";
        }
        {
          name = "ssh mac-mini";
          desc = "Connect to the mini from the laptop";
        }
        {
          name = "~/.dotfiles/scripts/xcode.sh";
          desc = "Install/select the Xcode in .xcode-version";
        }
        {
          name = "~/.dotfiles/scripts/android.sh";
          desc = "Install the Android SDK and emulator";
        }
        {
          name = "emulator -avd pixel-api37";
          desc = "Start the Android emulator";
        }
        {
          name = "ni / ni <pkg> / nr <script> / nlx <pkg> / nun <pkg>";
          desc = "Install / add / run / one-off run / remove, with the project's own package manager";
        }
        {
          name = "uv init / uv add <pkg> / uv run <cmd>";
          desc = "Python project, dependency, run in its environment";
        }
        {
          name = "fvm use <version>";
          desc = "Pin a Flutter version for this project";
        }
        {
          name = "mise use node@<version>";
          desc = "Pin Node (or Java, Terraform...) for this project";
        }
      ];

      shellKeys = [
        [
          "Tab"
          "Fuzzy-searchable completions (fzf-tab + carapace)"
        ]
        [
          "Ctrl+R"
          "Search history from every Mac (atuin)"
        ]
        [
          "Up / Down"
          "History starting with what you've typed"
        ]
        [
          "Ctrl+T"
          "Find a file and insert its path (fzf)"
        ]
        [
          "Alt+C"
          "Find a folder and cd into it (fzf)"
        ]
        [
          "→ (right arrow)"
          "Accept the grey autosuggestion"
        ]
      ];

      lazygit = [
        [
          "Space"
          "Stage / unstage the selected file or line"
        ]
        [
          "Enter"
          "Open a file to stage individual lines"
        ]
        [
          "c"
          "Commit"
        ]
        [
          "P / p"
          "Push / pull"
        ]
        [
          "1–5"
          "Jump to a panel: status, files, branches, commits, stash"
        ]
        [
          "s / S"
          "Squash into the commit below / squash all fixups"
        ]
        [
          "r"
          "Reword commit message"
        ]
        [
          "e"
          "Edit (interactive rebase from this commit)"
        ]
        [
          "z"
          "Undo"
        ]
        [
          "?"
          "All keys for the current panel"
        ]
      ];
    }
  );

  sheet =
    pkgs.runCommand "setup-cheat-sheet.md"
      {
        nativeBuildInputs = [ pkgs.python3 ];
      }
      ''
        python3 ${../../scripts/cheatsheet.py} \
          --data ${data} \
          --nvim ${../../config/nvim/init.lua} \
          --aerospace ${../../config/aerospace/aerospace.toml} \
          --rex ${../../config/rex/init.lua} > $out
      '';
in
lib.mkIf (settings.role == "server") {
  # Copied rather than symlinked, so the note syncs like any other file.
  home.activation.cheatSheet = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -d "${notesDir}/.git" ]; then
      run mkdir -p "${notesDir}/Reference"
      run install -m 644 ${sheet} "${notesDir}/Reference/Setup cheat sheet.md"
    fi
  '';
}
