{ pkgs, lib, inputs, ... }:
# Coordinator-only overlay imported by Home; repo workers import Common without it.

let
  system = pkgs.stdenv.hostPlatform.system;
  # Store-index fakes expose `.out` as a string; devenv needs a set.
  rn = lib.mapAttrs (_: p: p // { out = p; }) inputs.roger-navelsaker.nixpkgs.${system};
in
{
  packages = [
    rn.terrarium
    rn.warren
  ];
}
