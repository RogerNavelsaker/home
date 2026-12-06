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

  # Resolved from the devenv root so script edits apply without a rebuild.
  scripts.devenv-update-pr.exec = ''
    exec "$DEVENV_ROOT/scripts/devenv-update-pr.sh" "$@"
  '';
}
