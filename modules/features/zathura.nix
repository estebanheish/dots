{config, ...}: {
  flake.nixosModules.zathura = {
    home-manager.users.${config.username} = {pkgs, ...}: {
      programs.zathura = {
        enable = true;
        options = {
          font = "Maple Mono NF 14";
          recolor = "true";
          render-loading = "true";
          statusbar-home-tilde = "true";
          selection-clipboard = "clipboard";
        };
        extraConfig = "include noctaliarc";
      };
    };
  };
}
