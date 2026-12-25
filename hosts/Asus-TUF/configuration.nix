# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  config,
  pkgs,
  ...
}:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./gpu.nix
    ./bootloader.nix
    ../packages.nix

    ../_modules/sound.nix
    ../_modules/virtualization.nix
    ../_modules/sh.nix
    ../_modules/kde.nix
    ../_modules/xdg.nix

    ../_modules/flatpak.nix
    ../_modules/nh.nix
    ../_modules/ai.nix
  ];

  console = {
    earlySetup = true;
    font = "ter-i32b";
    packages = with pkgs; [
      terminus_font
    ];
  };
  # services.getty.extraArgs = [ "--noclear" ];
  # 👇 THIS is the important part
  systemd.services."console-font" = {
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-user-sessions.service" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.kbd}/bin/setfont ter-v32n";
    };
  };

  nixpkgs.config.permittedInsecurePackages = [
    "docker-28.5.2"
  ]; # nixpkgs.config.permittedInsecurePackages

  # nix.gc = {
  #   automatic = true;
  #   dates = "weekly";
  #   options = "--delete-older-than 30d";
  # };
  #
  # system.autoUpgrade = {
  #   enable = true;
  #   flake = "/home/jolitp/dotfiles";
  #   flags = [
  #     "--update-input"
  #     "nixpkgs"
  #     "--update-input"
  #     "home-manager"
  #   ];
  #   dates = "daily";
  # };

  programs.fuse.enable = true;

  stylix.base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";

  # srouce:
  # https://discourse.nixos.org/t/installing-nvidia-drivers-on-a-laptop-in-nixos/70951

  hardware.bluetooth.enable = true;

  # Swapfile de 16 GiB (15 GiB de RAM e jogos como PoE2 enchem a memória).
  # O NixOS cria o arquivo sozinho no primeiro boot/switch.
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 16 * 1024; # em MiB
    }
  ];
  # Só usa swap quando a RAM realmente apertar.
  boot.kernel.sysctl."vm.swappiness" = 10;

  environment.sessionVariables = {
    STEAM_EXTRA_COMPAT_TOOLS_PATHS = "/home/jolitp/.steam/root/compatibilitytools.d";
  };

  networking.hostName = "Asus-TUF"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  # Desliga o power saving do WiFi (causa comum de desconexão em jogos como PoE2).
  networking.networkmanager.wifi.powersave = false;

  # Set your time zone.
  time.timeZone = "America/Sao_Paulo";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pt_BR.UTF-8";
    LC_IDENTIFICATION = "pt_BR.UTF-8";
    LC_MEASUREMENT = "pt_BR.UTF-8";
    LC_MONETARY = "pt_BR.UTF-8";
    LC_NAME = "pt_BR.UTF-8";
    LC_NUMERIC = "pt_BR.UTF-8";
    LC_PAPER = "pt_BR.UTF-8";
    LC_TELEPHONE = "pt_BR.UTF-8";
    LC_TIME = "pt_BR.UTF-8";
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "altgr-intl";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.jolitp = {
    isNormalUser = true;
    description = "jolitp";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "podman"
      "libvirtd"
      "kvm"
      "input" 
      "uinput"
    ];
  };

  virtualisation.libvirtd = {
    enable = true;
    qemu.swtpm.enable = true;
  };

  programs.virt-manager.enable = true;

  security.polkit.enable = true;
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;
  #

  services.samba = {
    enable = true;
    openFirewall = true;
    settings = {
      global = {
        "workgroup" = "WORKGROUP";
        "security" = "user";
      };
      trabalho = {
        "path" = "/home/jolitp/trabalho-bi";
        "browseable" = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "valid users" = "jolitp";
      };
    };
  };

  # Copy the value from the /etc/nixos/configuration.nix the installer generated
  system.stateVersion = "26.11"; # DO NOT CHANGE after the install!!!

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
}
