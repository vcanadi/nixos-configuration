{ config, pkgs, ... }:
let
  home-manager-config = import ./home.nix;
  tmux-nix = import ./modules/tmux.nix { inherit pkgs; };
in
{
  imports = [
    ./hardware-configuration.nix
    ./modules/sway.nix
    ./modules/users.nix
    <home-manager/nixos>
  ];

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi = {
        canTouchEfiVariables = true;
      };
      timeout = 2;
    };
    kernelPackages = pkgs.linuxPackages_latest;
    supportedFilesystems = [ "ext4" "vfat" "ntfs" ];
  };

  environment = {
    systemPackages = (import ./modules/systemPackages.nix pkgs).systemPackages;
    etc = {
      "inputrc".text = ''
        set editing-mode vi
      '';
      current-nixos-config.source = pkgs.lib.cleanSource ./.;
    };
  };

  swapDevices = [{
    device = "/swapfile";
    size = 32 * 1024;
  }];

  nixpkgs = {
    config = {
      android_sdk.accept_license = true;
      allowUnfree = true;

      permittedInsecurePackages = [ "qutebrowser-3.7.0" ];
    };
    overlays = (import ./modules/systemPackages.nix pkgs).overlays;
  };

  security.polkit.enable = true;
  # Lets PipeWire get realtime scheduling (avoids audio underruns/dropouts)
  security.rtkit.enable = true;

  services = {
    openssh.enable = false;

    # AMD audio coprocessor (1022:15e2) and HD Audio controller (1022:15e3) share
    # firmware power gating; resuming them in parallel after s2idle hangs the HDA
    # controller ("CORB reset timeout, CORBRP = 65535", no sound until reboot).
    # Make them suspend/resume sequentially, as the upstream PCI quirk does:
    # https://patchew.org/linux/20260606204547.11945-1-david.glushkov@sntiq.com/
    udev.extraRules = ''
      ACTION=="add|change", SUBSYSTEM=="pci", ATTR{vendor}=="0x1022", ATTR{device}=="0x15e2|0x15e3", ATTR{power/async}="disabled"

      # The ASMedia USB controller behind the USB-C port doesn't wake from runtime
      # suspend when something is plugged in: the port sees a partner, but the
      # device never enumerates (e.g. USB-C headphones). Keep it powered.
      ACTION=="add|change", SUBSYSTEM=="pci", ATTR{vendor}=="0x1b21", ATTR{device}=="0x242c", ATTR{power/control}="on"
    '';
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
    printing = {
      enable = true;
      drivers = [ pkgs.gutenprint ];
    };

    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };
  };

  networking = {
    networkmanager.enable = true;
  };

  programs = {
    zsh.enable = true;
    tmux = tmux-nix.tmux;
    gnupg.agent.enable = true;
    steam = {
      enable=true;
      extraPackages = [ pkgs.vulkan-tools ] ;
    };
  };

  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    graphics = {
      enable = true;
      enable32Bit = true;
    };

    printers = {
      ensureDefaultPrinter = null;
    };

    keyboard.qmk.enable = true;
  };

  time = {
    hardwareClockInLocalTime = true;
    timeZone = "Europe/Zagreb";
  };

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      source-code-pro
      inconsolata
      terminus_font
      ibm-plex
    ];
  };

  console = {
    font = "lat9w-12";
    useXkbConfig = true;
  };

  home-manager = {
    useGlobalPkgs = true;
    users = {
      vcanadi = home-manager-config;
      root = home-manager-config;
    };
  };

  nix = {
    settings = {
      trusted-users = [ "vcanadi" ];
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
    };
  };

  powerManagement = {
    enable = true;
    cpuFreqGovernor = "performance";
  };
  system.stateVersion = "25.05";
}

