# Server only: languages, build tools and cloud CLIs. Global versions are
# defaults; each project pins its own (see "Where does a new tool go?" in the
# README for which file each language reads).
{ config, pkgs, ... }:
{
  # mise: languages without an official version manager, plus CLIs that ship on
  # npm. Projects override these with mise.toml or the idiomatic files below.
  programs.mise = {
    enable = true;
    globalConfig = {
      tools = {
        node = "lts";
        pnpm = "latest";
        java = "temurin-21"; # Gradle / Android builds
        gradle = "latest";
        terraform = "latest";
        "npm:firebase-tools" = "latest";
        "npm:vercel" = "latest";
      };
      # Also read .nvmrc/.node-version, package.json's packageManager field
      # (pnpm) and .terraform-version, so existing repos just work.
      settings.idiomatic_version_file_enable_tools = [
        "node"
        "pnpm"
        "terraform"
      ];
    };
  };

  home.packages = with pkgs; [
    # Rust: rustup + each project's rust-toolchain.toml
    rustup
    # Python: uv installs Python versions (.python-version) and manages venvs,
    # dependencies and CLI tools (`uv tool install`)
    uv
    # Flutter: FVM installs SDK versions; projects pin theirs in .fvmrc
    fvm
    # JS: ni/nr/nlx run whichever package manager the project's lockfile uses
    # (npm, pnpm, yarn or bun), searching upwards so monorepos work
    ni

    # Cloud
    (google-cloud-sdk.withExtraComponents [ google-cloud-sdk.components.gke-gcloud-auth-plugin ])
    supabase-cli # local stack runs on OrbStack's Docker
    tflint

    aria2 # makes xcodes download Xcode much faster
  ];

  # Android Studio's default SDK location, shared with scripts/android.sh.
  home.sessionVariables.ANDROID_HOME = "${config.home.homeDirectory}/Library/Android/sdk";

  home.sessionPath = [
    "${config.home.homeDirectory}/fvm/default/bin" # FVM's global Flutter
    "${config.home.homeDirectory}/.local/bin" # `uv tool install` puts CLIs here
    "${config.home.homeDirectory}/Library/Android/sdk/platform-tools" # adb
    "${config.home.homeDirectory}/Library/Android/sdk/emulator"
  ];
}
