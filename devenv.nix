{ pkgs, inputs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
  mv = inputs.multiverse.multiverse.${system}.at "d5cc6833999746cffdfe0598f7bc801a57b887a9";
  rn = inputs.nixpkgs-meta.packageSets.${system};
  # Reserve `ns` for NacoSolutions/nixpkgs once that meta-flake exists.
in
{
  imports = [ ./devenv.base.nix ];

  cachix.enable = true;
  packages = [
    mv.browsh
    mv.firefox
    mv.age
    mv.gnupg
    mv.nix
    mv.sops
    rn.nixpkg-browser-cli.default
    rn.nixpkg-mulch.default
    rn.nixpkg-seeds.default
  ];

  enterShell = ''
    export PATH="$REPOS_ROOT/scripts:$PATH"
  '';
}
