{ config, pkgs, ... }:
let
  home-manager-config = import ./home.nix;
  tmux-nix = import ./modules/tmux.nix { inherit pkgs; };
in
{
  imports = [
    ./hardware-configuration.nix
    # ./modules/X.nix     # X11 + xmonad — uncomment to switch back
    ./modules/sway.nix    # Wayland + sway — comment to switch back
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
    kernelParams = [ "usbcore.autosuspend=-1" ];
    kernelPackages = pkgs.linuxPackages_latest;
    supportedFilesystems = [ "ext4" "vfat" "ntfs" ];
  };

  environment = {
    systemPackages = (import ./modules/systemPackages.nix pkgs).systemPackages;
    etc = {
      "inputrc".text = ''
        set editing-mode vim
      '';
      current-nixos-config.source = ./.;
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
      packageOverrides = pkgs : {
        nixos-stable = import <nixos-stable> { config = config.nixpkgs.config; };
        nixpkgs-unstable = import <nixpkgs-unstable> { config = config.nixpkgs.config; };
        nixos-unstable-small = import <nixos-unstable-small> { config = config.nixpkgs.config; };
        nixos-cloned = import /home/vcanadi/git/nixpkgs { config = config.nixpkgs.config; };
      };
    };
    overlays = (import ./modules/systemPackages.nix pkgs).overlays;
  };

  security.polkit.enable = true;

  services = {
    openssh.enable = true;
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
    };
  };

  powerManagement = {
    enable = true;
    cpuFreqGovernor = "performance";
  };
  system.stateVersion = "25.05";
}

