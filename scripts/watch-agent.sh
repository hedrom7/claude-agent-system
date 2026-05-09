#!/bin/bash
# watch-agent.sh — bir agent'ın tmux ekranını yakalayıp gösterir
# Kullanım: watch-agent.sh <session-adı> [satır-sayısı]
# Tüm agent'ları listele: watch-agent.sh --list
# Tüm agent'ların son durumlarını dök: watch-agent.sh --all

set -e

if [ "$1" = "--list" ]; then
  tmux list-sessions 2>/dev/null | grep "^agent-" | cut -d: -f1
  exit 0
fi

if [ "$1" = "--all" ]; then
  for s in $(tmux list-sessions 2>/dev/null | grep "^agent-" | cut -d: -f1); do
    echo "================================================================"
    echo "=== $s"
    echo "================================================================"
    tmux capture-pane -t "$s" -p -S -50 2>/dev/null || echo "(yakalanamadı)"
    echo ""
  done
  exit 0
fi

SESSION="$1"
LINES="${2:-100}"

if [ -z "$SESSION" ]; then
  echo "Kullanım: watch-agent.sh <session> [satır] | --list | --all" >&2
  exit 1
fi

if ! tmux has-session -t "$SESSION" 2>/dev/null; then
  echo "HATA: session yok: $SESSION" >&2
  exit 1
fi

tmux capture-pane -t "$SESSION" -p -S -"$LINES"
