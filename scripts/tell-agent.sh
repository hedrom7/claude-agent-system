#!/bin/bash
# tell-agent.sh — bir agent'a mesaj/cevap gönderir (tmux send-keys)
# Kullanım: tell-agent.sh <session-adı> "<mesaj>"
#         tell-agent.sh <session-adı> --enter   (sadece Enter gönder)
#         tell-agent.sh <session-adı> --esc     (Escape — iptal)
#         tell-agent.sh <session-adı> --ctrl-c  (Ctrl+C — durdur)

set -e

SESSION="$1"
MSG="$2"

if [ -z "$SESSION" ] || [ -z "$MSG" ]; then
  echo "Kullanım: tell-agent.sh <session> \"<mesaj>\" | --enter | --esc | --ctrl-c" >&2
  exit 1
fi

if ! tmux has-session -t "$SESSION" 2>/dev/null; then
  echo "HATA: session yok: $SESSION" >&2
  exit 1
fi

case "$MSG" in
  --enter)   tmux send-keys -t "$SESSION" Enter ;;
  --esc)     tmux send-keys -t "$SESSION" Escape ;;
  --ctrl-c)  tmux send-keys -t "$SESSION" C-c ;;
  *)         tmux send-keys -t "$SESSION" "$MSG" Enter ;;
esac

echo "✓ gönderildi → $SESSION: $MSG"
