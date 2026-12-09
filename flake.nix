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
  };

  outputs =
    {
      self,
      nix-darwin,
      home-manager,
      ...
    }:
    let
      settings = import ./settings.nix;
    in
    {
      darwinConfigurations.${settings.hostname} = nix-darwin.lib.darwinSystem {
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
              extraSpecialArgs = { inherit settings; };
              users.${settings.user} = import ./modules/home;
            };
          }
        ];
      };
    };
}
