{
  description = "Vladimir's Home Manager Configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nur.url = "github:nix-community/NUR";
    nur.inputs.nixpkgs.follows = "nixpkgs";
    nix-bin.url = "github:withoutboat/nix-bin";
    nix-bin.inputs.nixpkgs.follows = "nixpkgs";
    nix-hyprland.url = "github:withoutboat/nix-hyprland";
    nix-hyprland.inputs.nixpkgs.follows = "nixpkgs";
    nix-ks3-infra.url = "github:withoutboat/nix-ks3-infra";
    nix-ks3-infra.inputs.nixpkgs.follows = "nixpkgs";
    nix-neovim.url = "github:withoutboat/nix-neovim";
    nix-neovim.inputs.nixpkgs.follows = "nixpkgs";
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      self,
      home-manager,
      nur,
      nix-bin,
      nix-hyprland,
      nix-ks3-infra,
      nix-neovim,
      sops-nix,
      ...
    }:
    let
      vialDaemonModule = import ./modules/vial-daemon.nix { inherit nix-bin; };
      projectsModule = import ./modules/projects.nix { inherit nix-bin; };
      homeNixpkgsModule = { ... }: {
        nixpkgs = {
          overlays = [ nur.overlays.default ];

          # Home Manager owns an independent package set, so allow
          # proprietary applications there without changing NixOS policy.
          config.allowUnfree = true;
        };
      };
    in
    {
      nixosModules.home-manager = {
        imports = [ home-manager.nixosModules.home-manager ];
        home-manager.useGlobalPkgs = false;
      };

      homeModules.default = import ./modules/default.nix {
        nixOs = import ./modules/nix-os.nix {
          inherit
            homeNixpkgsModule
            sops-nix
            nix-hyprland
            nix-ks3-infra
            nix-neovim
            projectsModule
            vialDaemonModule
            ;
        };
      };
    };
}
