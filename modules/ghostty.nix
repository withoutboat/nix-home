{ lib, ... }:

lib.mkMerge [
  {
    programs.ghostty = {
      enable = lib.mkDefault true;
      settings = {
        working-directory = lib.mkDefault "~/nix";
      };
    };
  }
]
