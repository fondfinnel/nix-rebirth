{ self, inputs, ... }: {

  # Import modules as if root of flake
  flake.nixosConfigurations.nix-solid = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      base
      nix-solid-conf
      nix-solid-hw
      ups

      bluetooth
      share-nas
      users
      gaming
      amd
      virt-manager
    ];

  };

  # Most changes for system here
  flake.nixosModules.nix-solid-conf =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {

      # TODO add pipewire rule for DAC high quality out

      networking.hostName = "nix-solid";
      nixpkgs.hostPlatform = "x86_64-linux";

      device-type = "primary";
      high-performance = true;
      headless-check = true;

      boot.kernelPackages = pkgs.linuxPackages_zen;

      hardware.keyboard.zsa.enable = true;
      hardware.keyboard.qmk.enable = true;

      stylix.base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";

      home-manager.sharedModules = [
        {

          services.mic-volume.enable = true;
          services.streamcontroller.enable = true;

          wayland.windowManager.hyprland.settings = {
            monitor = [
              # Monitors, requires specific placement or else placement is confused
              {
                # left display
                output = "desc:Samsung Electric Company S22C650";
                mode = "highres";
                position = "auto-left";
                scale = 1;
                transform = 1;
              }
              {
                # primary monitor
                output = "desc:ViewSonic Corporation XG2701 SERIES 0x01010101";
                mode = "highrr";
                position = "0x0";
                scale = 1;
              }
              {
                # right monitor
                output = "desc:Hewlett Packard HP w1907 CNN7410T6R";
                mode = "highres";
                position = "auto-right";
                scale = 1;
              }
            ];
            window_rule = [
              {
                # darktable preview / firefox pip fullscreen, right monitor
                match.title = "^(darktable - darkroom preview)";
                fullscreen = true;
                monitor = "HDMI-A-1";
              }
            ];
          };

          wayland.windowManager.hyprland.extraLuaFiles.startup.content =
            let
              sleep = "sleep 3 ; ";
            in
            ''
              hl.on("hyprland.start", function()
                      hl.exec_cmd("${sleep}${lib.getExe pkgs.thunderbird}", { workspace = "5 silent" })
                      hl.exec_cmd("${sleep}${lib.getExe pkgs.kitty} ${lib.getExe pkgs.rmpc}", { workspace = "special:magic silent" })
                      hl.exec_cmd("${sleep}${lib.getExe pkgs.vesktop} --disable-gpu", { workspace = "special:discord silent" })
                      hl.exec_cmd("${sleep}${lib.getExe pkgs.keepassxc} --minimized")
                      hl.exec_cmd("${sleep}${lib.getExe pkgs.steam} --silent")
              end)
            '';
        }
      ];

      imports = [
      ];

    };

  # Changes from hardware-configuration.nix
  flake.nixosModules.nix-solid-hw =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {

      imports = [ self.nixosModules.disko-preservation-two-disks ];

      boot.initrd.availableKernelModules = [
        "nvme"
        "ahci"
        "firewire_ohci"
        "xhci_pci"
        "usb_storage"
        "usbhid"
        "sd_mod"
        "sr_mod"
      ];
      boot.initrd.kernelModules = [ "dm-snapshot" ];
      boot.kernelModules = [ "kvm-amd" ];
      boot.extraModulePackages = [ ];

      boot.initrd.systemd.fido2.enable = true;

      preservation.enable = true;

      disko.devices.disk.main.device = "/dev/nvme1n1";
      disko.devices.disk.home.device = "/dev/nvme0n1";
      swapDevices = [
        {
          device = "/persist/var/lib/swapfile";
          # needs set for machine specific
          # error out otherwise, diff hw for diff needs
          size = 64 * 1024;
        }
      ];

      # boot.initrd.luks.devices.enc-bt = {
      #   device = "/dev/disk/by-uuid/91471cb2-e390-47ff-a8cd-8995a75a67b4";
      #   preLVM = true;
      #   allowDiscards = true;
      #   fido2.passwordLess = true;
      #   crypttabExtraOpts = [ "fido2-device=auto" ];
      # };

      #    boot.initrd.luks.devices.enc-hm = {
      #   device = "/dev/disk/by-uuid/f4fb151f-8b86-4553-aaa9-023518e537a8";
      #   preLVM = true;
      #   allowDiscards = true;
      #   fido2.passwordLess = true;
      #   crypttabExtraOpts = [ "fido2-device=auto" ];
      # };

      # fileSystems."/" =
      #   { device = "/dev/mapper/bt-root";
      #     fsType = "ext4";
      #   };

      #     fileSystems."/boot" =
      #   { device = "/dev/disk/by-uuid/5574-F849";
      #     fsType = "vfat";
      #     options = [ "fmask=0022" "dmask=0022" ];
      #   };

      #     fileSystems."/home" =
      #   { device = "/dev/mapper/hm-home";
      #     fsType = "ext4";
      #     neededForBoot = true;
      #   };

      # swapDevices = [ ];

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

    };

}
