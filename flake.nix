# flake.nix
{
  # Each flake.nix file contains Inputs (package sources) and outputs (what to build).
  # In inputs we declare package sources
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-u.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-wsl.url = "github:nix-community/nixos-wsl";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixdatifier = {
      url = "github:Muddyblack/nixdatifier";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    nixcord.url = "github:4evy/nixcord";
  };
  # In outputs we declare hosts, packages and other stuff
  # that we get using these packages from inputs
  # in first line we just pass all sources from inputs to the local variable called inputs
  outputs = { self, nixpkgs, nixpkgs-u, nixos-wsl, home-manager, nixdatifier, ...}@inputs: {
    # nixosConfigurations is used to declare hosts that will be avaliable under
    # in nixos-rebuild switch --flake .#hostName
    nixosConfigurations = {
      laptop = nixpkgs.lib.nixosSystem {
        # That parameter tells nix which packages to use
        # (for x86/x64, aarch (ARM) or darvin (apple@co stuff) CPU's)
        system = "x86_64-linux";
        # That line tells nix that it should pass inputs to everything stated in modules
        specialArgs = { inherit inputs; };
        # Here you declare which modules that host should use
        modules = [
          ./hosts/laptop
          ./modules/nix.nix
          ./modules/desktopEnv/kde.nix
          ./modules/widgets/nixdatifier.nix
          ./modules/hardware/GPUs/nvidia.nix
          ./modules/hardware/zramswap.nix
          ./modules/network/zapret2/profiles/home.nix
          ./modules/deploy
          ./modules/apps/zed.nix
          # ./modules/apps/flatpack/LinOffice.nix
          # That's the Home Manager installation as a flake module
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              # We pass inputs once more but this time to the Home Manager
              extraSpecialArgs = { inherit inputs; };
              # These 2 settings tell nix to use existing packages if possible
              useGlobalPkgs = true;
              useUserPackages = true;
              # That one tells where the Home Manager module is
              users.sab131x = import ./modules/home;
              backupFileExtension = "backup";
            };
          }
        ];
      };
      workstation = nixpkgs-u.lib.nixosSystem {
        # That parameter tells nix which packages to use
        # (for x86/x64, aarch (ARM) or darvin (apple@co stuff) CPU's)
        system = "x86_64-linux";
        # That line tells nix that it should pass inputs to everything stated in modules
        specialArgs = { inherit inputs; };
        # Here you declare which modules that host should use
        modules = [
          ./hosts/workstation
          ./modules/nix.nix
          ./modules/desktopEnv/cosmic.nix
          ./modules/hardware/GPUs/amdgpu.nix
          ./modules/hardware/zramswap.nix
          ./modules/network/zapret2/profiles/home.nix
          ./modules/deploy
          ./modules/apps/zed.nix
          ./modules/apps/obs-studio.nix
          ./modules/tools/uni.nix
          # That's the Home Manager installation as a flake module
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              # We pass inputs once more but this time to the Home Manager
              extraSpecialArgs = { inherit inputs; };
              # These 2 settings tell nix to use existing packages if possible
              useGlobalPkgs = true;
              useUserPackages = true;
              # That one tells where the Home Manager module is
              users.sab131x = {
                imports = [
                  ./modules/home/pc.nix
                  inputs.nixcord.homeModules.nixcord
                ];
              };
              backupFileExtension = "backup";
            };
          }
        ];
      };
      wsl = nixpkgs-u.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/wsl
          ./modules/nix.nix
          # That's a special module for wsl because without it nix doesn't builds on wsl
          nixos-wsl.nixosModules.wsl
        ];
      };
    };

    # Here i expose flake modules that you can use by either
    # adding it to the Flake.nix:
    # 1. inputs = { sbxflake.url ="github:SaB131X/nixos-config";}
    # 2. modules [sbxflake.nixosModules.kde];
    # adding it to the Configuration.nix:
    # 1. imports = [inputs.sbxflake.nixosModules.kde]; (if you haven't added it in flake module; adding it in the inputs is still required)
    # 2. kde.audio.enable = true;
    nixosModules = {
      nix = import ./modules/nix.nix;
      deploy = import ./modules/deploy;
      kde = import ./modules/desktopEnv/kde.nix;
      cosmic = import ./modules/desktopEnv/cosmic.nix;
      nvidia = import ./modules/hardware/GPUs/nvidia.nix;
      amdgpu = import ./modules/hardware/GPUs/amdgpu.nix;
      zramswap = import ./modules/hardware/zramswap.nix;
      zapret2 = import ./modules/network/zapret2;
      LinOffice = import ./modules/apps/flatpack/LinOffice.nix;
    };

    # FAST CHECK (CI & LOCAL)
    # That part let's us use nix flake check to see if everything is fine or not
    checks = {
      x86_64-linux = let
        # Func: make "fake" drv, which forces all cfg eval,
        # Output: file with path to the .drv file.
        evalCheck = name: config:
          let
            # Here we ask system to give drvPath which means that it must calculate everything first
            drvPath = config.config.system.build.toplevel.drvPath;
          in
          nixpkgs.legacyPackages.x86_64-linux.runCommand "${name}-eval-check" {} ''
            echo "Evaluated ${name}: ${drvPath}" > $out
          '';
        moduleCheck = name: module:
          let
            # make minimal fictional system
            testConfig = nixpkgs.lib.nixosSystem {
              system = "x86_64-linux";
              specialArgs = { inherit inputs; };
              modules = [
                module
                {
                  fileSystems."/" = nixpkgs.lib.mkDefault {
                    device = "none";
                    fsType = "tmpfs";
                  };
                  boot.loader.grub.devices = nixpkgs.lib.mkDefault [ "nodev" ];
                  system.stateVersion = nixpkgs.lib.mkDefault "26.05";
                }
              ];
            };
            # Same trick here
            drvPath = testConfig.config.system.build.toplevel.drvPath;
          in
          nixpkgs.legacyPackages.x86_64-linux.runCommand "${name}-module-check" {} ''
            echo "Module evaluated ${name}: ${drvPath}" > $out
          '';
        homeModuleCheck = name: homeModule:
          let
            # make minimal fictional system
            testConfig = nixpkgs.lib.nixosSystem {
              system = "x86_64-linux";
              specialArgs = { inherit inputs; };
              modules = [
                {
                  users.users."sab131x" = {
                    isNormalUser = true;
                  };
                  fileSystems."/" = nixpkgs.lib.mkDefault {
                    device = "none";
                    fsType = "tmpfs";
                  };
                  boot.loader.grub.devices = nixpkgs.lib.mkDefault [ "nodev" ];
                  system.stateVersion = nixpkgs.lib.mkDefault "26.05";
                }
                home-manager.nixosModules.home-manager
                {
                  home-manager = {
                    # We pass inputs once more but this time to the Home Manager
                    extraSpecialArgs = { inherit inputs; };
                    # These 2 settings tell nix to use existing packages if possible
                    useGlobalPkgs = true;
                    useUserPackages = true;
                    # That one tells where the Home Manager module is
                    users.sab131x = import homeModule;
                    backupFileExtension = "backup";
                  };
                }
              ];
            };
            # Same trick here
            drvPath = testConfig.config.system.build.toplevel.drvPath;
          in
          nixpkgs.legacyPackages.x86_64-linux.runCommand "${name}-module-check" {} ''
            echo "Home Module evaluated ${name}: ${drvPath}" > $out
          '';
        moduleForHomeCheck = name: module:
          let
            # make minimal fictional system
            testConfig = nixpkgs.lib.nixosSystem {
              system = "x86_64-linux";
              specialArgs = { inherit inputs; };
              modules = [
                module
                {
                  users.users."sab131x" = {
                    isNormalUser = true;
                  };
                  fileSystems."/" = nixpkgs.lib.mkDefault {
                    device = "none";
                    fsType = "tmpfs";
                  };
                  boot.loader.grub.devices = nixpkgs.lib.mkDefault [ "nodev" ];
                  system.stateVersion = nixpkgs.lib.mkDefault "26.05";
                }
                home-manager.nixosModules.home-manager
                {
                  home-manager = {
                    # We pass inputs once more but this time to the Home Manager
                    extraSpecialArgs = { inherit inputs; };
                    # These 2 settings tell nix to use existing packages if possible
                    useGlobalPkgs = true;
                    useUserPackages = true;
                    # That one tells where the Home Manager module is
                    users.sab131x = import ./modules/home;
                    backupFileExtension = "backup";
                  };
                }
              ];
            };
            # Same trick here
            drvPath = testConfig.config.system.build.toplevel.drvPath;
          in
          nixpkgs.legacyPackages.x86_64-linux.runCommand "${name}-module-check" {} ''
            echo "Home Module evaluated ${name}: ${drvPath}" > $out
          '';
      in {
        # Here we run our tests
        laptop = evalCheck "laptop" self.nixosConfigurations.laptop;
        workstation = evalCheck "workstation" self.nixosConfigurations.workstation;
        wsl = evalCheck "wsl" self.nixosConfigurations.wsl;
        # New Modules
        nix = moduleCheck "nix" self.nixosModules.nix;
        deploy = moduleCheck "deploy" self.nixosModules.deploy;
        kde = moduleCheck "kde" self.nixosModules.kde;
        cosmic = moduleCheck "cosmic" self.nixosModules.cosmic;
        nvidia = moduleCheck "nvidia" self.nixosModules.nvidia;
        amdgpu = moduleCheck "amdgpu" self.nixosModules.amdgpu;
        zramswap = moduleCheck "zramswap" self.nixosModules.zramswap;
        zapret2 = moduleCheck "zapret2" self.nixosModules.zapret2;
        LinOffice = moduleForHomeCheck "LinOffice" self.nixosModules.LinOffice;
      };
    };
  };
}
