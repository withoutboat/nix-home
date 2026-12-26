{ homeNixpkgsModule, sops-nix, nix-hyprland, nix-ks3-infra, nix-neovim, projectsModule, vialDaemonModule, nix-bin }:
{ pkgs, username, ... }:
{
  imports = [
    homeNixpkgsModule
    sops-nix.homeManagerModules.sops
    nix-hyprland.homeManagerModules.default
    nix-ks3-infra.homeManagerModules.default
    nix-neovim.homeManagerModules.default
    ./config.nix
    ./firefox.nix
    ./apps.nix
    ./proxy.nix
    ./yubikey.nix
    ./ks3.nix
    ./neovim.nix
    ./projects.nix
    projectsModule
    ./shell.nix
    ./sops.nix
    ./ssh.nix
    ./zellij
    ./ghostty.nix
    ./go.nix
    ./rust.nix
    ./git.nix
    ./nodejs.nix
    vialDaemonModule
  ];

  home.packages = [
    nix-bin.packages.${pkgs.system}.scripts
  ];

  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "26.11";
  programs.home-manager.enable = true;
}
