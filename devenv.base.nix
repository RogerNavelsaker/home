{ pkgs, lib, ... }:

{
  packages = with pkgs; [
    age
    browsh
    bun
    direnv
    firefox
    github-cli
    gnupg
    jq
    nix
    nushell
    ripgrep
    sops
    worktrunk
  ];

  env.REPOS_ROOT = lib.mkDefault "/workspace";
}
