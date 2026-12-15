---
name: nixos-crash-diagnose
description: >-
  Use this skill when an application fails to launch, crashes, coredumps, or a
  systemd service/user unit fails on this NixOS system.
---

# NixOS Crash & Failure Diagnostics

Follow these steps to collect evidence and diagnose crashes or failed launches:

## 1. Collect Diagnostics

Run these read-only checks to identify the exact failure:

```bash
systemctl --failed --no-pager
systemctl --user --failed --no-pager
journalctl -p err -n 40 --no-pager
journalctl --user -p err -n 40 --no-pager
coredumpctl list -n 5 --no-pager 2>/dev/null || true
```

If a specific app failed from Fuzzel/desktop launcher:
- Inspect its `.desktop` file under `/etc/profiles/per-user/john/share/applications/`, `/run/current-system/sw/share/applications/`, or `~/.local/share/applications/`.
- Check app-specific logs (e.g., `~/.local/state/btop.log`, `~/.gemini/antigravity-cli/log/`).
- Check `journalctl --user -n 50 --no-pager` around the launch timestamp.

## 2. Diagnose & Fix Declaratively

- For missing libraries in dynamically linked binaries (like `agy` or AppImages), check `programs.nix-ld.libraries` in `~/nixos-config/configuration.nix`.
- For Wayland/GUI portal or XWayland issues, inspect `xdg.portal` and `environment.sessionVariables` in `~/nixos-config/configuration.nix`.
- For systemd unit failures, inspect the unit definition in `~/nixos-config/` and check `systemctl --user status <unit>`.
- Validate any config fix with `nix build ~/nixos-config#nixosConfigurations.nixos.config.system.build.toplevel --no-link` before applying with `nh os switch`.
