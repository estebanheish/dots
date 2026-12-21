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

    # Maple Mono NF for terminal/code (nerd icons included), Space Grotesk for UI
    fonts = {
      packages = [
        pkgs.maple-mono.NF
        (pkgs.google-fonts.override {fonts = ["SpaceGrotesk"];})
      ];
      fontconfig.defaultFonts = {
        monospace = ["Maple Mono NF"];
        sansSerif = ["Space Grotesk"];
      };
    };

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
      # newer shared-mime-info names mkv "video/matroska"; keep the old x- alias too
      "video/matroska" = "mpv.desktop";
      "video/x-matroska" = "mpv.desktop";
      "video/webm" = "mpv.desktop";
      "video/quicktime" = "mpv.desktop";
      "video/x-msvideo" = "mpv.desktop";
      "video/mpeg" = "mpv.desktop";
      "video/mp2t" = "mpv.desktop";
      "audio/mpeg" = "mpv.desktop";
      "audio/flac" = "mpv.desktop";
      "audio/ogg" = "mpv.desktop";
      "audio/opus" = "mpv.desktop";
      "audio/x-opus+ogg" = "mpv.desktop";
      "audio/vnd.wave" = "mpv.desktop";
      "audio/mp4" = "mpv.desktop";
      "audio/aac" = "mpv.desktop";
      "audio/wav" = "mpv.desktop";
      "audio/x-wav" = "mpv.desktop";
      "audio/matroska" = "mpv.desktop";

      # pdf
      "application/pdf" = "org.pwmt.zathura-pdf-mupdf.desktop";

      # torrents / mail (apps from nix profile; ignored if not installed)
      "x-scheme-handler/magnet" = "org.qbittorrent.qBittorrent.desktop";
      "application/x-bittorrent" = "org.qbittorrent.qBittorrent.desktop";
      "x-scheme-handler/mailto" = "thunderbird.desktop";
    };

    environment.sessionVariables.NIXOS_OZONE_WL = "1";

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

    home-manager.users.${config.username} = {
      config,
      lib,
      ...
    }: {
      imports = [
        inputs.noctalia.homeModules.default
      ];

      # Pre-rendered noctalia outputs for the default wallpaper (configs/noctalia/seed.sh).
      # Copied only when missing, as real files, so noctalia can overwrite them later:
      # a fresh machine gets working colors before noctalia ever runs.
      home.activation.noctaliaSeed = lib.hm.dag.entryAfter ["writeBoundary"] ''
        seed=${../../configs/noctalia/seed}
        shopt -s globstar nullglob dotglob
        for src in "$seed"/**; do
          [ -f "$src" ] || continue
          dest="${config.xdg.configHome}/''${src#"$seed"/}"
          [ -e "$dest" ] || run install -Dm644 "$src" "$dest"
        done
      '';

      home.packages = with pkgs; [
        wl-clipboard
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
