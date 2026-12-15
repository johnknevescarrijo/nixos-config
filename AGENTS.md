# NixOS System Repository (`~/nixos-config`)

This repository declaratively manages the host `nixos` (`x86_64-linux`) using NixOS Flakes, Home Manager, Niri, Noctalia, Stylix, Nixvim, Distrobox, Ollama, and ai-memory.

## Layout

- `flake.nix`: Flake entrypoint (`nixpkgs` unstable, `home-manager`, `noctalia`, `nixvim`, `stylix`, `ai-memory`).
- `configuration.nix`: System packages, Wayland/Niri/Plasma 6, Noctalia greeter, Stylix Tokyo Night theme, PipeWire, Bluetooth, Docker (rootless), `nh`, Tailscale.
- `home.nix`: User `john` environment — Fish, Starship, Tmux, Kitty, Fuzzel, Noctalia, btop, Git/SSH, MIME apps, and global AI skills.
- `niri-config/config.kdl`: Niri compositor layout, window rules, blur, and keybindings.
- `nixvim.nix`: Neovim IDE setup (LSP, cmp, Telescope, none-ls formatters, DAP).
- `ollama.nix` / `ai-memory.nix`: Local LLM daemon (`ollama`) and persistent memory service (`ai-memory`).
- `.agents/skills/`: Tracked copies of system skills (`nixos-system`, `nixos-crash-diagnose`) linked into `~/.gemini/config/skills/`, `~/.gemini/antigravity-cli/skills/`, and `~/.agents/skills/`.

## Rules

1. Never edit generated files in `/nix/store` or symlinks under `~/.config/` directly; edit sources in `~/nixos-config`.
2. New files in `~/nixos-config` must be staged with `git add` before `nix build` or `nh os switch`, because Nix flakes only include Git-tracked files.
3. Always validate before applying:
   - `niri validate -c ~/nixos-config/niri-config/config.kdl` (when editing Niri config)
   - `nix build ~/nixos-config#nixosConfigurations.nixos.config.system.build.toplevel --no-link`
4. Apply changes with `nh os switch` (or `sudo nixos-rebuild switch --flake ~/nixos-config#nixos`).
