{ pkgs, ... }:

{
  imports = [
    ../default.nix
    ../programs/tools/beets.nix
  ];

  home.username = "frank";
  home.homeDirectory = "/home/frank";

  home.packages = with pkgs; [
    duf
    dust
    glow
    inetutils
    lnav
    nh
    python3
    ripgrep
    yt-dlp
    wget
    beets
  ];

  home.stateVersion = "24.11";
  programs.home-manager.enable = true;
  news.display = "silent";
}
