#!/bin/bash
# monitor-agents.sh — tüm aktif agent'ların özet durumu + done flag tespiti
# Orkestrator (LLM) tarafından her uyanışta çağrılır
#
# Çıktı:
#   AKTIF_AGENT: <n>
#   YENI_BITEN: <agent-listesi>      ← orchestrator anında bu agent'lara reality-checker spawn eder
#   sonra her aktif session için detay

set -e

SESSIONS=$(tmux list-sessions 2>/dev/null | grep "^agent-" | cut -d: -f1 || true)

# Tüm proje klasörlerinde "henüz işlenmemiş" done flag'leri ara
NEW_DONE=""
for done_flag in ~/.claude/orchestrator/*/done/*.flag; do
  [ -f "$done_flag" ] || continue
  proj=$(basename "$(dirname "$(dirname "$done_flag")")")
  agent=$(basename "$done_flag" .flag)
  # Flag işaretliyse atla (suffix .processed)
  [ -f "${done_flag}.processed" ] && continue
  NEW_DONE="${NEW_DONE}${proj}/${agent} "
done

if [ -z "$SESSIONS" ]; then
  echo "AKTIF_AGENT: 0"
  [ -n "$NEW_DONE" ] && echo "YENI_BITEN: $NEW_DONE"
  exit 0
fi

COUNT=$(echo "$SESSIONS" | wc -l | tr -d ' ')
echo "AKTIF_AGENT: $COUNT"
[ -n "$NEW_DONE" ] && echo "YENI_BITEN: $NEW_DONE"
echo ""

for s in $SESSIONS; do
  STATUS="?"
  RESULT_FILE=""
  for rf in ~/.claude/orchestrator/*/results/*.md; do
    [ -f "$rf" ] || continue
    if grep -q "session: $s" "$rf" 2>/dev/null; then
      RESULT_FILE="$rf"
      STATUS=$(grep -E "^status:" "$rf" | head -1 | awk '{print $2}')
      break
    fi
  done

  echo "================================================================"
  echo "SESSION: $s"
  echo "STATUS:  $STATUS"
  echo "RESULT:  ${RESULT_FILE:-bilinmiyor}"
  echo "----------------------------------------------------------------"
  echo "[son 12 satır ekran]"
  tmux capture-pane -t "$s" -p -S -12 2>/dev/null | sed 's/^/  /'
  echo ""
done

# YENI_BITEN'leri "processed" olarak işaretle (bir sonraki çağrıda tekrar dönmesin)
for entry in $NEW_DONE; do
  proj=${entry%/*}
  agent=${entry#*/}
  touch "$HOME/.claude/orchestrator/$proj/done/${agent}.flag.processed"
done
