{
  description = "dotfiles flake";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.05"; # Change periodically to the latest version
    nixpkgs-unstable.url = "nixpkgs/nixos-unstable";

    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nur.url = "github:nix-community/nur";

    # Ready-made hardware modules (laptops, CPUs, GPUs)
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";

    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    }; # firefox-addons

    stylix = {
      url = "github:danth/stylix/release-26.05";
      inputs = {
        nixpkgs.follows = "nixpkgs";

        # warning: input 'stylix' has an override for a non-existent input 'home-manager'
        # home-manager.follows = "home-manager";
      };
    };
    catppuccin.url = "github:catppuccin/nix/release-26.05";

    openspec.url = "github:Fission-AI/OpenSpec";
    openspec.inputs.nixpkgs.follows = "nixpkgs";

    # Blender + Claude (Claude Desktop, claude-blender command, Blender MCP server)
    claude-blender.url = "path:./home/modules/ai/claude-blender";
    # 26.05's Blender (5.1.1) already meets the add-on's 5.1+ requirement
    claude-blender.inputs.nixpkgs.follows = "nixpkgs";
  }; # inputs

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      stylix,
      catppuccin,
      openspec,
      nixos-hardware,
      #nvf,
      ...
    }@inputs:
    let
      # ---- SYSTEM SETTINGS ---- #
      systemSettings = {
        system_architecture = "x86_64-linux"; # system architecture
        hostname = "desktop"; # hostname (unused: each host sets networking.hostName)
        #profile = "personal"; # select a profile defined from my profiles directory
        timezone = "America/Sao_Paulo"; # select timezone
        locale = "en_US.UTF-8"; # select locale
        sytem_shell = "bash"; # bash or zsh
        #bootMode = "uefi"; # uefi or bios
        #bootMountPath = "/boot"; # mount path for efi boot partition; only used for uefi boot mode
        #grubDevice = ""; # device identifier for grub; only used for legacy (bios) boot mode
        #gpuType = "amd"; # amd, intel or nvidia; only makes some slight mods for amd at the moment
      };

      # ----- USER SETTINGS ----- #
      userSettings = rec {
        username = "jolitp"; # username
        name = "João Luís"; # name/identifier
        email = "jolitp@gmail.com"; # email (used for certain configurations)
        dotfilesDir = "~/dotfiles"; # absolute path of the local repo
        theme = "tokyonight"; # selcted theme from my themes directory (./themes/)
        #wm = "hyprland"; # Selected window manager or desktop environment;
        # must select one in both ./user/wm/ and ./system/wm/
        # window manager type (hyprland or x11) translator
        #wmType = if ((wm == "hyprland") || (wm == "plasma")) then "wayland" else "x11";
        #browser = "qutebrowser"; # Default browser; must select one from ./user/app/browser/
        #spawnBrowser = if ((browser == "qutebrowser") && (wm == "hyprland")) then "qutebrowser-hyprprofile" else (if (browser == "qutebrowser") then "qutebrowser --qt-flag enable-gpu-rasterization --qt-flag enable-native-gpu-memory-buffers --qt-flag num-raster-threads=4" else browser); # Browser spawn command must be specail for qb, since it doesn't gpu accelerate by default (why?)
        #defaultRoamDir = "Personal.p"; # Default org roam directory relative to ~/Org
        terminal = "alacritty"; # Default terminal command;
        font = "Intel One Mono"; # Selected font
        nerdFont = "IntoneMono Nerd Font";
        fontPkg = pkgs.intel-one-mono; # Font package
        editor = "nvim"; # Default editor;
      };

      lib = nixpkgs.lib;
      system = "x86_64-linux";
      #pkgs = nixpkgs.legacyPackages.${system};
      # pkgs-unstable = nixpkgs-unstable.legacyPackages.${system};

      overlays = [
        (final: prev: {
          snes9x-gtk = prev.snes9x-gtk.overrideAttrs (old: {
            cmakeFlags = (old.cmakeFlags or [ ]) ++ [
              "-DUSE_JMA=OFF"
            ];
          });
        })
        (final: prev: {
          openspec = openspec.packages.${prev.stdenv.hostPlatform.system}.default;
        })
      ];
      overlayModule = {
        nixpkgs.overlays = overlays;
      };

      pkgs = import nixpkgs {
        inherit system overlays;
        config.allowUnfree = true;
      };

      pkgs-unstable = import nixpkgs-unstable {
        inherit system overlays;
        config.allowUnfree = true;
      };
    in
    {
      # System Configurations
      nixosConfigurations = {
        desktop = lib.nixosSystem {
          inherit system;
          modules = [
            # ./hosts/${systemSettings.hostname}/configuration.nix
            ./hosts/desktop/configuration.nix
            stylix.nixosModules.stylix
            catppuccin.nixosModules.catppuccin
            overlayModule
          ];
          specialArgs = {
            inherit system;
            #inherit pkgs;
            inherit pkgs-unstable;
            inherit systemSettings;
            inherit userSettings;
          };
        }; # desktop

        # Old laptop (broken)
        "Lenovo-Ideapad-Gaming-3" = lib.nixosSystem {
          inherit system;
          modules = [
            ./hosts/Lenovo-Ideapad-Gaming-3/configuration.nix
            stylix.nixosModules.stylix
            catppuccin.nixosModules.catppuccin
            overlayModule
          ];
          specialArgs = {
            inherit system;
            #inherit pkgs;
            inherit pkgs-unstable;
            inherit systemSettings;
            inherit userSettings;
            inherit openspec;
          };
        }; # Lenovo-Ideapad-Gaming-3

        # ASUS TUF Gaming F16 (Intel Core 5 + RTX 3050)
        "Asus-TUF" = lib.nixosSystem {
          inherit system;
          modules = [
            ./hosts/Asus-TUF/configuration.nix
            # No TUF F16 profile in nixos-hardware; same modules as its TUF F15 one
            nixos-hardware.nixosModules.common-cpu-intel
            nixos-hardware.nixosModules.common-gpu-nvidia
            nixos-hardware.nixosModules.common-pc-laptop
            nixos-hardware.nixosModules.common-pc-ssd
            stylix.nixosModules.stylix
            catppuccin.nixosModules.catppuccin
            overlayModule
          ];
          specialArgs = {
            inherit system;
            #inherit pkgs;
            inherit pkgs-unstable;
            inherit systemSettings;
            inherit userSettings;
            inherit openspec;
          };
        }; # Asus-TUF

        vm = lib.nixosSystem {
          inherit system;
          modules = [
            # ./hosts/${systemSettings.hostname}/configuration.nix
            ./hosts/vm/configuration.nix
            stylix.nixosModules.stylix
            catppuccin.nixosModules.catppuccin
          ];
          specialArgs = {
            inherit system;
            #inherit pkgs;
            inherit pkgs-unstable;
            inherit systemSettings;
            inherit userSettings;
          };
        }; # vm
      }; # nixosConfigurations

      # Home Manager Configurations
      homeConfigurations = {
        # jolitp user's config
        jolitp = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          #inherit pkgs-unstable; # error

          modules = [
            ./home/home.nix
            catppuccin.homeModules.catppuccin
            inputs.claude-blender.homeModules.default
          ]; # modules

          extraSpecialArgs = {
            #inherit pkgs;
            inherit pkgs-unstable;
            inherit inputs;
            inherit userSettings;
          };
        }; # jolitp = home-manager.lib.homeManagerConfiguration
      }; # homeConfigurations = {

    }; # outputs
}
