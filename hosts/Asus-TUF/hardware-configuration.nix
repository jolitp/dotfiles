# PLACEHOLDER: replace this whole file on the new laptop with
#   sudo nixos-generate-config --show-hardware-config > ~/dotfiles/hosts/Asus-TUF/hardware-configuration.nix
# The assertion below stops a rebuild until that is done, so the system is never
# installed with the wrong disks
{
  config,
  lib,
  modulesPath,
  ...
}:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  assertions = [
    {
      assertion = false;
      message = "hosts/Asus-TUF/hardware-configuration.nix is still the placeholder: generate it on the laptop (see INSTALL-ASUS-TUF.md)";
    }
  ];

  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/boot";
    fsType = "vfat";
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
