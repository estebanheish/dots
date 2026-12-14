{config, ...}: {
  flake.nixosModules.foot = {pkgs, ...}: {
    home-manager.users.${config.username} = {
      home.packages = with pkgs; [
        foot
      ];
      xdg.configFile = {
        "foot/foot.ini".source = ../../configs/foot/foot.ini;
      };
    };
  };
}
