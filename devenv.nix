{ pkgs, inputs, ... }:

{
  imports = [ ./devenv.base.nix ];

  cachix.enable = true;
  packages = [
    inputs.browser-cli.packages.${pkgs.system}.default
    inputs.mulch.packages.${pkgs.system}.default
    inputs.seeds.packages.${pkgs.system}.default
  ];

  enterShell = ''
    export PATH="$REPOS_ROOT/scripts:$PATH"
  '';
}
