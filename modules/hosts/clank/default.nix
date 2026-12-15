{
  self,
  inputs,
  config,
  ...
}: {
  flake.nixosModules.clank = {pkgs, ...}: {
    imports = [
      ./_hardware-configuration.nix
      inputs.nixos-hardware.nixosModules.common-cpu-amd
      inputs.nixos-hardware.nixosModules.common-gpu-amd
      inputs.nixos-hardware.nixosModules.common-pc-ssd
      inputs.home-manager.nixosModules.home-manager
      self.nixosModules.pipewire
      self.nixosModules.bluetooth

      self.nixosModules.common
      self.nixosModules.niri
      self.nixosModules.umbriel
      self.nixosModules.shell
      self.nixosModules.direnv
      self.nixosModules.llamaswap
      self.nixosModules.docker
      self.nixosModules.quickemu
      self.nixosModules.syncthing
      self.nixosModules.steam
      self.nixosModules.ssh
      self.nixosModules.wooting
      self.nixosModules.zed
      # self.nixosModules.hostsfile
      self.nixosModules.archEmulation
      self.nixosModules.cli
      self.nixosModules.development
      self.nixosModules.downloaders
      self.nixosModules.hardwareAccess
      self.nixosModules.nh
      self.nixosModules.nix-ld
      self.nixosModules.appimage
    ];

    home-manager.users.${config.username} = {
      home.stateVersion = "25.11";
      home.pointerCursor.size = 36;
      home.packages = with pkgs; [
        telegram-desktop
        spotify
        # bitwarden-desktop
        nvtop
      ];
    };

    networking.hostName = "clank";
    networking.networkmanager.enable = true;
    networking.dhcpcd.enable = false;
    networking.useDHCP = false;
    # networking.firewall = {
    #   allowedTCPPorts = [
    #     22
    #     8000
    #     8080
    #   ];
    #   allowedUDPPorts = [
    #     1900
    #   ];
    # };

    # services.tailscale.enable = true;

    services.openssh = {
      enable = true;
      settings.PasswordAuthentication = false;
    };

    boot.supportedFilesystems = ["ntfs"];
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
    # boot.kernelPackages = pkgs.linuxPackages_zen;
    boot.kernelPackages = pkgs.linuxPackages_latest;

    fileSystems."/".options = ["compress=zstd" "noatime"];
    zramSwap.enable = true;

    # sched_ext CPU scheduler tuned for latency/gaming; on any failure the
    # kernel falls back to its default scheduler on its own.
    # Switch live with `scxctl` (e.g. `scxctl switch -m gaming`, `scxctl stop`).
    services.scx-loader = {
      enable = true;
      config = {
        default_sched = "scx_lavd";
        default_mode = "Auto";
      };
    };

    # 7950X3D: V-Cache mode while a game runs under gamemode
    programs.gamemode.settings.custom = let
      x3d = mode:
        pkgs.writeShellScript "x3d-${mode}" ''
          echo ${mode} | /run/wrappers/bin/sudo ${pkgs.coreutils}/bin/tee \
            /sys/bus/platform/drivers/amd_x3d_vcache/AMDI0101:00/amd_x3d_mode
        '';
    in {
      start = "${x3d "cache"}";
      end = "${x3d "frequency"}";
    };
    system.stateVersion = "24.05";
  };

  flake.nixosConfigurations.clank = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.clank
    ];
  };
}
