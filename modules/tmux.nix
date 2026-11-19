{ pkgs }:
let
  b = builtins;
in
{
  tmux = {
    enable = true;
    shortcut = "a";
    keyMode = "vi";
    terminal = "xterm-256color";
    clock24 = true;
    customPaneNavigationAndResize = true;
    aggressiveResize = true;
    escapeTime = 0;
    historyLimit = 100000;
    extraConfig =
      let
        # Windows/workspace key values and their shifted values
        windows' = {
          "0" = ")";
          "1" = "!";
          "2" = "@";
          "3" = "#";
          "4" = "$";
          "5" = "%";
          "6" = "^";
          "7" = "&";
          "8" = "*";
          "9" = "(";
        };
        windows = b.attrNames windows';
        withShift = i: windows'.${i};
        mod = "M";
    in
    ''

      # Remove all bindings
        unbind -a

      # Copy/Paste
        bind p run "wl-paste -n | tmux load-buffer - ; tmux paste-buffer"
        bind -T copy-mode-vi Enter send-keys -X copy-pipe-and-cancel "wl-copy"

      # Don't rename after first command
        set -g automatic-rename on

      # Status bar
        set -g status on

      # Status bar
        set -g status-position top
        set -g status-style "bg=black,fg=white"
        set -g status-interval 2
        set -g status-left-length 30
        set -g status-right "#(cut -d ' ' -f -3 /proc/loadavg) %H:%M %d-%b-%y"

      # Status bar's window title colors
        set -g window-status-style "fg=green,bg=default"
        set -g window-status-current-style "fg=green,bg=colour240"

      # Active pane/border fg and bg
        set -g window-style "bg=#DDDDDD"
        set -g window-active-style "bg=#FFFFFF"
        set -g pane-border-style "bg=white, fg=black"
        set -g pane-active-border-style "bg=green, fg=black"
        set -g pane-border-status bottom
        # set -g pane-border-format '#{pane_title}'
        set -g pane-border-format "[#[fg=black]#{?pane_active,#[bold],} :#P: #T #[fg=default,nobold]]"

        set -g focus-events on
        set-hook -g pane-focus-out 'select-pane -P bg=colour250,fg=default'
        set-hook -g pane-focus-in 'select-pane -P bg=default,fg=default'

      # Message text
        set -g message-style "bg=colour235,fg=colour166" # base02 / orange

      # Clock
        set-window-option -g clock-mode-colour green #green
        set -g base-index 1

      # Synchronized control over multiple panes
        unbind-key s
        bind s set-window-option synchronize-panes
        set -g display-time 4000

      # When window 3 is deleted, rename windows 1,2,4 to 1,2,3
        set -g renumber-windows on

      # Manually replace prefixed commands that require two key strokes with single mod key (e.g. M-w replaces C-a + w )

        # Reload config
          bind -n ${mod}-r source-file /etc/tmux.conf \; display-message

        # Select/Swap windows
          ${b.concatStringsSep "\n" (map (i: "bind -n ${mod}-${i} select-window -t ${i}") windows)}
          ${b.concatStringsSep "\n" (map (i: "bind -n '${mod}-${withShift i}' swap-window -t ${i}") windows)}

        # Select pane
          bind -n ${mod}-h select-pane -L
          bind -n ${mod}-j select-pane -D
          bind -n ${mod}-k select-pane -U
          bind -n ${mod}-l select-pane -R

        # Create/Delete/Rename pane/window
          bind -n ${mod}-n new-window
          bind -n ${mod}-u split-window -v -c '#{pane_current_path}'
          bind -n ${mod}-o split-window -h -c '#{pane_current_path}'
          bind -n ${mod}-i split-window -vb -c '#{pane_current_path}'
          bind -n ${mod}-y split-window -hb -c '#{pane_current_path}'
          bind -n ${mod}-, command-prompt -I "#W" "rename-window -- '%%'"

        # Resize pane
          bind -n ${mod}-H resize-pane -L
          bind -n ${mod}-J resize-pane -D
          bind -n ${mod}-K resize-pane -U
          bind -n ${mod}-L resize-pane -R
          bind -n ${mod}-z resize-pane -Z

        # Swap panes
          bind -n ${mod}-U swap-pane -D
          bind -n ${mod}-I swap-pane -U

        # Detach session
          bind -n ${mod}-d detach-client

        # Copy mode
          bind -n ${mod}-[ copy-mode
          bind -n ${mod}-] paste-buffer

        # Cmd
          bind -n ${mod}-: command-prompt

      # Name windows with directory path
        set-window-option -g window-status-current-format '#[fg=white,bold] #{window_index} #[fg=green]#(echo "#{pane_current_path}" | rev | cut -d'/' -f-1 | rev) #[fg=white]|'
        set-window-option -g window-status-format         '#[fg=white,bold] #{window_index} #[fg=blue]#(echo "#{pane_current_path}" | rev | cut -d'/' -f-1 | rev) #[fg=white]|'
    '';
  };

}
