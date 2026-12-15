{
  self,
  config,
  inputs,
  ...
}: {
  flake.nixosModules.wololo = {pkgs, ...}: {
    imports = with inputs.nixos-raspberrypi.nixosModules; [
      raspberry-pi-5.base
      raspberry-pi-5.bluetooth

      inputs.home-manager-rpi.nixosModules.home-manager
      inputs.disko-rpi.nixosModules.disko
      ./_disko-nvme.nix

      self.nixosModules.common
      self.nixosModules.shell
      self.nixosModules.cli
      self.nixosModules.downloaders
      self.nixosModules.nh
    ];

    environment.systemPackages = with pkgs; [
      raspberrypi-eeprom
    ];

    # external usb HDD
    # systemd.tmpfiles.rules = [
    #   "d /mnt/data 0755 ${config.username} users - -"
    # ];
    # fileSystems."/mnt/data" = {
    #   device = "/dev/disk/by-uuid/1676deb4-b5d6-4b86-b210-57993ed20bf9";
    #   fsType = "ext4";
    #   options = [
    #     "nofail"
    #     "x-systemd.automount"
    #     "x-systemd.idle-timeout=10min"
    #     "defaults"
    #     "users"
    #     "noatime"
    #   ];
    # };

    # boot.loader.raspberryPi.enable = true;
    boot.loader.raspberry-pi.bootloader = "kernel";

    networking = {
      hostName = "wololo";
      useDHCP = false;
      interfaces = {
        wlan0.useDHCP = true;
        end0.useDHCP = true;
      };
      wireless.iwd.enable = true;
    };

    services.openssh = {
      enable = true;
      # settings.PasswordAuthentication = false;
    };

    system.stateVersion = "25.11";
    # home-manager.users.${config.username}.home.stateVersion = "25.11";
    home-manager.users.${config.username}.home = {
      stateVersion = "25.11";
      packages = [pkgs.cowsay pkgs.lazygit];
    };

    users.groups.data = {};
    users.users.${config.username}.extraGroups = ["data"];

    systemd.tmpfiles.rules = [
      "d /data             2775 ${config.username} data - -"
      "d /data/hdd         2775 ${config.username} data - -"
      "d /data/downloads   2775 ${config.username} data - -"
      "d /data/movies      2775 ${config.username} data - -"
      "d /data/tvshows     2775 ${config.username} data - -"
      "d /data/audiobooks  2775 ${config.username} data - -"
      "d /data/podcasts    2775 ${config.username} data - -"
    ];

    fileSystems."/data/hdd" = {
      device = "/dev/disk/by-uuid/81ba0469-d0ee-4a56-8f26-960916eef6fc";
      fsType = "ext4";
      options = [
        "nofail"
        "defaults"
        "x-systemd.automount"
        "x-systemd.idle-timeout=10min"
        "noatime"
      ];
    };

    services.audiobookshelf = {
      enable = true;
      port = 1778;
      host = "0.0.0.0";
      openFirewall = true;
      group = "data";
    };

    services.qbittorrent = {
      enable = true;
      openFirewall = true;
      group = "data";
    };

    # Web UI on :8096. The Pi 5 has no hardware video encoder, so transcoding is
    # software only and slow: clients should direct play.
    services.jellyfin = {
      enable = true;
      openFirewall = true;
      group = "data";
    };

    # Shared with a friend for jellyfin; the tailnet policy limits shares to :8096.
    services.tailscale = {
      enable = true;
      openFirewall = true;
    };

    users.users.minidlna.extraGroups = ["data"];
    services.minidlna = {
      enable = true;
      openFirewall = true;
      settings = {
        friendly_name = "wololo minidlna";
        inotify = "yes";
        media_dir = [
          "V,/data/movies"
          "V,/data/tvshows"
          "V,/data/hdd/tvshows"
          "V,/data/hdd/movies"
        ];
      };
    };
  };

  flake.nixosConfigurations.wololo = inputs.nixos-raspberrypi.lib.nixosSystem {
    modules = [
      self.nixosModules.wololo
    ];
  };
}
