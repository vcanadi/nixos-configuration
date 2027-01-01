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

        # tmuxdev <dir>...: open a tmux session with one window per directory, named
        # after them. Running it again with the same directories goes back to it.
        tmuxdev() {
            local d name key i
            local -a dirs names
            for d in "$@"; do
                if [[ ! -d $d ]]; then
                    echo "tmuxdev: not a directory: $d" >&2
                    return 1
                fi
                dirs+=("''${d:A}")
                names+=("''${''${d:A:t}:-root}")
            done
            if (( ! $#dirs )); then
                echo "usage: tmuxdev <directory>..." >&2
                return 1
            fi
            key=''${(j.:.)dirs}
            name=''${(j.+.)names}
            name=''${name//[.:]/_}               # tmux doesn't allow . and : in names
            # Name taken by other directories: use the full paths instead
            if command tmux has-session -t "=$name" 2>/dev/null &&
               [[ $(command tmux show-options -qv -t "=$name:" @tmuxdev_dirs) != $key ]]; then
                name=''${''${(j.+.)dirs}//[.:]/_}
            fi
            if ! command tmux has-session -t "=$name" 2>/dev/null; then
                command tmux new-session -d -s "$name" -c "$dirs[1]" -x "$COLUMNS" -y "$LINES" \; \
                    set-option -t "=$name:" @tmuxdev_dirs "$key" || return
                for (( i = 1; i <= $#dirs; i++ )); do
                    d=$dirs[i]
                    (( i == 1 )) || command tmux new-window -t "=$name:" -c "$d" || break
                    # One pane on the left, two stacked on the right; focus the left one.
                    # Without -t, running this inside tmux would split the current pane.
                    command tmux split-window -t "=$name:" -h -c "$d" \; \
                        split-window -t "=$name:" -v -c "$d" \; \
                        select-pane -t "=$name:" -L || break
                done
                if (( i <= $#dirs )); then       # don't leave a half-built session
                    command tmux kill-session -t "=$name"
                    return 1
                fi
                command tmux select-window -t "=$name:^"
            fi
            if [[ -n $TMUX ]]; then
                command tmux switch-client -t "=$name"
            else
                command tmux attach-session -t "=$name"
            fi
        }
        compdef _directories tmuxdev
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
        nixc = "tmuxdev /etc/nixos";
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
