{
  config,
  pkgs,
  pkgs-unstable,
  lib,
  inputs,
  userSettings,
  ...
}:
{
  # nixos-hardware has no profile for the TUF F16, so flake.nix imports the same
  # generic modules its TUF F15 (asus/fx506hm) profile uses: common-cpu-intel,
  # common-gpu-nvidia (PRIME offload), common-pc-laptop and common-pc-ssd
  config = {
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };

    hardware.nvidia = {
      modesetting.enable = true;
      # RTX 3050 (Ampere) is supported by the open kernel module
      open = true;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;

      # The RTX 3050 stays off until a program runs with `nvidia-offload <program>`
      prime = {
        # Check on the new laptop with: nix shell nixpkgs#pciutils -c lspci -D -d ::03xx
        # 0000:00:02.0 becomes "PCI:0:2:0"
        intelBusId = "PCI:0:2:0";
        nvidiaBusId = "PCI:1:0:0";
      };
    };

    services.xserver.videoDrivers = [
      "modesetting"
      "nvidia"
    ];

    # ASUS fan profiles, keyboard LEDs and battery charge limit (asusctl)
    services.asusd.enable = true;
    # the hardened unit has ReadWritePaths=/etc/asusd/; if the dir is missing,
    # namespace setup fails (status=226/NAMESPACE) and asusd never starts.
    # asusd writes its runtime config (fan curves, aura, etc.) here.
    systemd.tmpfiles.rules = [ "d /etc/asusd 0755 root root -" ];
  }; # config = {
}
