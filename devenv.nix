{ pkgs, inputs, ... }:

{
  imports = [ ./devenv.base.nix ];

  cachix.enable = true;
  packages = [
    pkgs.browsh
    pkgs.firefox
    pkgs.age
    pkgs.gnupg
    pkgs.nix
    pkgs.sops
    inputs.nixpkgs-meta.packageSets.${pkgs.system}.nixpkg-browser-cli.default
    inputs.nixpkgs-meta.packageSets.${pkgs.system}.nixpkg-mulch.default
    inputs.nixpkgs-meta.packageSets.${pkgs.system}.nixpkg-seeds.default
  ];

  enterShell = ''
    export PATH="$REPOS_ROOT/scripts:$PATH"
  '';
}
