# nix-home

`nix-home` exports:

- `homeModules.default` — default NixOS Home Manager configuration, composed in `modules/nix-os.nix` and including shared user configuration, `nix-hyprland`, `nix-ks3-infra`, and `nix-neovim`
- `homeModules.neovim` — standalone Neovim configuration powered by NixVim (`withoutboat/nix-neovim`) with default editor settings and `v` / `vim` aliases
- `homeModules.ks3` — standalone minimal K3s rootless service and Kubernetes tooling module (`programs.k3s-infra` / `services.k3s-infra`)
- `homeModules.projects` — project and repository manager automating work/personal workspace cloning based on `secrets/projects.yml`
- `homeModules.config` — user configuration options module (`lightTheme`, `darkTheme`)
- `homeModules.shell` — shell configuration with Zsh, Nushell, Starship prompt, Atuin unified shell history, and keyboard tooling (`vitaly`)
- `homeModules.sops` — SOPS secrets integration
- `homeModules.ssh` — SSH configuration
- `homeModules.zellij` — Zellij terminal workspace and session manager
- `homeModules.apps`, `homeModules.yubikey`, `homeModules.ghostty`, `homeModules.go`, `homeModules.rust`, `homeModules.nodejs`, and `homeModules.vial-daemon` — standalone application and tooling modules

The default export currently targets NixOS. Its platform-specific composition lives in `modules/nix-os.nix`; `modules/default.nix` is the single entry point exported by the flake. A future `modules/macos.nix` can compose the appropriate modules and sources for macOS without changing the export structure.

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

## Session Management (Zellij & Sessionizer)

The configuration provides a complete sessionization workflow replacing `tmux-sessionizer` and the legacy tmux setup. See the Zellij configuration in `modules/zellij` for keybindings, layouts, and sessionizer behavior.

## Project Management (`projects` module)

The `projects` module declaratively ensures project directories exist in `$HOME/` and clones work/personal repositories on Home Manager activation.

Projects and their repositories are declared in `secrets/projects.yml`:

```yaml
project_name:
  - git@wb:project_name.git
```

The encrypted file is decrypted by `sops-nix`; the module reads it from `config.sops.secrets."projects.yml".path`.
