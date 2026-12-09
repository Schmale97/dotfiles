{ lib, settings, ... }:
{
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = settings.fullName;
        email = settings.email;
      };
      core.editor = "nvim";
      init.defaultBranch = "main";
      merge.conflictstyle = "zdiff3";
      pull.rebase = false;
      push.autoSetupRemote = true;
    };

    # Replaces the old interactive work-email prompt: set `work` in settings.nix.
    includes = lib.optional (settings.work != null) {
      condition = "gitdir:${settings.work.dir}";
      contents.user.email = settings.work.email;
    };

    ignores = [ ".DS_Store" ];
  };

  # Syntax-highlighted diffs with line numbers in git diff/log/show.
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true; # n/N jump between files
      line-numbers = true;
    };
  };

  programs.gh.enable = true;
  programs.lazygit.enable = true;
}
