pkgs: with pkgs;
{
  systemPackages = [
    busybox
    transmission_4-gtk
    firefox
    vlc
    mpv
    pear-desktop # YT Music desktop app (built-in ad blocker)
    librecad # fast DXF viewer/editor (default for .dxf)
    tldr
    zip unzip unrar
    lxqt.pavucontrol-qt
    sysstat gotop lm_sensors vnstat lsof psutils entr dconf procps
    jq
    tig
    wget
    ack ripgrep ctags
    godot-mono
    freecad
    inkscape
    cabal2nix
    ghc
    android-tools
    guitarix
    python3
    hunspell
    hunspellDicts.en_US
    wireshark
    termshark
    claude-code
    feh
  ];
  overlays = [];
}
