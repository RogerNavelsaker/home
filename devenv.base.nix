{ pkgs, lib, ... }:

{
  packages = with pkgs; [
    bun
    direnv
    git
    github-cli
    jq
    nushell
    ripgrep
    worktrunk
  ];

  env.REPOS_ROOT = lib.mkDefault "/workspace";
}
