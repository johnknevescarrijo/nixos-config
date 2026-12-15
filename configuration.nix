# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, lib, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./ollama.nix
      ./ai-memory.nix
    ];

  # Flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  # Execução de Binários Dinâmicos (inclui bibliotecas usadas pelo Antigravity CLI `agy`)
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc
      openssl
      zlib
      curl
    ];
  };
  environment.localBinInPath = true;

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.editor = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/boot";
  boot.loader.systemd-boot.configurationLimit = 10;

  # Configuração de Swap e ZRAM
  swapDevices = [ { device = "/dev/disk/by-uuid/727a8db2-6038-402b-bd6e-a239204495ca"; } ];
  zramSwap.enable = true;

  # Limpeza automática (desativada aqui para evitar conflito com programs.nh.clean)
  # nix.gc = {
  #   automatic = true;
  #   dates = "weekly";
  #   options = "--delete-older-than 10d";
  # };

  # Use latest kernel
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  nix.settings = {
    max-jobs = 4;
    cores = 0;
    substituters = [
      "https://cache.nixos.org/"
    ];
    connect-timeout = 5;
    stalled-download-timeout = 60;
  };

  # Time zone & Locale
  time.timeZone = "America/Sao_Paulo";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Wayland / Niri (principal) / KDE Plasma 6 (backup) / Login & Portais
  services.xserver.enable = false;

  # Noctalia Greeter (via greetd em Wayland): tela de login dark integrada ao Noctalia
  # com sincronização de tema/wallpaper e opção de escolher Niri ou Plasma Wayland.
  services.displayManager.noctalia-greeter = {
    enable = true;
    extraArgs = [ "--session" "niri" ];
    passwordlessSyncUsers = [ "john" ];
    cursorTheme = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
    };
    settings = {
      keyboard = {
        layout = "br";
        variant = "abnt2";
      };
    };
  };

  services.xserver.xkb = {
    layout = "br";
    variant = "abnt2";
  };

  programs.niri = {
    enable = true;
    useNautilus = false;
  };
  # Define Niri como sessão padrão para evitar conflito com plasma6.enable
  services.displayManager.defaultSession = "niri";

  # DE secundária/backup: KDE Plasma 6 (Wayland)
  services.desktopManager.plasma6.enable = true;
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    elisa    # já usa lollypop/mpv
    okular   # já usa papers
    gwenview # já usa imv
  ];

  # Portais XDG: config.niri permanece isolado para o Niri, enquanto o módulo
  # do Plasma 6 adiciona xdg-desktop-portal-kde sem sobrescrever config.common.
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gnome
      pkgs.xdg-desktop-portal-gtk
    ];
    config.niri."org.freedesktop.impl.portal.FileChooser" = lib.mkForce [ "gtk" ];
  };

  # Console keymap
  console.keyMap = "br-abnt2";

  # Impressão, Descoberta de Rede & Firmware
  services.printing.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
  services.fwupd.enable = true;

  # Hardware, Gráficos & Áudio
  hardware.enableRedistributableFirmware = true;
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
    ];
  };
  boot.kernelParams = [ "snd-hda-intel.model=auto" ];

  # Energia & Armazenamento
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.thermald.enable = true;
  services.fstrim.enable = true;
  # Desativado: a partição raiz atual (/) usa ext4
  # services.btrfs.autoScrub = {
  #   enable = true;
  #   interval = "monthly";
  # };

  # Acesso a arquivos, miniaturas e Flatpak/AppImage
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.tumbler.enable = true;
  services.flatpak.enable = true;
  programs.dconf.enable = true;
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # Bloqueio de tela & PAM
  services.logind = {
    settings = {
      Login = {
        HandleLidSwitch = "suspend";
        HandleLidSwitchExternalPower = "suspend";
        HandleLidSwitchDocked = "ignore";
      };
    };
  };

  security.pam.services.greetd.enableGnomeKeyring = true;

  # Áudio com PipeWire
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # Shell Fish
  programs.fish.enable = true;
  users.users.john.shell = pkgs.fish;

  # Virt-manager
  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;
  virtualisation.libvirtd.qemu.runAsRoot = false;
  virtualisation.spiceUSBRedirection.enable = true;

  # Usuário
  users.users.john = {
    isNormalUser = true;
    description = "john";
    extraGroups = [ "networkmanager" "wheel" "libvirtd" "dialout" ];
    packages = with pkgs; [];
  };

  # Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
    settings = {
      General = {
        Experimental = true;
        FastConnectable = true;
      };
    };
  };
  services.blueman.enable = true;

  # Firefox
  programs.firefox.enable = true;

  # Fontes
  fonts = {
    fontconfig.enable = true;
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      liberation_ttf
      nerd-fonts.jetbrains-mono
      font-awesome
    ];
  };

  # Meus Programas
  environment.systemPackages = with pkgs; [
    # Editores / IDEs
    vscode
    vscodium

    # Terminal
    kitty
    fish

    # Desenvolvimento
    gcc
    gdb
    cmake
    ninja
    clang-tools
    bear
    ripgrep
    fd

    # Bancos de dados
    dbeaver-bin

    # Docker
    docker
    docker-compose

    # Python & Java
    uv
    jdk21

    # Utilitários
    curl
    wget
    git
    rclone

    # Áudio & Brilho & Mídia
    pavucontrol
    easyeffects
    wireplumber
    brightnessctl
    playerctl

    # Programas do Niri / Wayland
    fuzzel
    swaybg
    mako
    xwayland-satellite
    polkit_gnome
    wl-clipboard
    cliphist
    grim
    slurp
    satty
    libnotify
    wdisplays
    xdg-user-dirs
    bemoji
    wtype
    mise

    # Apps úteis
    pcmanfm
    imv
    mpv
    brave
    geany
    waybar
    lollypop
    fastfetch
    ffmpegthumbnailer
    file-roller
    p7zip
    unrar

    # Pacote LibreOffice
    libreoffice-fresh
    hunspell
    hunspellDicts.pt_BR
    hunspellDicts.en_US
    papers
    gparted

    # Suporte de Partições
    exfatprogs
    ntfs3g
    dosfstools
    btrfs-progs

    obsidian
    discord
    logisim-evolution
    anki-bin
    qalculate-gtk
    qbittorrent
    lutris
    zip
    unzip

    # Diagnóstico de sistema / rede / hardware
    lsof
    pciutils
    usbutils
    dnsutils
    nmap
    smartmontools
    killall
  ];

  # Editor padrão (Neovim gerenciado via Nixvim no Home Manager)
  environment.variables.EDITOR = "nvim";

  # Docker rootless
  virtualisation.docker = {
    enable = true;
    rootless = {
      enable = true;
      setSocketVariable = true;
    };
  };

  # Polkit & Keyring
  security.polkit.enable = true;
  services.gnome.gnome-keyring.enable = true;

  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = [ "graphical-session.target" ];
    wants = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    # Evita conflito com o polkit-kde-authentication-agent-1 na sessão Plasma 6
    unitConfig.ConditionEnvironment = "XDG_CURRENT_DESKTOP=niri";
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  # Variáveis de sessão Wayland & Java
  environment.sessionVariables = {
    TERMINAL = "kitty";
    NIXOS_OZONE_WL = "1";
    QT_QPA_PLATFORM = "wayland;xcb";
    GDK_BACKEND = "wayland,x11";
    SDL_VIDEODRIVER = "wayland";
    CLUTTER_BACKEND = "wayland";
    _JAVA_AWT_WM_NONREPARENTING = "1";
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Tema global Tokyo Night (Stylix)
  stylix = {
    enable = true;
    # Evita aviso de versão enquanto o Stylix (26.11) acompanha o nixos-unstable (27.05)
    enableReleaseChecks = false;
    polarity = "dark";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/tokyo-night-dark.yaml";
    opacity.terminal = 0.85;

    cursor = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 24;
    };

    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "JetBrainsMono Nerd Font";
      };
      sansSerif = {
        package = pkgs.noto-fonts;
        name = "Noto Sans";
      };
      serif = {
        package = pkgs.noto-fonts;
        name = "Noto Serif";
      };
      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };
    };
  };

  # Nix helper, Gaming & LocalSend (estilo Omarchy)
  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      extraArgs = "--keep-since 7d --keep 5";
    };
  };
  programs.steam.enable = true;
  programs.gamemode.enable = true;
  programs.localsend.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
