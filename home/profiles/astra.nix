{ pkgs, inputs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;

  # waterfox-flake is broken on aarch64-darwin: its hash is hex with an "sha256-"
  # prefix (not valid SRI), the DMG is APFS (undmg can't unpack it), and the app
  # now ships Contents/MacOS/waterfox itself, so the flake's symlinks collide.
  waterfox = pkgs.wrapFirefox (inputs.waterfox.packages.${system}.waterfox-unwrapped.overrideAttrs
    (old: {
      src = pkgs.fetchurl {
        inherit (old.src) url;
        hash = "sha256-gsXO272JA+uFdVZ0aLw7lGpTg770K40jhNOeYJqbpkk=";
      };
      nativeBuildInputs = [ pkgs._7zz ];
      unpackPhase = ''
        runHook preUnpack
        7zz x -snld "$src"
        runHook postUnpack
      '';
      installPhase =
        builtins.replaceStrings
          [
            ''ln -s waterfox "$out/Applications/Waterfox.app/Contents/MacOS/waterfox"''
            ''ln -s "$out/bin/waterfox" "$out/bin/waterfox"''
          ]
          [
            ""
            ""
          ]
          old.installPhase;
    })
  ) { };
in
{
  imports = [
    ../default.nix
    ../programs/terminal/fetch.nix
    ../programs/terminal/kitty/kitty.nix
    ../programs/editors/neovim.nix
    ../programs/editors/zed.nix
    ../services/syncthing.nix
  ];

  home.username = "frank";
  home.homeDirectory = "/Users/frank";
  home.packages = with pkgs; [
    waterfox
    inputs.helium.packages.${system}.helium
    alacritty
    bat
    binsider
    colima
    devenv
    docker
    docker-compose
    drawio
    dust
    eza
    fastfetch
    fd
    feishin
    fira-code
    fzf
    ghidra
    gnupg
    halloy
    hledger
    hledger-ui
    hledger-web
    hledger-iadd
    hledger-fmt
    iina
    jujutsu
    karabiner-elements
    keepassxc
    lazygit
    lima-full
    nb
    neovim
    nh
    obsidian
    prismlauncher
    qbittorrent
    raycast
    ripgrep
    shottr
    signal-cli
    skimpdf
    starship
    thunderbird
    tldr
    whatcable
    wireshark
    yazi
    yt-dlp
    zoxide

    # langauge support
    nixd
    nixfmt
    nodejs_26
    pyright
    typst
    pwntools
    gef
    nmap
    netcat
    wget
    exiftool
  ];

  home.stateVersion = "25.05";
  programs.home-manager.enable = true;
  news.display = "silent";
}
