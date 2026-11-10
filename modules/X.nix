{ config, pkgs, ...}:
let
  nvidia-offload = pkgs.writeShellScriptBin "nvidia-offload" ''
    export __NV_PRIME_RENDER_OFFLOAD=1
    export __NV_PRIME_RENDER_OFFLOAD_PROVIDER=NVIDIA-G0
    export __GLX_VENDOR_LIBRARY_NAME=nvidia
    export __VK_LAYER_NV_optimus=NVIDIA_only
    exec -a "$0" "$@"
  '';
in
{
  environment.systemPackages = [ ];
  hardware = {
    nvidia = {
      modesetting.enable = true;
      powerManagement.enable = false;
      powerManagement.finegrained = false;
      open = false;
      nvidiaSettings = true;
      prime = {
        offload.enable = true;
        # sync.enable = true;
        amdgpuBusId = "PCI:9:0:0";
        nvidiaBusId = "PCI:1:0:0";
      };
      # package = config.boot.kernelPackages.nvidiaPackages.stable;
    };
  };

  services = {

    libinput = {
      enable = true;
      touchpad = {
        disableWhileTyping = true;
      };
    };

    desktopManager = {
      # gnome = {
      #   enable = true;
      # };
      # plasma6 = {
      #   enable = true;
      #   enableQt5Integration = true;
      # };
    };


    displayManager = {

      # gdm = {
      #   wayland = false;
      #   enable = true;
      # };
      # defaultSession = "sway";
      # sddm = {
      #   enable = true;
      #   wayland.enable = false;
      # };
    };

    xserver = {
      enable = true;
      enableCtrlAltBackspace = true;
      autorun = true;
      dpi = 110;
      autoRepeatDelay = 220;
      autoRepeatInterval = 1000 / 90;
      # exportConfiguration = true;
      # videoDrivers = [ "amdgpu" ];
      # videoDrivers = [ "nouveau" ];
      videoDrivers = [ "nvidia" ];

      xkb = {
        options = "caps:escape,grp:rctrl_rshift_toggle,terminate:ctrl_alt_bksp";
        layout = "us2,hr2";
        extraLayouts = {
          us2 = {
            description = "us2";
            languages = [];

            symbolsFile = pkgs.writeText "symbols" ''
              xkb_symbols "us2" {
                include "us"
                key <RALT> { [ Shift_L, Shift_R] };
                key <CAPS> { [ Escape ] };
              };
            '';
          };
          hr2 = {
            description = "hr2";
            languages = [];

            symbolsFile = pkgs.writeText "symbols" ''
              xkb_symbols "hr2" {
                include "hr"
                key <RALT> { [ Shift_L, Shift_R] };
                key <CAPS> { [ Escape ] };
              };
            '';
          };
        };
      };

      # displayManager.sessionCommands = let
      #   layout = pkgs.writeText "xkb-layout" ''
      #       keycode 108 = Shift_L

      #       remove Control = Control_R
      #       keycode 105 = Control_R NoSymbol Control_R
      #       keycode 135 = Control_R NoSymbol Control_R
      #       add Control = Control_R

      #     '';
      # in "${pkgs.xorg.xmodmap}/bin/xmodmap ${layout}";

      windowManager = {

        xmonad = {
          enable = true;
          enableContribAndExtras = true;
          extraPackages = with pkgs.haskellPackages; haskellPackages:
            [ xmonad-contrib xmonad-extras xmonad xmobar conduit http-conduit ];
        };
      };

      monitorSection = ''
        Option "DPMS" "true"
      '';

      serverFlagsSection = ''
        Option "BlankTime" "0"
      '';

      serverLayoutSection = ''
        Option "StandbyTime" "120"
      '';

    };

    xserver.synaptics = {
      palmDetect = true;
      palmMinZ = 20;
    };

    picom = {
      enable = false;
      vSync = false;
      # Fading
      fade = true;
      fadeDelta = 4;
      fadeSteps = [ 0.03 0.03 ];
      # Shadows
      # shadow = false;
      # shadowOpacity = 0.6;
      # shadowOffsets = [ (-3) (-3)];
      # Transparency / Opacity
      inactiveOpacity = 0.6;
      activeOpacity = 1.0;
      # General settings
      # backend = "glx";
    };
  };
}
