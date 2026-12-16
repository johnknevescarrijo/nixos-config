{ config, pkgs, noctalia, umbriel, ... }:

{
  imports = [
    noctalia.homeModules.default
    umbriel.homeModules.default
    ./nixvim.nix
  ];

  home.stateVersion = "26.05";

  # Garante ~/.local/bin no PATH (usado pelo Antigravity CLI `agy`)
  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  # Mantém os temas explícitos do Noctalia (Tokyo-Night), Nixvim (tokyonight) e Tmux (tokyo-night-tmux) sem conflito com o Stylix
  stylix.targets = {
    noctalia.enable = false;
    nixvim.enable = false;
    tmux.enable = false;
  };

  programs.noctalia = {
    enable = true;
    settings = {
      theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Tokyo-Night";
        templates = {
          enable_builtin_templates = true;
          builtin_ids = [ "umbriel" ];
        };
      };
      shell = {
        greeter_sync = {
          auto_sync = true;
        };
        screenshot = {
          directory = "${config.home.homeDirectory}/Pictures/Screenshots";
          filename_pattern = "Screenshot from %Y-%m-%d %H-%M-%S";
          append_mode_suffix = false;
        };
        umbriel_overview_type_to_launch_enabled = true;
        umbriel_overview_close_on_launch_enabled = true;
        umbriel_audio_provider_enabled = true;
      };
      plugins = {
        enabled = [ "noctalia/umbriel-companion" ];
      };
      bar.default = {
        start = [
          "launcher"
          "wallpaper"
          "workspaces"
          "noctalia/umbriel-companion:bar"
        ];
      };
      dock = {
        enabled = true;
        position = "bottom";
        auto_hide = false;
        smart_auto_hide = true;
        reserve_space = false;
        auto_hide_reveal_delay_ms = 150;
        magnification = true;
        compositor_blur = true;
        launcher_position = "start";
        pinned = [
          "kitty"
          "brave-browser"
          "code"
          "nvim"
          "md.obsidian.Obsidian"
          "org.kde.dolphin"
          "discord"
          "dbeaver"
          "steam"
          "btop"
          "org.pulseaudio.pavucontrol"
        ];
      };
      lockscreen = {
        enabled = true;
        lock_before_suspend = true;
      };
      idle = {
        pre_action_fade_seconds = 2.0;
        behavior_order = [ "lock" "screen-off" "lock-and-suspend" ];
        behavior = {
          lock = {
            enabled = true;
            action = "lock";
            timeout = 300.0;
          };
          screen-off = {
            enabled = true;
            action = "screen_off";
            timeout = 420.0;
          };
          lock-and-suspend = {
            enabled = false;
            action = "lock_and_suspend";
            timeout = 900.0;
          };
        };
      };
    };
  };

  programs.umbriel = {
    enable = true;
    package = null;
    settings = ./umbriel-config/config.toml;
  };

  systemd.user.services.umbriel-layout-persist = {
    Unit = {
      Description = "Persist and restore last Umbriel layout mode";
      After = [ "umbriel.service" ];
      PartOf = [ "umbriel-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.python3}/bin/python3 ${./umbriel-config/layout-persist.py}";
      Restart = "on-failure";
      RestartSec = 2;
    };
    Install = {
      WantedBy = [ "umbriel-session.target" ];
    };
  };

  xdg.configFile."niri/config.kdl".source = ./niri-config/config.kdl;

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
    desktop = "${config.home.homeDirectory}/Desktop";
    documents = "${config.home.homeDirectory}/Documents";
    download = "${config.home.homeDirectory}/Downloads";
    music = "${config.home.homeDirectory}/Music";
    pictures = "${config.home.homeDirectory}/Pictures";
    publicShare = "${config.home.homeDirectory}/Public";
    templates = "${config.home.homeDirectory}/Templates";
    videos = "${config.home.homeDirectory}/Videos";
    extraConfig = {
      XDG_PROJECTS_DIR = "${config.home.homeDirectory}/projects";
    };
  };

  services.udiskie.enable = true;

  # Preferência dark para portais/apps (GTK/cursor gerenciados pelo Stylix)
  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
  };
  gtk.gtk2.force = true;

  # Shell & CLI moderno (estilo Omarchy)
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set -g fish_greeting
      fish_add_path -g "$HOME/.local/bin"
      set -gx NH_FLAKE "$HOME/nixos-config"
    '';
    shellAliases = {
      ls = "eza --icons";
      ll = "eza -la --icons";
      cat = "bat";
      lg = "lazygit";
      a = "agy";
      ay = "agy --dangerously-skip-permissions";
      ac = "agy --continue";
    };
    functions = {
      fish_greeting = ''
        if not status is-interactive; or test "$TERM" = dumb -o "$TERM" = linux
          return
        end
        if set -q NVIM; or set -q VSCODE_PID; or test "$TERM_PROGRAM" = vscode
          return
        end

        if set -q TMUX
          set -l shown (command tmux show-option -qv @greeting_shown 2>/dev/null | string collect)
          if test "$shown" != "1"
            command tmux set-option -q @greeting_shown 1
            fastfetch
          end
        else if not set -q __fish_greeting_shown
          set -gx __fish_greeting_shown 1
          fastfetch
        end
      '';
      ai-fix = ''
        set -l report (begin
          echo "=== systemd failed ==="
          systemctl --failed --no-pager 2>&1
          echo "=== systemd --user failed ==="
          systemctl --user --failed --no-pager 2>&1
          echo "=== journalctl errors (user) ==="
          journalctl --user -p err -n 30 --no-pager 2>&1
          echo "=== recent coredumps ==="
          coredumpctl list -n 5 --no-pager 2>&1
        end | string collect)
        set -l prompt (printf '%s\n\n%s' "Diagnostique estas falhas recentes do meu NixOS usando a skill nixos-crash-diagnose e sugira a correção:" "$report" | string collect)
        agy -i "$prompt"
      '';
      ai-local = ''
        set -l models (command ollama list 2>/dev/null | awk 'NR>1 {print $1}')
        if test (count $models) -eq 0
          echo "Nenhum modelo instalado no Ollama. Baixe um exemplo com:"
          echo "  ollama pull qwen2.5-coder:7b"
          return 1
        end
        set -l model $models[1]
        if test (count $argv) -gt 0
          command ollama run "$model" $argv
        else
          command ollama run "$model"
        end
      '';
    };
  };

  programs.starship = {
    enable = true;
    settings = {
      add_newline = true;
      format = "[╭─ ](bold #565f89)[◈ ◈ ◈ ◈ ](bold #b4f9f8)$directory$git_branch$git_status$nix_shell$cmd_duration$line_break$character";

      directory = {
        style = "bold #7aa2f7";
        truncation_length = 3;
        truncation_symbol = "…/";
        format = "[$path]($style)[$read_only]($read_only_style) ";
        read_only = " 󰌾";
        read_only_style = "#f7768e";
      };

      git_branch = {
        symbol = "󰘬 ";
        style = "bold #bb9af7";
        format = "[$symbol$branch]($style) ";
      };

      git_status = {
        style = "bold #7dcfff";
        format = "([$all_status$ahead_behind]($style) )";
      };

      nix_shell = {
        symbol = " ";
        style = "bold #2ac3de";
        format = "[$symbol$state]($style) ";
      };

      cmd_duration = {
        min_time = 2000;
        style = "#787c99";
        format = "[󱐋 $duration]($style) ";
      };

      character = {
        format = "$symbol ";
        success_symbol = "[╰─](bold #565f89) [󰓥](bold #7dcfff) [❯](bold #bb9af7)";
        error_symbol = "[╰─](bold #565f89) [󰓥](bold #f7768e) [❯](bold #f7768e)";
        vimcmd_symbol = "[╰─](bold #565f89) [󰓥](bold #9ece6a) [❮](bold #9ece6a)";
      };
    };
  };

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.eza = {
    enable = true;
    enableFishIntegration = true;
    icons = "auto";
  };

  programs.bat.enable = true;

  programs.fzf = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.btop.enable = true;
  programs.lazygit.enable = true;

  xdg.configFile."fastfetch/hollow-knight.txt".source = ./fastfetch-knight.txt;

  programs.fastfetch = {
    enable = true;
    settings = {
      logo = {
        type = "file-raw";
        source = "${config.xdg.configHome}/fastfetch/hollow-knight.txt";
        padding = {
          top = 2;
          right = 3;
        };
      };
      display = {
        separator = " ";
      };
      modules = [
        {
          key = "╭──────────────╮";
          type = "custom";
        }
        {
          key = "│ {#34} user      {#keys}│";
          type = "title";
          format = "{user-name}@{host-name}";
        }
        {
          key = "│ {#36} distro    {#keys}│";
          type = "os";
          format = "{name} {version}";
        }
        {
          key = "│ {#35} kernel    {#keys}│";
          type = "kernel";
        }
        {
          key = "│ {#33}󰅐 uptime    {#keys}│";
          type = "uptime";
        }
        {
          key = "│ {#32}󰏖 packages  {#keys}│";
          type = "packages";
        }
        {
          key = "│ {#34} wm        {#keys}│";
          type = "wm";
        }
        {
          key = "│ {#36} terminal  {#keys}│";
          type = "terminal";
        }
        {
          key = "│ {#35} shell     {#keys}│";
          type = "shell";
        }
        {
          key = "├──────────────┤";
          type = "custom";
        }
        {
          key = "│ {#33}󰍛 cpu       {#keys}│";
          type = "cpu";
          showPeCoreCount = true;
        }
        {
          key = "│ {#34}󰢮 gpu       {#keys}│";
          type = "gpu";
        }
        {
          key = "│ {#35} memory    {#keys}│";
          type = "memory";
        }
        {
          key = "│ {#36}󰓡 swap      {#keys}│";
          type = "swap";
        }
        {
          key = "│ {#32}󰉉 disk      {#keys}│";
          type = "disk";
          folders = "/";
        }
        {
          key = "│ {#33}󰁹 battery   {#keys}│";
          type = "battery";
        }
        {
          key = "│ {#34}󰩟 network   {#keys}│";
          type = "localip";
          format = "{ipv4} ({ifname})";
        }
        {
          key = "├──────────────┤";
          type = "custom";
        }
        {
          key = "│ {#39} colors    {#keys}│";
          type = "colors";
          symbol = "circle";
        }
        {
          key = "╰──────────────╯";
          type = "custom";
        }
      ];
    };
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "John Carrijo";
        email = "johncarrijo2255@gmail.com";
      };
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
    };
  };
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };
  programs.gh.enable = true;

  services.ssh-agent.enable = true;
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      addKeysToAgent = "yes";
    };
  };

  programs.kitty =
    let
      kittyTmux = pkgs.writeShellScript "kitty-tmux" ''
        tmux="${pkgs.tmux}/bin/tmux"
        best_id=""
        best_ts=-1

        while IFS=$'\t' read -r ts attached sid; do
          if [ "$attached" = "0" ] && [ "$ts" -gt "$best_ts" ] 2>/dev/null; then
            best_ts="$ts"
            best_id="$sid"
          fi
        done < <("$tmux" list-sessions -F $'#{session_activity}\t#{session_attached}\t#{session_id}' 2>/dev/null)

        if [ -n "$best_id" ]; then
          exec "$tmux" attach-session -t "$best_id"
        fi
        exec "$tmux" new-session
      '';
    in
    {
      enable = true;
      shellIntegration.enableFishIntegration = true;
      settings = {
        shell = "${kittyTmux}";
        confirm_os_window_close = 0;
        scrollback_lines = 10000;
        enable_audio_bell = false;
        dynamic_background_opacity = true;
        window_padding_width = 8;
        background_blur = 1;
      };
    };
  programs.fuzzel = {
    enable = true;
    settings.main = {
      terminal = "${pkgs.kitty}/bin/kitty -e";
    };
  };

  # Instalação e configuração do Tmux
  programs.tmux = {
    enable = true;
    shell = "${pkgs.fish}/bin/fish";
    terminal = "tmux-256color";
    keyMode = "vi";
    clock24 = true;    # Usa o formato de 24 horas
    escapeTime = 0;    # Tempo de espera para detectar o prefixo (0 para nenhum delay)
    mouse = true;      # Habilita suporte ao mouse (scroll, cliques, redimensionar)
    historyLimit = 10000;
    # shortcut = "a";  # Muda o prefixo para Ctrl+a (padrão é Ctrl+b)
    plugins = with pkgs.tmuxPlugins; [
      sensible
      vim-tmux-navigator
      yank
      tmux-fzf
      {
        plugin = resurrect;
        extraConfig = ''
          set -g @resurrect-strategy-nvim 'session'
        '';
      }
      {
        plugin = continuum;
        extraConfig = ''
          set -g @continuum-restore 'on'
          set -g @continuum-save-interval '10'
        '';
      }
      {
        plugin = tokyo-night-tmux;
        extraConfig = ''
          set -g @tokyo-night-tmux_theme night
          set -g @tokyo-night-tmux_window_id_style digital
          set -g @tokyo-night-tmux_pane_id_style hsquare
          set -g @tokyo-night-tmux_zoom_id_style dsquare
          set -g @tokyo-night-tmux_show_datetime 1
          set -g @tokyo-night-tmux_date_format DMY
          set -g @tokyo-night-tmux_time_format 24H
          set -g @tokyo-night-tmux_show_path 1
          set -g @tokyo-night-tmux_show_git 1
        '';
      }
    ];
    extraConfig = ''
      # Truecolor (24-bit) e recursos modernos dentro do tmux
      set -ag terminal-overrides ",xterm-kitty:RGB,xterm-256color:RGB"
      set -g focus-events on
      set -g renumber-windows on
      set -s set-clipboard on

      # Comandos personalizados do tmux vão aqui
      unbind C-b
      set -g prefix C-b
      bind C-b send-prefix

      # Split e nova janela no diretório atual
      bind e split-window -h -c "#{pane_current_path}"
      bind s split-window -v -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"

      # Navegação estilo Vim
      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R

      # Trocar janelas
      bind n next-window
      bind p previous-window

      # Copy mode (estilo Vi + integração com tmux-yank)
      bind m copy-mode
      bind -T copy-mode-vi v send-keys -X begin-selection
      bind -T copy-mode-vi y send-keys -X copy-selection-and-cancel

      # Colar
      bind v paste-buffer

      # Recarregar configuração do tmux
      bind r source-file ~/.config/tmux/tmux.conf \; display-message "tmux recarregado!"
    '';
  };

  # Abrir pastas, compactados e documentos automaticamente
  xdg.mimeApps =
    let
      ark = [ "org.kde.ark.desktop" ];
    in
    {
      enable = true;
      defaultApplications = {
        "inode/directory" = [ "org.kde.dolphin.desktop" ];
        "application/zip" = ark;
        "application/x-7z-compressed" = ark;
        "application/vnd.rar" = ark;
        "application/x-tar" = ark;
        "application/x-compressed-tar" = ark;
        "application/x-bzip-compressed-tar" = ark;
        "application/x-bzip2-compressed-tar" = ark;
        "application/x-xz-compressed-tar" = ark;
        "application/x-zstd-compressed-tar" = ark;
        "application/gzip" = ark;
        "application/x-bzip2" = ark;
        "application/x-xz" = ark;
        "application/pdf" = [ "org.gnome.Papers.desktop" ];
        "application/postscript" = [ "org.gnome.Papers.desktop" ];
        "image/tiff" = [ "org.gnome.Papers.desktop" ];
        "image/x.djvu" = [ "org.gnome.Papers.desktop" ];
        "image/bmp" = [ "imv.desktop" ];
        "image/gif" = [ "imv.desktop" ];
        "image/jpeg" = [ "imv.desktop" ];
        "image/jpg" = [ "imv.desktop" ];
        "image/png" = [ "imv.desktop" ];
        "image/svg+xml" = [ "imv.desktop" ];
        "image/webp" = [ "imv.desktop" ];
      };
    };

  # Skills e instruções globais de IA (cópia versionada em ~/nixos-config)
  home.file = {
    ".agents/AGENTS.md".source = ./AGENTS.md;
    ".agents/skills/nixos-system".source = ./.agents/skills/nixos-system;
    ".agents/skills/nixos-crash-diagnose".source = ./.agents/skills/nixos-crash-diagnose;
    ".gemini/config/skills/nixos-system".source = ./.agents/skills/nixos-system;
    ".gemini/config/skills/nixos-crash-diagnose".source = ./.agents/skills/nixos-crash-diagnose;
    ".gemini/antigravity-cli/skills/nixos-system".source = ./.agents/skills/nixos-system;
    ".gemini/antigravity-cli/skills/nixos-crash-diagnose".source = ./.agents/skills/nixos-crash-diagnose;
  };

  home.packages = with pkgs; [
    nodejs

    # Produtividade CLI / Git / Arquivos
    jq
    yq-go
    tealdeer
    tree
    dust
    duf
    procs
    hyperfine
    git-lfs

    # Mídia / Gravação de tela
    kooha
  ];
}
