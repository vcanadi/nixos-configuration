{ config, pkgs, ... }:
let
  myNeovim = import ./modules/vim.nix;
  myZsh = import ./modules/zsh.nix;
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

  programs.waybar = {
    enable = true;
    settings = [{
      position = "bottom";
      height = 24;
      "modules-left"   = [ "sway/workspaces" "disk" "custom/cpu-cores" "cpu" "memory" ];
      "modules-center" = [];
      "modules-right"  = [ "sway/language" "clock" ];
      "clock" = {
        format = "{:%b %d %a %H:%M}";
      };
      "cpu" = {
        format = "🧠 {usage}%";
        interval = 2;
      };
      "memory" = {
        format = "🐏 {used:.1f}G";
        interval = 5;
      };
      "custom/cpu-cores" = {
        exec = "~/.local/bin/waybar-cpu-cores";
        interval = 2;
        format = "{}";
      };
      "disk" = {
        format = "disk {used}/{total}";
        interval = 30;
      };
      "sway/language" = {
        format = "{short}";
      };
    }];
    style = ''
      * { font-family: Inconsolata; font-size: 22px; min-height: 0; }
      window#waybar { background: #000000; color: #cccccc; border-top: 1px solid #333333; }
      #workspaces button { padding: 0 8px; color: #666666; border: none; border-radius: 0; background: transparent; }
      #workspaces button.focused { color: #ffffff; }
      #clock, #cpu, #memory, #language, #disk { padding: 0 12px; color: #cccccc; }
      #custom-cpu-cores { padding: 0 12px; letter-spacing: 1px; }
      #workspaces { margin-right: 8px; }
    '';
  };

  wayland.windowManager.sway = {
    enable = true;
    checkConfig = false;
    wrapperFeatures.gtk = true;
    config = {
      modifier = "Mod1";
      terminal = "alacritty";
      bars = [];
      startup = [
        { command = "pkill waybar; waybar"; always = true; }
        { command = "~/.local/bin/sway-dim-inactive"; always = true; }
      ];

      colors = {
        focused = {
          border = "#2e7d32"; background = "#2e7d32"; text = "#ffffff";
          indicator = "#66bb6a"; childBorder = "#2e7d32";
        };
        focusedInactive = {
          border = "#1b4d1f"; background = "#1b4d1f"; text = "#cccccc";
          indicator = "#1b4d1f"; childBorder = "#1b4d1f";
        };
        unfocused = {
          border = "#222222"; background = "#222222"; text = "#888888";
          indicator = "#222222"; childBorder = "#222222";
        };
      };

      focus.wrapping = "yes";
      focus.followMouse = false;

      input."*" = {
        xkb_layout = "vcanadi(us),vcanadi(hr)";
        xkb_options = "caps:escape,grp:rctrl_rshift_toggle,ctrl:menu_rctrl";
        repeat_delay = "220";
        repeat_rate = "90";
      };

      output = {
        "*"        = { bg = "#000000 solid_color"; };
        "DP-2"  = { position = "0 0"; };
        "eDP-2" = { position = "0 1600"; };
      };

      keybindings = {
        "Mod1+Return"       = "exec alacritty";
        "Mod1+Tab"          = "exec ~/.local/bin/sway-cycle-focus next";
        "Mod1+Shift+Tab"    = "exec ~/.local/bin/sway-cycle-focus next swap";
        "Mod1+space"        = "layout toggle split tabbed";
        "Mod1+t"            = "floating toggle";
        "Mod1+s"            = "exec pavucontrol-qt";
        "Mod4+grave"        = "exec ~/.local/bin/sway-cycle-output";
        "Mod1+grave"        = "exec ~/.local/bin/sway-cycle-output";
        "Mod1+Shift+grave"  = "move workspace to output next";
        "Mod1+q"            = "reload";
        "Mod4+r"            = "exec ~/.local/bin/display-toggle";
        "Mod4+Shift+comma"  = "resize shrink width 80 px";
        "Mod4+Shift+period" = "resize grow width 80 px";
        "Mod1+p"            = "exec bemenu-run -p '' --nb '#000000' --nf '#cccccc' --fb '#000000' --ff '#ffffff' --hb '#222222' --hf '#ffffff' --fn 'Inconsolata 16' -l 10";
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
    file =  {
      ".ghci".text = builtins.readFile ./modules/dot/.ghci;
      ".haskeline".text = builtins.readFile ./modules/dot/.haskeline;
      ".inputrc".text = ''
        set editing-mode vi
        '';
      ".local/bin/waybar-cpu-cores" = {
        executable = true;
        text = builtins.readFile ./modules/dot/.local/bin/waybar-cpu-cores;
      };
      ".local/bin/display-toggle" = {
        executable = true;
        text = builtins.readFile ./modules/dot/.local/bin/display-toggle;
      };
      ".local/bin/sway-cycle-focus" = {
        executable = true;
        text = builtins.readFile ./modules/dot/.local/bin/sway-cycle-focus;
      };
      ".local/bin/sway-cycle-output" = {
        executable = true;
        text = builtins.readFile ./modules/dot/.local/bin/sway-cycle-output;
      };
      ".local/bin/sway-dim-inactive" = {
        executable = true;
        text = builtins.readFile ./modules/dot/.local/bin/sway-dim-inactive;
      };

      ".config/xkb/symbols/vcanadi".text = ''
        xkb_symbols "us" {
          include "us"
          key <RALT> { [ Shift_L, Shift_R ] };
        };
        xkb_symbols "hr" {
          include "hr"
          key <RALT> { [ Shift_L, Shift_R ] };
        };
      '';

      ".local/share/qutebrowser/greasemonkey/yt.js".text = builtins.readFile ./modules/qutebrowser/greasemonkey/yt.js;
      ".local/share/qutebrowser/greasemonkey/ytmusic.js".text = builtins.readFile ./modules/qutebrowser/greasemonkey/ytmusic.js;
    };

    pointerCursor = {
      enable = true;
      package = pkgs.vanilla-dmz;
      name = "Vanilla-DMZ";
      size =64;
    };
  };
}
