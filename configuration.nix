{ config, pkgs, ... }:
let
  utils = import ./utils.nix config;
  home-manager-config = import ./home.nix;
  tmux-nix = import ./modules/tmux.nix { inherit pkgs; };
in
{
  imports = [ # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./modules/X.nix
    ./modules/users.nix
    <home-manager/nixos>
   ];

  boot = {
    # blacklistedKernelModules = [ "nouveau" ];
    loader = {
      systemd-boot.enable = true;
      efi = {
        canTouchEfiVariables = true;
      };
      timeout = 2;
    };
    kernelModules = [
      "coretemp"
      "nct6775"
      "it87"
      # "vfio"
      # "vfio-pci"      # VFIO driver for GPU passthrough
      # "kvm-amd" "vfio-pci" "vfio" "vfio_iommu_type1" "vfio_virqfd" ];
    ];
    kernelParams = [
      # "iommu=pt"               # Enable IOMMU for passthrough (important for VFIO)
      # "amd_iommu=on"           # If you have an Intel CPU (for AMD, use amd_iommu=on)
      # "vfio-pci.ids=10de:28e0,10de:22be" # Replace with your NVIDIA GPU's PCI ID (e.g., 10de:2487 for your 4060)
      "usbcore.autosuspend=-1"
    ];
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

      packageOverrides = pkgs : {
        nixos-stable = import <nixos-stable> { config = config.nixpkgs.config; };
        nixpkgs-unstable = import <nixpkgs-unstable> { config = config.nixpkgs.config; };
        nixos-unstable-small = import <nixos-unstable-small> { config = config.nixpkgs.config; };
        nixos-cloned = import /home/vcanadi/git/nixpkgs { config = config.nixpkgs.config; };
      };
    };
    overlays = (import ./modules/systemPackages.nix pkgs).overlays;
  };

  location = {
    latitude = 46.0;
    longitude = 16.0;
  };

  security.polkit.enable = true;

  services = {

    # blueman.enable = true;
    openssh.enable = true;
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      # jack.enable = true;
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
    extraHosts = ''
      140.82.121.4 github.com
      '';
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
      extraPackages = with pkgs; [ vulkan-tools ];
      extraPackages32 = with pkgs; [ vulkan-tools  ];
    };

    # bluetooth.enable = true;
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

  home-manager.users = {
    vcanadi = home-manager-config;
    root = home-manager-config;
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
  # system.activationScripts = utils.mkActivationScriptsForUsers [ tmux-nix.tmuxp.userActivationScript ];
  system.stateVersion = "25.05";
  virtualisation = {
    # virtualbox = {
    #   host = {
    #     enable = true;
    #     # package = pkgs.nixos-stable.pkgs.virtualbox;
    #     enableHardening = false;
    #     enableKvm = true;
    #     enableExtensionPack = true;
    #     addNetworkInterface = false;
    #   };
    #   guest = {
    #     enable = true;
    #     dragAndDrop = true;
    #     clipboard = true;
    #   };
    # };

    # libvirtd = {
    #   enable = true;
    #   qemu = {
    #     ovmf.enable = true;
    #     package = pkgs.qemu_kvm;
    #   };
    # };
  };

}

