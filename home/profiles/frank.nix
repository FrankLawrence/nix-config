{ pkgs, ... }:

{
  imports = [
    ../default.nix
    # ../desktop.nix
  ];

  home.username = "frank";
  home.homeDirectory = "/home/frank";
  home.packages = with pkgs; [
    blender-hip
    burpsuite
    caligula
    cmatrix
    cryfs
    darktable
    davinci-resolve
    delve
    digikam
    discord
    drawio
    duf
    dust
    emacs
    fahclient
    feishin
    fira-code
    foliate
    fselect
    gaphor
    gdb
    ghidra
    gimp
    glow
    gnupg
    gpg-tui
    grim
    heroic
    hieroglyphic
    hl-log-viewer
    hledger
    hledger-fmt
    hledger-ui
    hledger-utils
    hyprshot
    inetutils
    inkscape
    jujutsu
    keepassxc
    lazyjournal
    librewolf
    lnav
    localsend
    lolcat
    lua-language-server
    mindustry
    navi
    nb
    neofetch
    nh
    obsidian
    ollama-rocm
    pcsx2
    picard
    pinentry-curses
    postman
    qbittorrent
    qemu
    ratune
    readest
    rustnet
    signal-cli
    signal-desktop
    spotify
    starship
    steam
    superfile
    tailscale
    thunderbird
    tor
    tor-browser
    typst
    vlc
    vscodium
    wireshark
    yt-dlp
  ];

  home.stateVersion = "25.05";
  programs.home-manager.enable = true;
  news.display = "silent";
}
