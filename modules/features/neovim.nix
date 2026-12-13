{
  self,
  config,
  ...
}: {
  flake.homeModules.neovim = {
    programs.neovim = {
      enable = true;
      viAlias = true;
      vimAlias = true;
      withRuby = false;
      withPython3 = false;
    };
    xdg.configFile = {
      "nvim/init.lua".source = ../../configs/nvim/init.lua;
      "nvim/after/lsp" = {
        source = ../../configs/nvim/after/lsp;
        recursive = true;
      };
    };
  };

  flake.nixosModules.neovim = {
    home-manager.users.${config.username}.imports = [self.homeModules.neovim];
  };
}
