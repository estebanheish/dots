{
  self,
  inputs,
  config,
  ...
}: {
  flake.nixosModules.umbriel = nixos: {
    imports = [
      self.nixosModules.desktop
      inputs.umbriel.nixosModules.default
    ];

    programs.umbriel.enable = true;
    programs.xwayland.enable = true;

    home-manager.users.${config.username} = {config, ...}: let
      dots = "${config.home.homeDirectory}/.dots/configs/umbriel";
      link = config.lib.file.mkOutOfStoreSymlink;
    in {
      xdg.configFile = {
        "umbriel/config.toml".source = link "${dots}/config.toml";
        "umbriel/rules.toml".source = link "${dots}/rules.toml";
        "umbriel/profile.toml".source = link "${dots}/${nixos.config.networking.hostName}.toml";
      };
    };
  };
}
