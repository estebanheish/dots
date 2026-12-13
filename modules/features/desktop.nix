{
  self,
  inputs,
  config,
  ...
}: {
  flake.nixosModules.desktop = {
    pkgs,
    lib,
    ...
  }: {
    # loaded once even when several compositors import it
    key = "desktop";

    imports = [
      inputs.noctalia-greeter.nixosModules.default
      inputs.noctalia.nixosModules.default
      inputs.luciole.nixosModules.default
      self.nixosModules.i2c
      self.nixosModules.foot
      self.nixosModules.swayimg
      self.nixosModules.desktopApps
      self.nixosModules.desktopEntries
      self.nixosModules.binsInPath
      self.nixosModules.hunspell
      self.nixosModules.adwaita-dark
      self.nixosModules.handy
    ];

    services.fwupd.enable = true;

    security.polkit.enable = true;
    services.gnome.gnome-keyring.enable = true;
    services.gvfs.enable = true;

    programs.luciole.enable = true;
    xdg.mime.defaultApplications = {
      # folders
      "inode/directory" = "dev.noctalia.luciole.desktop";

      # browser
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "text/html" = "firefox.desktop";
      "application/xhtml+xml" = "firefox.desktop";

      # images
      "image/png" = "swayimg.desktop";
      "image/jpeg" = "swayimg.desktop";
      "image/gif" = "swayimg.desktop";
      "image/webp" = "swayimg.desktop";
      "image/avif" = "swayimg.desktop";
      "image/jxl" = "swayimg.desktop";
      "image/svg+xml" = "swayimg.desktop";

      # video / audio
      "video/mp4" = "mpv.desktop";
      "video/x-matroska" = "mpv.desktop";
      "video/webm" = "mpv.desktop";
      "audio/mpeg" = "mpv.desktop";
      "audio/flac" = "mpv.desktop";
      "audio/ogg" = "mpv.desktop";

      # pdf
      "application/pdf" = "org.pwmt.zathura-pdf-mupdf.desktop";

      # torrents / mail (apps from nix profile; ignored if not installed)
      "x-scheme-handler/magnet" = "org.qbittorrent.qBittorrent.desktop";
      "application/x-bittorrent" = "org.qbittorrent.qBittorrent.desktop";
      "x-scheme-handler/mailto" = "thunderbird.desktop";
    };

    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    services.logind.settings.Login = {
      IdleActionSec = "60m";
    };

    systemd.sleep.settings.Sleep = {
      HibernateDelaySec = "2h";
    };

    services.displayManager.noctalia-greeter = {
      enable = true;
      settings.keyboard = {
        layout = "us";
        variant = "colemak";
      };
    };

    programs.noctalia = {
      enable = true;
      systemd.enable = true;
      recommendedServices.enable = true;
    };

    home-manager.users.${config.username} = {config, ...}: {
      imports = [
        inputs.noctalia.homeModules.default
      ];

      home.packages = with pkgs; [
        wl-clipboard
        monaspace
        wev
        pwvucontrol
        bluetui
        wiremix
        bitwarden-cli
      ];

      home.pointerCursor = {
        enable = true;
        name = "Adwaita";
        package = pkgs.adwaita-icon-theme;
        size = lib.mkDefault 24;
        gtk.enable = true;
      };

      programs.noctalia = {
        enable = true;
        settings = ../../configs/noctalia/config.toml;
        checkConfig = true;
      };

      xdg.configFile."noctalia/templates".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dots/configs/noctalia/templates";
    };
  };
}
