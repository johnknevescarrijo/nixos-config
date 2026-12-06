{ config, pkgs, noctalia, ... }:

{
  imports = [
    noctalia.homeModules.default
    ./nixvim.nix
  ];

  home.stateVersion = "26.11";

  programs.noctalia.enable = true;

  xdg.configFile."niri/config.kdl".source = ./niri-config/config.kdl;

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  services.udiskie.enable = true;

  gtk.enable = true;

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
  };

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    package = pkgs.adwaita-icon-theme;
    name = "Adwaita";
    size = 24;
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

  home.packages = [ pkgs.nodejs ];
}
