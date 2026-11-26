#!/usr/bin/env bash
# Run by tmux-resurrect after save: record which Claude Code session runs in each pane.
dir="${XDG_DATA_HOME:-$HOME/.local/share}/tmux/resurrect"
out="$dir/claude_sessions.txt"
tmp="$out.tmp"
mkdir -p "$dir"
: > "$tmp"
tmux list-panes -a -F '#{session_name}|#{window_index}|#{pane_index}|#{pane_pid}' |
while IFS='|' read -r sess win pane ppid; do
  ps -axo pid=,ppid=,comm= | awk -v p="$ppid" '$2==p && $3 ~ /(^|\/)claude$/ {print $1}' |
  while read -r cpid; do
    f="$HOME/.claude/sessions/$cpid.json"
    [ -f "$f" ] || continue
    sid=$(/usr/bin/python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["sessionId"])' "$f" 2>/dev/null) || continue
    printf '%s\t%s\t%s\t%s\n' "$sess" "$win" "$pane" "$sid" >> "$tmp"
  done
done
mv "$tmp" "$out"
