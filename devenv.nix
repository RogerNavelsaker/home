{ pkgs, inputs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
  mv = inputs.multiverse.multiverse.${system}.at "d5cc6833999746cffdfe0598f7bc801a57b887a9";
  # Reserve `ns` for NacoSolutions/nixpkgs once that meta-flake exists.
in
{
  imports = [ ./devenv.agent.nix ];

  cachix.enable = true;
  packages = [
    mv.browsh
    mv.age
    mv.gnupg
    mv.nix
    mv.sops
  ];
}
