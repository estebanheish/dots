{
  self,
  config,
  ...
}: {
  flake.nixosModules.niri = nixos: {
    imports = [self.nixosModules.desktop];

    programs.niri.enable = true;

    home-manager.users.${config.username} = {
      config,
      pkgs,
      ...
    }: let
      dots = "${config.home.homeDirectory}/.dots/configs/niri";
      link = config.lib.file.mkOutOfStoreSymlink;
    in {
      home.packages = [pkgs.xwayland-satellite];

      xdg.configFile = {
        "niri/config.kdl".source = link "${dots}/config.kdl";
        "niri/profile.kdl".source = link "${dots}/${nixos.config.networking.hostName}.kdl";
        "niri/extra_rules.kdl".source = link "${dots}/extra_rules.kdl";
      };
    };
  };
}
