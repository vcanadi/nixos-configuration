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
