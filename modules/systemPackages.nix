pkgs: with pkgs;
{
  systemPackages = [
    transmission_4-gtk
    firefox
    vlc
    mpv
    tldr
    zip unzip unrar
    lxqt.pavucontrol-qt
    sysstat gotop lm_sensors vnstat lsof psutils entr dconf
    xkill autorandr xmodmap xdotool xsel xclip rofi xinput
    jq
    tig
    gitFull
    wget
    ack ripgrep ctags
    godot-mono
    freecad
    inkscape
    cabal2nix
    xmobar
    ghc
    android-tools
    virt-manager
    libvirt
    guitarix
    python3
    hunspell
    hunspellDicts.en_US
    wireshark
    termshark
    claude-code
  ];
  overlays = [];
}
