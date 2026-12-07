{ lib, ... }:

lib.mkMerge [
  {
    programs.ghostty = {
      enable = lib.mkDefault true;
      settings = {
        background-opacity = lib.mkDefault 0.8;
        working-directory = lib.mkDefault "~/nix";
      };
    };
  }
]
