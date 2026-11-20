{ pkgs, lib, inputs ? {}, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
  mv = inputs.multiverse.multiverse.${system}.at "d5cc6833999746cffdfe0598f7bc801a57b887a9";
  rn = inputs.roger-navelsaker.nixpkgs.${system};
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
    rn.mulch
    rn.seeds
    rn.terrarium
  ];

  scripts = {
    dx.exec = ''exec direnv exec "$PWD" "$@"'';
    sd.exec = ''exec seeds "$@"'';
    ml.exec = ''exec mulch "$@"'';
    tr.exec = ''exec terrarium "$@"'';
    orca.exec = ''exec /opt/stably-orca/resources/bin/orca-ide "$@"'';
  };

  env.REPOS_ROOT = lib.mkDefault "/workspace";
}
