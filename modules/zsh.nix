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

        DISABLE_AUTO_UPDATE="false"
        DISABLE_UNTRACKED_FILES_DIRTY="true"
        bindkey "^K" history-substring-search-up
        bindkey "^J" history-substring-search-down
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
        plugins= [ "common-aliases" "git" "git-extras" "man" "systemd" "tmux" "vi-mode" "wd" "history-substring-search" "fzf" ];
      };
      shellAliases = {
        nixc = "cd /etc/nixos; vim configuration.nix";
        nixb = "cd /etc/nixos; nixos-rebuild switch";
        sc = "systemctl";
        scr = "sc restart";
        scsp = "sc stop";
        scsr = "sc start";
        ns = "nix-shell";
        tree = "tree -a -I .git";
      };
      sessionVariables = {
        VISUAL = "vim";
        EDITOR = "$VISUAL";
        HISTTIMEFORMAT="%d/%m/%y %T ";
        ALTERNATE_EDITOR = "";
        JAVA_AWT_WM_NONREPARENTING = "1";
        #XKB_DEFAULT_OPTIONS = "caps:escape,grp:rctrl_rshift_toggle,ctrl:ralt_rctrl,terminate:ctrl_alt_bksp";
        FZF_BASE = "${pkgs.fzf}/share/fzf";
        # oh-my-zsh tmux plugin wraps `tmux` and loads this file (default ~/.tmux.conf, which doesn't exist)
        ZSH_TMUX_CONFIG = "/etc/tmux.conf";
      };
    }
