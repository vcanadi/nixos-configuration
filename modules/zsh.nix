{ pkgs }:
{
      enable = true;
      history = {
        append = true;
        extended = true;
        ignoreDups = true;
        size = 10000000;
        save = 10000000;
        share = true;
      };
      autosuggestion.enable = true;
      enableCompletion = true;
      defaultKeymap="viins";
      initContent = ''
        precmd() {
            tmp=$(mktemp ~/.zsh_history.bak.XXXXXX)
            fc -AI ~/.zsh_history.bak            # append new commands only
            awk '!seen[$0]++' ~/.zsh_history.bak > "$tmp"
            command mv "$tmp" ~/.zsh_history.bak  # ignore aliases, overwrite safely
        }
        precmd

        # call once on startup
        precmd

        DISABLE_AUTO_UPDATE="false"
        DISABLE_UNTRACKED_FILES_DIRTY="true"
        bindkey "^K" history-substring-search-up
        bindkey "^J" history-substring-search-down
        set -s escape-time 0
        PS1="$PS1<$IN_NIX_SHELL> ";
      '';
      plugins = [
        {
        name = "zsh-nix-shell";
        file = "nix-shell.plugin.zsh";
        src = pkgs.fetchFromGitHub {
            owner = "chisui";
            repo = "zsh-nix-shell";
            rev = "v0.8.0";
            sha256 = "1lzrn0n4fxfcgg65v0qhnj7wnybybqzs4adz7xsrkgmcsr0ii8b7";
          };
        }
      ];
      oh-my-zsh = {
        enable = true;
        theme = "tjkirch";
        plugins= [ "common-aliases" "fasd" "git" "git-extras" "man" "systemd" "tmux" "vi-mode" "wd" "history-substring-search" "fzf" ];
      };
      shellAliases = {
        nixc = "cd /etc/nixos; vim configuration.nix";
        nixb = "cd /etc/nixos; nixos-rebuild switch";
        sc = "systemctl";
        scr = "sc restart";
        scsp = "sc stop";
        scsr = "sc start";
        tmux= "tmux -f /etc/tmux.conf";
        em = "emacs -nw";
        myxmobar = "xmobar /home/vcanadi/.xmonad/xmobar.hs";
        ns = "nix-shell";
      };
      sessionVariables = {
        VISUAL = "vim";
        EDITOR = "$VISUAL";
        HISTTIMEFORMAT="%d/%m/%y %T ";
        KEYBOARD_DELAY = "185";
        KEYBOARD_RATE = "100";
        ALTERNATE_EDITOR = "";
        WINDOW_MANAGER = "xmonad";
        JAVA_AWT_WM_NONREPARENTING = "1";
        #XKB_DEFAULT_OPTIONS = "caps:escape,grp:rctrl_rshift_toggle,ctrl:ralt_rctrl,terminate:ctrl_alt_bksp";
        PS1 = "$PS1<$IN_NIX_SHELL> ";
        FZF_BASE = "${pkgs.fzf}/share/fzf";
      };
    }
