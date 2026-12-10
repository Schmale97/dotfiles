{
  description = "Callum's Mac setup: nix-darwin + home-manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Catppuccin themes for the CLI tools (modules/home/theme.nix)
    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Theme files used directly, pinned by flake.lock
    catppuccin-xcode = {
      url = "github:catppuccin/xcode";
      flake = false;
    };
    catppuccin-starship = {
      url = "github:catppuccin/starship";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-darwin,
      home-manager,
      catppuccin,
      catppuccin-xcode,
      catppuccin-starship,
      ...
    }:
    let
      shared = import ./settings.nix;

      # What every module sees as `settings`: the shared values plus this
      # host's user, role, hostname and repo path. `hosts` stays available so
      # a client can find the server.
      settingsFor =
        hostname: host:
        shared
        // host
        // {
          inherit hostname;
          dotfiles = "/Users/${host.user}/.dotfiles";
        };

      mkHost =
        hostname: host:
        let
          settings = settingsFor hostname host;
        in
        nix-darwin.lib.darwinSystem {
          specialArgs = { inherit self settings; };
          modules = [
            ./modules/darwin
            home-manager.darwinModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                # If a file home-manager wants to manage already exists, move it
                # aside as <file>.before-nix instead of failing.
                backupFileExtension = "before-nix";
                extraSpecialArgs = {
                  inherit settings catppuccin-xcode catppuccin-starship;
                };
                sharedModules = [ catppuccin.homeModules.catppuccin ];
                users.${settings.user} = import ./modules/home;
              };
            }
          ];
        };
    in
    {
      darwinConfigurations = nixpkgs.lib.mapAttrs mkHost shared.hosts;
    };
}
