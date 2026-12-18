{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
  ];

  boot.kernelModules = [
    "k10temp"
    "kvm-amd"
  ];
  boot.loader = {
    efi.canTouchEfiVariables = true;
    timeout = 5;

    limine = {
      enable = true;
      maxGenerations = 10;
      # Windows lives on its own disk (sdb), with its own ESP (sdb3).
      # Chainload its boot manager by the ESP partition GUID.
      extraEntries = ''
        /Windows
          protocol: efi
          path: guid(81f056f2-36bc-4f0d-a7a1-a1bfaff4fb74):/EFI/Microsoft/Boot/bootmgfw.efi
      '';
    };
  };

  boot.kernelParams = [
    "nvidia.NVreg_TemporaryFilePath=/var/tmp"
  ];

  networking.hostName = "nixos-smol"; # Define your hostname.
  networking.networkmanager.enable = true;

  time.timeZone = "America/Mexico_City";

  programs.obs-studio = {
    enable = true;

    package = (
      pkgs.obs-studio.override {
        cudaSupport = true;
      }
    );

    plugins = with pkgs.obs-studio-plugins; [
      obs-pipewire-audio-capture
    ];
  };

  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
    wireplumber.enable = true;
  };

  xdg.portal = {
    enable = true;
  };

  virtualisation.docker = {
    enable = true;
    autoPrune.enable = true;
  };

  programs.nix-ld.enable = true;

  hardware.uinput.enable = true;

  hardware.i2c.enable = true;

  services.kanata = {
    enable = true;
    keyboards = {
      # Sin `devices`: kanata captura cualquier teclado conectado.
      "myKeyboard" = {
        configFile = ./dotfiles/kanata/layout.kbd;
      };
    };
  };

  # Kanata puede crashear al desconectar/reconectar un teclado; que systemd lo levante.
  systemd.services.kanata-myKeyboard.serviceConfig = {
    Restart = "always";
    RestartSec = 2;
  };

  services.displayManager.noctalia-greeter = {
    enable = true;
    passwordlessSyncUsers = [ "chattini" ];
    settings = {
      cursor.size = 24;
      keyboard.layout = "us";
      keyboard.variant = "colemak_dh_wide";
      session = {
        default = "Hyprland (uwsm-managed)";
      };
    };
    cursorTheme = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Ice";
    };
  };

  # services.hypridle.enable = true;
  # programs.hyprlock.enable = true;
  # security.pam.services.hyprlock = { };

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  programs.zsh.enable = true;

  users.users.chattini = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "docker"
      "i2c"
    ];
    shell = pkgs.zsh;
  };

  programs.firefox.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  environment.systemPackages = with pkgs; [
    pass
    gnupg
    wget
    alacritty
    git
    wl-clipboard
    fastfetch
    mangohud
    protonup-qt
    ddcutil
    efibootmgr
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.iosevka
    maple-mono.NF
  ];

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "nvidia-x11"
      "nvidia-settings"
      "nvidia-persistenced"
      "github-copilot-cli"
      "antigravity-cli"
      "steam"
      "steam-unwrapped"
      "steam-original"
      "steam-run"
    ];

  programs.steam.enable = true;
  # programs.steam.extraCompatPackages = with pkgs; [
  #   proton-ge-bin
  # ];

  services.flatpak.enable = true;
  services.flatpak.packages = [
    # "deadlock-mod-manager-cef.flatpak"
  ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  programs.gamemode.enable = true;

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia.open = true;
  hardware.nvidia.modesetting.enable = true;
  hardware.nvidia.powerManagement.enable = true;
  hardware.nvidia.powerManagement.kernelSuspendNotifier = true;

  # Suspend fix: the Logitech Lightspeed receiver (046d:c547) sends wake events
  # while the system is in S3, waking it up after a random amount of time.
  # A udev rule is not enough: the receiver exposes a boot-keyboard interface,
  # so usbhid re-enables wakeup after the device is added (and on every replug).
  # Disable it right before every suspend instead. The keyboard can still wake.
  powerManagement.powerDownCommands = ''
    for d in /sys/bus/usb/devices/*; do
      if [ "$(cat "$d/idVendor" 2>/dev/null):$(cat "$d/idProduct" 2>/dev/null)" = "046d:c547" ]; then
        echo disabled > "$d/power/wakeup"
      fi
    done
  '';

  system.stateVersion = "26.05";

}
