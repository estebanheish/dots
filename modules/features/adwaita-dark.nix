{config, ...}: {
  # Dark GTK/Qt whose colors come from noctalia's builtin gtk3/gtk4/qt templates
  # (wallpaper palette). Without noctalia it is plain adw-gtk3-dark / Fusion.
  flake.nixosModules.adwaita-dark = {
    home-manager.users.${config.username} = {
      pkgs,
      config,
      ...
    }: let
      # noctalia writes gtk-{3,4}.0/noctalia.css; its apply.sh sees this import
      # already present and leaves the (read-only) gtk.css alone.
      importNoctalia = ''@import url("noctalia.css");'';
      qtctSettings = qtct: {
        Appearance = {
          style = "Fusion";
          custom_palette = true;
          color_scheme_path = "${config.xdg.configHome}/${qtct}/colors/noctalia.conf";
        };
        Fonts = {
          general = ''"Space Grotesk,11"'';
          fixed = ''"Maple Mono NF,11"'';
        };
      };
    in {
      dconf.settings = {
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
        };
      };
      gtk = {
        enable = true;
        theme = {
          name = "adw-gtk3-dark";
          package = pkgs.adw-gtk3;
        };
        font = {
          name = "Space Grotesk";
          size = 11;
        };
        gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
        gtk4.extraConfig.gtk-application-prefer-dark-theme = 1;
        gtk4.theme = null;
        gtk3.extraCss = importNoctalia;
        gtk4.extraCss = importNoctalia;
      };

      qt = {
        enable = true;
        platformTheme.name = "qtct";
        style.name = "Fusion";
        qt5ctSettings = qtctSettings "qt5ct";
        qt6ctSettings = qtctSettings "qt6ct";
      };
    };
  };
}
