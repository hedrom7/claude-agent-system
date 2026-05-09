#!/bin/bash
# check-agents.sh — Agent sonuçlarını proje bazında kontrol eder
# Kullanım:
#   check-agents.sh                          → mevcut projenin tüm agent durumları
#   check-agents.sh <agent-adı>              → mevcut projede tek agent sonucu
#   check-agents.sh --project <slug>         → belirli projenin tüm agent durumları
#   check-agents.sh --all                    → tüm projelerin özeti

BASE_DIR="$HOME/.claude/orchestrator"

# Mevcut dizinden proje slug'ı üret
current_slug() {
  basename "$(pwd)" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/--*/-/g' | sed 's/^-//;s/-$//'
}

case "$1" in
  --all)
    # Tüm projeler
    echo "=== Tüm Proje Agent Durumları ==="
    for proj_dir in "$BASE_DIR"/*/; do
      [ -d "$proj_dir/results" ] || continue
      proj=$(basename "$proj_dir")
      echo ""
      echo "📁 $proj"
      for f in "$proj_dir/results"/*.md; do
        [ -f "$f" ] || continue
        agent=$(basename "$f" .md)
        status=$(grep "^status:" "$f" 2>/dev/null | head -1 | awk '{print $2}')
        summary=$(grep "^özet:" "$f" 2>/dev/null | head -1 | sed 's/^özet: //')
        printf "  [%-12s] %s — %s\n" "${status:-BILINMIYOR}" "$agent" "$summary"
      done
    done
    ;;

  --project)
    PROJECT_SLUG="$2"
    RESULTS_DIR="$BASE_DIR/$PROJECT_SLUG/results"
    echo "=== [$PROJECT_SLUG] Agent Durumları ==="
    for f in "$RESULTS_DIR"/*.md; do
      [ -f "$f" ] || continue
      agent=$(basename "$f" .md)
      status=$(grep "^status:" "$f" 2>/dev/null | head -1 | awk '{print $2}')
      echo "[$status] $agent"
    done
    ;;

  "")
    # Mevcut proje
    SLUG=$(current_slug)
    RESULTS_DIR="$BASE_DIR/$SLUG/results"
    if [ ! -d "$RESULTS_DIR" ]; then
      echo "[$SLUG] Henüz agent sonucu yok."
      exit 0
    fi
    echo "=== [$SLUG] Agent Durumları ==="
    for f in "$RESULTS_DIR"/*.md; do
      [ -f "$f" ] || continue
      agent=$(basename "$f" .md)
      status=$(grep "^status:" "$f" 2>/dev/null | head -1 | awk '{print $2}')
      summary=$(grep "^özet:" "$f" 2>/dev/null | head -1 | sed 's/^özet: //')
      printf "  [%-12s] %s — %s\n" "${status:-BILINMIYOR}" "$agent" "$summary"
    done
    ;;

  *)
    # Tek agent sonucu (mevcut proje)
    SLUG=$(current_slug)
    RESULT_FILE="$BASE_DIR/$SLUG/results/${1}.md"
    if [ -f "$RESULT_FILE" ]; then
      echo "=== [$SLUG] $1 ==="
      cat "$RESULT_FILE"
    else
      echo "[$SLUG] $1 henüz sonuç yazmamış."
    fi
    ;;
esac
