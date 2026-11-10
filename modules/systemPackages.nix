pkgs: with pkgs;
let overlay = final: prev: rec {
        # qutebrowserovr = prev.qutebrowser.overrideAttrs (prev: {
        #   version = "git";
        #   src = pkgs.fetchFromGitHub {
        #     owner = "qutebrowser";
        #     repo = "qutebrowser";
        #     rev = "479d8f4fd82b042627d2e6b7e9ffacdcf32b7a6f";
        #     sha256 = "";

        #   };
        # });

  };
  pkgsClone = import /home/vcanadi/git/nixpkgs {};
  in
{
  systemPackages = [
  # Torrent
    transmission_4-gtk

    firefox

  # Media player
    vlc
    mpv

  # Misc
    tldr
    zip unzip unrar
    lxqt.pavucontrol-qt
    sysstat gotop lm_sensors vnstat lsof psutils entr dconf
    xkill autorandr xmodmap xdotool xsel xclip rofi xinput
    jq
    tig
    gitFull
    wget

  # Docs
    # llpp

  # Vim deps
    ack ripgrep ctags
    # nodejs

  # Haskell

  # Games
    godot-mono

  # 3d
    freecad
    inkscape

  # Nix
    cabal2nix

  # Arduino
    # arduino-cli

    xmobar
    ghc

  # Android
    # android-studio
    # jre
    android-tools
    # apksigner

  # Virtualization
    virt-manager
    # qemu
    libvirt
    # looking-glass-client
    # virtio-win
    # OVMFFull
    # edk2
    # edk2-uefi-shell
    # docker

    # GPU
    # vulkan-tools
    # vulkan-loader
    # glxinfo

  # Guitar
   guitarix

   python3

   hunspell
   hunspellDicts.en_US

   wireshark
   termshark
  ];
  overlays = [overlay];
}
