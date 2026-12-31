{ config, pkgs, ... }:
let
  home-manager-config = import ./home.nix;
  tmux-nix = import ./modules/tmux.nix { inherit pkgs; };
in
{
  imports = [
    ./hardware-configuration.nix
    ./machines/strix-g713.nix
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

  time.timeZone = "Europe/Zagreb";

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

