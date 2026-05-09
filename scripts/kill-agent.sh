#!/bin/bash
# kill-agent.sh — agent session'ını kapat
# Kullanım: kill-agent.sh <session>  |  kill-agent.sh --all

set -e

if [ "$1" = "--all" ]; then
  for s in $(tmux list-sessions 2>/dev/null | grep "^agent-" | cut -d: -f1); do
    tmux kill-session -t "$s" 2>/dev/null && echo "kapatıldı: $s"
  done
  exit 0
fi

SESSION="$1"
[ -z "$SESSION" ] && { echo "Kullanım: kill-agent.sh <session> | --all" >&2; exit 1; }
tmux kill-session -t "$SESSION" 2>/dev/null && echo "kapatıldı: $SESSION" || echo "session yok: $SESSION"
