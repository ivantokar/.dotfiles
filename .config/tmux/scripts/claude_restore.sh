#!/usr/bin/env bash
# Run by tmux-resurrect after restore: resume Claude Code sessions in their panes.
out="${XDG_DATA_HOME:-$HOME/.local/share}/tmux/resurrect/claude_sessions.txt"
[ -f "$out" ] || exit 0
sleep 1
while IFS=$'\t' read -r sess win pane sid; do
  t="$sess:$win.$pane"
  cmd=$(tmux display-message -p -t "$t" '#{pane_current_command}' 2>/dev/null) || continue
  case "$cmd" in zsh|bash|fish|sh) tmux send-keys -t "$t" "claude --resume $sid" Enter ;; esac
done < "$out"
