{
  self,
  config,
  ...
}: {
  flake.homeModules.broot = {
    pkgs,
    lib,
    config,
    ...
  }: {
    home.packages = [pkgs.broot];

    # programs.nushell.extraConfig = ''
    #   source ${
    #     pkgs.runCommand "broot-nushell-integration.nu"
    #     {nativeBuildInputs = [pkgs.broot];}
    #     ''
    #       broot --print-shell-function nushell \
    #         | sed 's/export def --env main/export def --env br/' \
    #         > "$out"
    #     ''
    #   }
    # '';

    xdg.configFile."broot" = {
      source = ../../configs/broot;
      recursive = true;
    };

    # conf.hjson imports skins/noctalia.hjson, which noctalia renders from the
    # wallpaper. Seed it with the 16-color skin so broot works without noctalia.
    home.activation.brootSkin = lib.hm.dag.entryAfter ["writeBoundary"] ''
      skin="${config.xdg.configHome}/broot/skins/noctalia.hjson"
      [ -e "$skin" ] || run install -m644 ${../../configs/broot/skins/native-16.hjson} "$skin"
    '';
  };

  flake.nixosModules.broot = {
    home-manager.users.${config.username}.imports = [self.homeModules.broot];
  };
}
