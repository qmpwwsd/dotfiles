#!/usr/bin/env bash

# TokyoNight colors for Tmux

set -g mode-style "fg=#7aa2f7,bg=#3b4261"

set -g message-style "fg=#7aa2f7,bg=#3b4261"
set -g message-command-style "fg=#7aa2f7,bg=#3b4261"

set -g pane-border-style "fg=#3b4261"
set -g pane-active-border-style "fg=#7aa2f7"

set -g status "on"
set -g status-justify "left"

# Status bar: rounded pills on the terminal's own background, so it blends
# into the window edge. The Zellij bar (zellij/layouts) looks the same.
set -g status-style "fg=#828bb8,bg=default"

set -g status-left-length "50"
set -g status-right-length "80"
set -g status-left-style NONE
set -g status-right-style NONE

set -g status-left "#[fg=#7aa2f7]#[fg=#15161e,bg=#7aa2f7,bold] #S#[fg=#7aa2f7,bg=default,nobold] "
set -g status-right "#{?client_prefix,#[fg=#e0af68]#[fg=#15161e]#[bg=#e0af68]#[bold]prefix#[fg=#e0af68]#[bg=default]#[nobold] ,}#{?pane_in_mode,#[fg=#9ece6a]#[fg=#15161e]#[bg=#9ece6a]#[bold]copy#[fg=#9ece6a]#[bg=default]#[nobold] ,} #[fg=#828bb8]%a %d %b  #[fg=#3b4261]#[fg=#7aa2f7,bg=#3b4261] #[fg=#c0caf5]%H:%M#[fg=#3b4261,bg=default]"

# A window that only has the computer's name shows its folder instead
setw -g window-status-activity-style "fg=#c0caf5,bg=default"
setw -g window-status-bell-style "fg=#c0caf5,bg=default"
setw -g window-status-separator ""
setw -g window-status-current-style "none" # tmux underlines the active one by default
setw -g window-status-style "NONE,fg=#828bb8,bg=default"
setw -g window-status-format "  #I #{?#{||:#{==:#W,#H},#{==:#W,#h}},#{b:pane_current_path},#W}#{?window_bell_flag, #[fg=#f7768e]●,}#{?window_zoomed_flag, #[fg=#e0af68],}  "
setw -g window-status-current-format " #[fg=#3b4261]#[fg=#7aa2f7,bg=#3b4261,bold]#I #[fg=#c0caf5]#{?#{||:#{==:#W,#H},#{==:#W,#h}},#{b:pane_current_path},#W}#{?window_bell_flag, #[fg=#f7768e]●,}#{?window_zoomed_flag, #[fg=#e0af68],}#[fg=#3b4261,bg=default,nobold] "
