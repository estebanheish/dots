{
  flake.nixosModules.appimage = {pkgs, ...}: {
    programs.appimage = {
      enable = true;
      binfmt = true;
      package = pkgs.appimage-run.override {
        extraPkgs = pkgs:
          with pkgs; [
            libdecor
            wayland
            libxkbcommon
            libGL
            vulkan-loader
            SDL2
          ];
      };
    };
  };
}
