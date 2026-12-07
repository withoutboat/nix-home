# nix-home

`nix-home` exports a single Home Manager entry point:

- `homeModules.default` — the default NixOS Home Manager configuration

The flake keeps the public interface intentionally small. Platform-specific composition lives in `modules/nix-os.nix`, while `modules/default.nix` is the entry point imported by the flake. The NixOS module composes the user configuration and required integrations, including `nix-hyprland`, `nix-ks3-infra`, and `nix-neovim`.

A future `modules/macos.nix` can compose the appropriate modules and sources for macOS without changing the flake's public interface.

Desktop theme definitions, Stylix configuration, wallpapers, and theme switching are owned by `withoutboat/nix-hyprland`. The NixOS module imports `nix-hyprland.homeManagerModules.default`; this repository does not reimplement those features.

This repository is intended for reusable Home Manager configuration only. Machine-specific system networking and VPN setup should live in `withoutboat/nix-core`.

## Usage

```nix
{
  imports = [
    inputs.nix-home.homeModules.default
  ];
}
```

## Project Management

The project manager declaratively ensures project directories exist in `$HOME/` and clones work/personal repositories on Home Manager activation. Projects and their repositories are declared in the encrypted `secrets/projects.yml` file, which is decrypted by `sops-nix`.
