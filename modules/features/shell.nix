{
  self,
  inputs,
  config,
  ...
}: {
  flake.homeModules.shell = {
    imports = [
      self.homeModules.nushell
      self.homeModules.yazi
      self.homeModules.broot
      self.homeModules.neovim
      inputs.nix-index-database.homeModules.nix-index
    ];

    programs.nix-index-database.comma.enable = true;
  };

  flake.nixosModules.shell = {
    home-manager.users.${config.username}.imports = [self.homeModules.shell];
  };
}
