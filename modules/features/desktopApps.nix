{self, ...}: {
  flake.nixosModules.desktopApps = {
    imports = [
      self.nixosModules.mpv
      self.nixosModules.firefox
      self.nixosModules.zathura
    ];
  };
}
