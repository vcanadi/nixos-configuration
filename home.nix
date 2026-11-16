{ config, pkgs, ... }:
let
  myNeovim = import ./modules/vim.nix;
  myZsh = import ./modules/zsh.nix;
  pkgsStable = import <nixos-stable> {};
in
{
  programs = {
    home-manager = {
      enable = true;
    };
    zsh = myZsh { inherit pkgs; };
    fzf = {
      enable = true;
      enableZshIntegration = true;
    };
    git = {
      enable = true;
      settings = {
        user = {
          email = "vito.canadi@gmail.com";
          name = "Vito Canadi";
        };
      };
    };
    diff-so-fancy = {
      enable = true;
      enableGitIntegration = true;
      settings = {
        changeHunkIndicators = true;
        markEmptyLines = true;
      };
    };
    terminator.enable = true;
    neovim = myNeovim { inherit pkgs; };
    alacritty = {
      enable =true;
      theme = "solarized_light";
      settings = {
        font = {
          normal = {
            family = "Inconsolata";
          };
          size = 12.0;
        };
      };
    };
    htop.enable = true;
    qutebrowser = {
      enable = true;
      extraConfig = builtins.readFile ./modules/qutebrowser/config.py;
    };
    feh.enable = true;
  };

  systemd.user.services.tmux = {
    Unit.Description = "tmux session";
    Install.WantedBy = [ "default.target" ];
    Service = {
      Type = "forking";
      ExecStart = "${pkgs.tmux}/bin/tmux new-session -d -s 0";
      ExecStop = "";
      Restart = "no";
    };
  };

  services.kanshi = {
    enable = true;
    # Profiles auto-activate when matching displays are connected.
    # Run `wlr-randr` on first boot to find your output names, then fill these in.
    # profiles = {
    #   laptop.outputs = [{ criteria = "eDP-1"; }];
    #   docked.outputs = [
    #     { criteria = "eDP-1"; position = "0,1080"; }
    #     { criteria = "HDMI-A-1"; position = "0,0"; }
    #   ];
    # };
  };

  wayland.windowManager.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    config = {
      modifier = "Mod1";
      terminal = "alacritty";
      bars = [];

      input."*" = {
        xkb_layout = "us,hr";
        xkb_options = "caps:escape,grp:rctrl_rshift_toggle";
        repeat_delay = "220";
        repeat_rate = "90";
      };

      output."*".bg = "#000000 solid_color";

      keybindings = {
        "Mod1+Return"       = "exec alacritty";
        "Mod1+Tab"          = "focus next";
        "Mod1+Shift+Tab"    = "move right";
        "Mod1+space"        = "layout toggle split tabbed";
        "Mod1+t"            = "floating toggle";
        "Mod1+s"            = "exec pavucontrol-qt";
        "Mod1+grave"        = "focus output next";
        "Mod1+Shift+grave"  = "move workspace to output next";
        "Mod1+q"            = "reload";
        "Mod4+1"            = "workspace number 1";
        "Mod4+2"            = "workspace number 2";
        "Mod4+Shift+1"      = "move container to workspace number 1";
        "Mod4+Shift+2"      = "move container to workspace number 2";
        "Print"             = "exec grim ~/downloads/screenshots/$(date +%Y-%m-%d_%H-%M-%S).png";
        "XF86MonBrightnessUp"    = "exec brightnessctl set +5%";
        "XF86MonBrightnessDown"  = "exec brightnessctl set 5%-";
        "XF86AudioMute"          = "exec pactl set-sink-mute @DEFAULT_SINK@ toggle";
        "XF86AudioLowerVolume"   = "exec pactl set-sink-volume @DEFAULT_SINK@ -4%";
        "XF86AudioRaiseVolume"   = "exec pactl set-sink-volume @DEFAULT_SINK@ +4%";
      };
    };
  };
  manual.manpages.enable = true;

  home = {
    stateVersion = "26.05";
    keyboard = {
      layout = "us,hr";
      options = [ "caps:escape" "ctrl:ralt_rctrl" ];
    };

    file =  {
      ".ghci".text = builtins.readFile ./modules/dot/.ghci;
      ".haskeline".text = builtins.readFile ./modules/dot/.haskeline;
      ".wallpaper".source = ./modules/dot/.wallpaper;
      ".xmonad/xmobar.hs".text = builtins.readFile ./modules/dot/.xmonad/xmobar.hs;
      ".xmonad/xmonad.hs".text = builtins.readFile ./modules/dot/.xmonad/xmonad.hs;
      ".fehbg".text = ''
        #!/usr/bin/env bash
        feh --bg-fill --no-fehbg ~/.wallpaper
      '';
      ".inputrc".text = ''
        set editing-mode vi
        '';
      ".local/share/qutebrowser/greasemonkey/yt.js".text = builtins.readFile ./modules/qutebrowser/greasemonkey/yt.js;
      ".local/share/qutebrowser/greasemonkey/ytmusic.js".text = builtins.readFile ./modules/qutebrowser/greasemonkey/ytmusic.js;
    };

    pointerCursor = {
      package = pkgs.vanilla-dmz;
      name = "Vanilla-DMZ";
      size =64;
    };
  };
}
