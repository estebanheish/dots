{
  self,
  inputs,
  ...
}: let
  mkShellHome = system:
    inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = inputs.nixpkgs.legacyPackages.${system};
      modules = [
        self.homeModules.shell
        self.homeModules.cli
        self.homeModules.git
        {
          home.username = builtins.getEnv "USER";
          home.homeDirectory = builtins.getEnv "HOME";
          home.stateVersion = "25.11";
          programs.home-manager.enable = true;
        }
      ];
    };
in {
  flake.homeConfigurations = {
    shell = mkShellHome "x86_64-linux";
    shell-aarch64 = mkShellHome "aarch64-linux";
  };
}
