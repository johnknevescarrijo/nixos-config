{
  description = "NixOS + Niri + Noctalia + Stylix + Distrobox";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    umbriel = {
      url = "github:noctalia-dev/umbriel";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ai-memory.url = "github:akitaonrails/ai-memory";
  };

  outputs = { self, nixpkgs, home-manager, noctalia, umbriel, nixvim, stylix, ai-memory, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit umbriel;
        };

        modules = [
          ./configuration.nix
          stylix.nixosModules.stylix
          ai-memory.nixosModules.default

          home-manager.nixosModules.home-manager

          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";

            home-manager.sharedModules = [
              nixvim.homeModules.nixvim
            ];

            home-manager.extraSpecialArgs = {
              inherit noctalia umbriel;
            };

            home-manager.users.john = import ./home.nix;

            virtualisation.podman = {
              enable = true;
              dockerCompat = false;
            };

            environment.systemPackages = [
              pkgs.distrobox
            ];
          }
        ];
      };
    };
}
