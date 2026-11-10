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
  environment.systemPackages = [ nvidia-offload ];
  hardware = {
    nvidia = {
      modesetting.enable = true;
      powerManagement.enable = true;
      powerManagement.finegrained = true;
      open = false;
      nvidiaSettings = true;
      prime = {
        offload.enable = true;
        amdgpuBusId = "PCI:9:0:0";
        nvidiaBusId = "PCI:1:0:0";
      };
    };
  };

  services = {

    libinput = {
      enable = true;
      touchpad = {
        disableWhileTyping = true;
      };
    };

    xserver = {
      enable = true;
      enableCtrlAltBackspace = true;
      autorun = true;
      dpi = 110;
      autoRepeatDelay = 220;
      autoRepeatInterval = 1000 / 90;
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

  };
}
