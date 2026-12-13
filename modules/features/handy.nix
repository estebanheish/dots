{config, ...}: {
  flake.nixosModules.handy = {
    home-manager.users.${config.username} = {pkgs, ...}: {
      home.packages = with pkgs; [
        handy
        wtype
      ];
    };
  };
}
