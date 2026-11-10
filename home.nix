{ config, pkgs, ... }:
let
  myNeovim = import ./modules/vim.nix;
  myZsh = import ./modules/zsh.nix;
  # myFish = import ./modules/fish.nix;
  pkgsStable = import <nixos-stable> {};
  pkgsSmall = import <nixos-unstable-small> {};
in
{
  programs = {
    home-manager = {
      enable = true;
    };
    zsh = myZsh { inherit pkgs; };
    # fish = myFish { inherit pkgs; };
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
    emacs = {
      enable = false;
      extraPackages = epkgs: with epkgs; [
        evil
        evil-org
        evil-leader

        evil-search-highlight-persist
        fzf

        helm
        helm-projectile
        helm-w3m

        lsp-mode
        lsp-ui
        lsp-haskell
        lsp-treemacs
        lsp-ivy
        flycheck
        company
        helm-lsp
        dap-mode
        haskell-mode
        agda2-mode

        neotree
        treemacs
        treemacs-evil
        tmux-pane
        undo-tree
        undo-fu
        xclip
      ];
      extraConfig = ''
        ;; Enable Evil
        (require 'evil)
        (evil-mode 1)

        ;; auto-load agda-mode for .agda and .lagda.md
        (setq auto-mode-alist
           (append
             '(("\\.agda\\'" . agda2-mode)
               ("\\.lagda.md\\'" . agda2-mode))
             auto-mode-alist))
      '';
    };
    alacritty = {
      enable =true;
      theme = "solarized_light";
      settings = {
        font = {
          normal = {
            family = "Inconsolata";
          };
          size = 9.0;
        };
      };
    };
    htop.enable = true;
    qutebrowser = {
      enable = true;
      extraConfig = builtins.readFile ./modules/qutebrowser/config.py;
      package = pkgsStable.qutebrowser.override {
          enableVulkan = false;
        };
    };
    feh.enable = true;
  };
  services = {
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
      # ".local/share/qutebrowser/greasemonkey/svg.js".text = builtins.readFile ./modules/qutebrowser/greasemonkey/svg.js;
    };

    pointerCursor = {
      package = pkgs.vanilla-dmz;
      name = "Vanilla-DMZ";
      size =64;
    };
  };
  # wayland.windowManager.sway = {
  #   enable = true;
  #   config = rec {
  #     modifier = "Mod4";
  #     terminal = "Terminator";
  #   };
  # };
}
