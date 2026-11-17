{ pkgs, lib, inputs ? {}, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
  # Transitional fallback keeps already-importing children working until their
  # Devenv projects add the locked multiverse input. Remove after rollout.
  mv =
    if inputs ? multiverse then
      inputs.multiverse.multiverse.${system}.at "d5cc6833999746cffdfe0598f7bc801a57b887a9"
    else
      pkgs;
in
{
  packages = [
    mv.bun
    mv.direnv
    mv.git
    mv.github-cli
    mv.jq
    mv.nushell
    mv.ripgrep
    mv.worktrunk
  ];

  env.REPOS_ROOT = lib.mkDefault "/workspace";
}
