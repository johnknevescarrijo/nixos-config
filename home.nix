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

  # Mantém os temas explícitos do Noctalia (Tokyo-Night) e Nixvim (tokyonight) sem conflito com o Stylix
  stylix.targets = {
    noctalia.enable = false;
    nixvim.enable = false;
  };

  programs.noctalia = {
    enable = true;
    settings = {
      theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Tokyo-Night";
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

  services.swayidle = {
    enable = true;

    systemdTargets = [ "graphical-session.target" ];

    timeouts = [
      {
        timeout = 300;
        command = "${pkgs.swaylock}/bin/swaylock -f -c 000000";
      }
    ];

    events = {
      before-sleep = "${pkgs.swaylock}/bin/swaylock -f -c 000000";
      lock = "${pkgs.swaylock}/bin/swaylock -f -c 000000";
    };
  };

  # Shell & CLI moderno (estilo Omarchy)
  programs.fish = {
    enable = true;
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

  programs.kitty.enable = true;
  programs.fuzzel.enable = true;

  # Instalação e configuração do Tmux
  programs.tmux = {
    enable = true;
    clock24 = true;    # Usa o formato de 24 horas
    # escapeTime = 0;  # Tempo de espera para detectar o prefixo (0 para nenhum delay)
    # mouse = true;    # Habilita suporte ao mouse (opcional)
    # shortcut = "a";  # Muda o prefixo para Ctrl+a (padrão é Ctrl+b)
    extraConfig = ''
      # Comandos personalizados do tmux vão aqui
      unbind C-b
      set -g prefix C-b
      bind C-b send-prefix

      # Split
      bind e split-window -h
      bind s split-window -v

      # Navegação estilo Vim
      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R

      # Trocar janelas
      bind n next-window
      bind p previous-window

      # Copy mode (mais fácil)
      bind m copy-mode

      # Colar
      bind v paste-buffer

      set -g status-right '#[fg=black,bg=colour15] %H:%M '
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
