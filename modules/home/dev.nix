# Language runtimes and general dev tools.
{ pkgs, ... }:
{
  # mise replaces nvm, openjdk/openjdk@11 and global npm installs. Pin versions
  # here; projects can override them with their own mise.toml or .nvmrc.
  programs.mise = {
    enable = true;
    globalConfig = {
      tools = {
        node = "lts";
        pnpm = "latest";
        java = "temurin-21";
        gradle = "latest";
        "npm:firebase-tools" = "latest";
      };
      settings.idiomatic_version_file_enable_tools = [ "node" ]; # read .nvmrc
    };
  };

  home.packages = with pkgs; [
    rustup # run `rustup default stable` once
    terraform
    httpie
    jq
    ripgrep
    fd
    aria2 # makes xcodes download Xcode much faster
  ];
}
