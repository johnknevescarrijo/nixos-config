{ config, pkgs, noctalia, ... }:

{
  imports = [
    noctalia.homeModules.default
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
      };
      shell = {
        greeter_sync = {
          auto_sync = true;
        };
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
    '';
    shellAliases = {
      ls = "eza --icons";
      ll = "eza -la --icons";
      cat = "bat";
      lg = "lazygit";
    };
  };

  programs.starship.enable = true;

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

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.git.enable = true;
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };
  programs.gh.enable = true;

  programs.kitty = {
    enable = true;
    shellIntegration.enableFishIntegration = true;
    settings = {
      shell = "${pkgs.tmux}/bin/tmux";
      confirm_os_window_close = 0;
      scrollback_lines = 10000;
      enable_audio_bell = false;
    };
  };
  programs.fuzzel.enable = true;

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

  # Abrir documentos automaticamente
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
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
  ];
}
