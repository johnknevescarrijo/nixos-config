---
name: nixos-system
description: >-
  Use this skill whenever the user wants to inspect, modify, theme, troubleshoot,
  or add packages, services, keybindings, or dotfiles on this NixOS + Umbriel +
  Niri + Noctalia + Stylix system (`~/nixos-config`).
---

# NixOS System Skill

This machine runs **NixOS (unstable flake)** with **Home Manager**, **Umbriel** (primary Wayland compositor), **Niri** (fallback), **Noctalia Shell & Greeter**, **Stylix (Tokyo Night)**, **Fish + Starship + Tmux + Kitty**, **Nixvim**, **Fuzzel**, **Ollama**, and **ai-memory**.

## Where Settings Live

- System packages, services, display manager, Stylix, `nh`, Docker: `~/nixos-config/configuration.nix`
- User programs, Fish aliases/functions, Git/SSH, Kitty, Fuzzel, Noctalia, Umbriel, MIME defaults: `~/nixos-config/home.nix`
- Umbriel keybindings, layout, blur, window/layer rules: `~/nixos-config/umbriel-config/config.toml`
- Niri fallback keybindings, layout, blur, window rules: `~/nixos-config/niri-config/config.kdl`
- Neovim (Nixvim) LSPs, formatters, DAP, plugins: `~/nixos-config/nixvim.nix`
- Local AI services: `~/nixos-config/ollama.nix`, `~/nixos-config/ai-memory.nix`
- Flake inputs & Podman/Distrobox: `~/nixos-config/flake.nix`

## Standard Workflow

1. **Edit declaratively** inside `~/nixos-config` (never edit symlinks under `~/.config/` directly).
2. **Stage new files** if any were created (`git -C ~/nixos-config add <files>`), because Nix flakes ignore untracked files.
3. **Validate before rebuild**:
   - If `umbriel-config/config.toml` changed:
     `umbriel config validate -c ~/nixos-config/umbriel-config/config.toml`
   - If `niri-config/config.kdl` changed:
     `niri validate -c ~/nixos-config/niri-config/config.kdl`
   - Always test the full evaluation & build without root first:
     `nix build ~/nixos-config#nixosConfigurations.nixos.config.system.build.toplevel --no-link`
4. **Apply** (requires user sudo or `nh`):
   - `nh os switch` (uses `NH_FLAKE=/home/john/nixos-config`)
   - or `sudo nixos-rebuild switch --flake ~/nixos-config#nixos`

## Common Customizations

- **Add/remove CLI or GUI apps**: `environment.systemPackages` in `configuration.nix` or `home.packages` in `home.nix`.
- **Add Niri keybindings**: Edit `binds { ... }` in `niri-config/config.kdl`. After `nh os switch`, Niri reloads `config.kdl` automatically.
- **Noctalia runtime control**: Use `noctalia msg <command>` (e.g., `nightlight-toggle`, `panel-toggle control-center`, `theme-mode-toggle`, `greeter-sync`).
- **Theme changes**: Global palette/fonts/cursors are managed by `stylix` in `configuration.nix` (`tokyo-night-dark.yaml`), while Noctalia uses `Tokyo-Night` in `home.nix`.
- **Terminal launchers (`Terminal=true` `.desktop` files)**: `fuzzel` uses `kitty -e` and `TERMINAL="kitty"`.
