# Global rules for AI coding agents, shared by Claude Code and Antigravity CLI.
# Both CLIs are installed as Homebrew casks (they update themselves), so the
# home-manager modules here only write config: package = null.
{ ... }:
let
  globalRules = ../../config/agents/global.md;
in
{
  programs.claude-code = {
    enable = true;
    package = null;
    context = globalRules; # ~/.claude/CLAUDE.md

    # Merged into ~/.claude/settings.json rather than replacing it, so Claude
    # Code can still save the permissions you grant it as you go.
    mutableSettings = true;
    settings.permissions.deny = [
      "Read(./.env)"
      "Read(./.env.*)"
      "Read(~/.ssh/**)"
    ];
  };

  programs.antigravity-cli = {
    enable = true;
    package = null;
    context.GEMINI = globalRules; # ~/.gemini/GEMINI.md
    mutableSettings = true;
  };
}
