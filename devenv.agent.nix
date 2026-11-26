{ pkgs, inputs, ... }:
# Coordinator-only overlay imported by Home; repo workers import Common without it.

let
  system = pkgs.stdenv.hostPlatform.system;
  rn = inputs.roger-navelsaker.nixpkgs.${system};
in
{
  packages = [
    rn.terrarium
    rn.warren
  ];
}
