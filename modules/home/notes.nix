# Obsidian notes synced through a private GitHub repo instead of paid Obsidian
# Sync. Every Mac commits and syncs its copy every few minutes in the background.
#
#   notes-init   clone the repo to ~/Notes (creating it on GitHub if needed)
#   notes-sync   sync now; also what the background job runs
{
  config,
  pkgs,
  settings,
  ...
}:
let
  notesDir = "${config.home.homeDirectory}/${settings.notes.dir}";
  # HTTPS rather than SSH: gh's credential helper (from programs.gh) signs in
  # without a passphrase prompt, which a background job can't answer.
  remote = "https://github.com/${settings.notes.repo}.git";

  notes-init = pkgs.writeShellApplication {
    name = "notes-init";
    runtimeInputs = with pkgs; [
      git
      gh
    ];
    text = ''
      notes="${notesDir}"
      if [[ -d "$notes/.git" ]]; then
        echo "Notes already set up in $notes"
        exit 0
      fi
      if [[ -d "$notes" && -n "$(ls -A "$notes")" ]]; then
        echo "$notes exists but isn't a git repo; move it aside and run notes-init again." >&2
        exit 1
      fi

      if ! gh repo view "${settings.notes.repo}" >/dev/null 2>&1; then
        echo "Creating private repo ${settings.notes.repo}"
        gh repo create "${settings.notes.repo}" --private --description "Obsidian notes"
        mkdir -p "$notes"
        cd "$notes"
        git init -q -b main
        # Obsidian's per-device window layout and trash shouldn't sync.
        printf '%s\n' .obsidian/workspace.json .obsidian/workspace-mobile.json .trash/ .DS_Store > .gitignore
        # If two Macs edit the same note between syncs, keep both sets of lines
        # instead of stopping on a merge conflict.
        printf '*.md merge=union\n' > .gitattributes
        printf '# Notes\n' > Welcome.md
        git add -A
        git commit -q -m "chore: start notes vault"
        git remote add origin "${remote}"
        git push -q -u origin main
      else
        git clone "${remote}" "$notes"
      fi
      echo "Notes ready in $notes. Open it in Obsidian with 'Open folder as vault'."
    '';
  };

  notes-sync = pkgs.writeShellApplication {
    name = "notes-sync";
    runtimeInputs = with pkgs; [
      git
      gh
      coreutils
    ];
    text = ''
      cd "${notesDir}" 2>/dev/null || exit 0 # not set up on this Mac yet
      [[ -d .git ]] || exit 0

      notify() { /usr/bin/osascript -e "display notification \"$1\" with title \"Notes sync\"" || true; }

      # Leave it alone while a previous conflict is waiting to be resolved.
      if [[ -d .git/rebase-merge || -d .git/rebase-apply || -f .git/MERGE_HEAD ]]; then
        notify "Waiting for a conflict in ~/${settings.notes.dir} to be resolved"
        exit 1
      fi

      git add -A
      if ! git diff --cached --quiet; then
        git commit -q -m "sync: ${settings.hostname} $(date '+%Y-%m-%d %H:%M')"
      fi

      if ! git pull -q --rebase; then
        git rebase --abort || true
        notify "Couldn't merge changes in ~/${settings.notes.dir}; run notes-sync in a terminal"
        exit 1
      fi
      git push -q
    '';
  };
in
{
  home.packages = [
    notes-init
    notes-sync
  ];

  home.sessionVariables.NOTES_DIR = notesDir; # read by the Neovim config

  launchd.agents.notes-sync = {
    enable = true;
    config = {
      ProgramArguments = [ "${notes-sync}/bin/notes-sync" ];
      StartInterval = 300; # every 5 minutes
      RunAtLoad = true;
      ProcessType = "Background";
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/notes-sync.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/notes-sync.log";
    };
  };
}
