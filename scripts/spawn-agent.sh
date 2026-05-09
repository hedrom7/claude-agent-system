#!/bin/bash
# spawn-agent.sh — tmux session içinde claude CLI başlatır
# Kullanım: spawn-agent.sh <agent-adı> <proje-dizini> "<görev>"

set -e

AGENT_NAME="$1"
PROJECT_DIR="${2:-$(pwd)}"
TASK="$3"

if [ -z "$AGENT_NAME" ] || [ -z "$TASK" ]; then
  echo "Kullanım: spawn-agent.sh <agent-adı> <proje-dizini> \"<görev>\"" >&2
  exit 1
fi

AGENT_FILE="$HOME/.claude/agents/${AGENT_NAME}.md"
if [ ! -f "$AGENT_FILE" ]; then
  echo "HATA: Agent bulunamadı: $AGENT_FILE" >&2
  exit 1
fi

PROJECT_SLUG=$(basename "$PROJECT_DIR" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g')
SESSION_NAME="agent-${PROJECT_SLUG}-${AGENT_NAME}"
ORCH_DIR="$HOME/.claude/orchestrator/$PROJECT_SLUG"
RESULT_DIR="$ORCH_DIR/results"
PROMPT_DIR="$ORCH_DIR/prompts"
DONE_DIR="$ORCH_DIR/done"
RESULT_FILE="$RESULT_DIR/${AGENT_NAME}.md"
PROMPT_FILE="$PROMPT_DIR/${AGENT_NAME}.txt"
DONE_FLAG="$DONE_DIR/${AGENT_NAME}.flag"
mkdir -p "$RESULT_DIR" "$PROMPT_DIR" "$DONE_DIR"
# Eski done flag'i temizle (re-spawn için)
rm -f "$DONE_FLAG"

# Eski session varsa kapat
tmux kill-session -t "$SESSION_NAME" 2>/dev/null || true

# Sonuç dosyasını sıfırla
cat > "$RESULT_FILE" <<EOF
# $AGENT_NAME
status: BAŞLATILDI
session: $SESSION_NAME
başlangıç: $(date '+%Y-%m-%d %H:%M:%S')
EOF

PERSONA=$(cat "$AGENT_FILE")

# --- BRIEF (varsa otomatik ekle) ---
BRIEF_FILE="$HOME/.claude/orchestrator/$PROJECT_SLUG/brief.md"
BRIEF_SECTION=""
if [ -f "$BRIEF_FILE" ]; then
  BRIEF_SECTION="
=== PROJE BRIEF (kullanıcının cevapları — bu kararlara uy) ===
$(cat "$BRIEF_FILE")
"
fi

# --- DİĞER AGENT SONUÇLARI (varsa otomatik ekle) ---
PEERS_SECTION=""
if compgen -G "$RESULT_DIR/*.md" > /dev/null; then
  PEERS_LIST=""
  for rf in "$RESULT_DIR"/*.md; do
    base=$(basename "$rf" .md)
    [ "$base" = "$AGENT_NAME" ] && continue
    PEERS_LIST="${PEERS_LIST}

--- $base ---
$(cat "$rf")"
  done
  if [ -n "$PEERS_LIST" ]; then
    PEERS_SECTION="
=== DİĞER AGENT'LARIN ÇIKTILARI (onlarla tutarlı çalış, çakıştırma) ===$PEERS_LIST

(Yeni sonuçlar için $RESULT_DIR/ klasörünü her ihtiyacın olduğunda yeniden oku.)
"
  fi
fi

# Prompt'u dosyaya yaz (claude'a stdin olarak vereceğiz, escape derdi olmasın)
cat > "$PROMPT_FILE" <<PROMPT
Sen aşağıda tanımlı agent rolündesin. Kullanıcı girişi BEKLEMEDEN HEMEN göreve başla.

=== AGENT PERSONA ===
$PERSONA
$BRIEF_SECTION$PEERS_SECTION
=== GÖREV ===
$TASK

=== PROJE DİZİNİ ===
$PROJECT_DIR

=== ❗ ZORUNLU REASONING (göreve başlamadan ÖNCE, ekrana yaz) ===
Aşağıdakileri ekrana yazmadan tek satır kod yazma. Bu adımları atlama:

1. **3 farklı yaklaşım** listele bu görev için (mimari, kütüphane, desen seçimi). Sığ olanı reddet.
2. Her birinin **artıları ve eksileri** (en az 2'şer madde).
3. Hangisini neden seçtin, **alternatife karşı niye?** (gerçek sebep, "daha iyi" değil — somut: performans, sürdürülebilirlik, brief uyumu).
4. **Bu işi sığ yapmamak için** ne ekleyeceksin? (en az 2 fikir — örn: error states, edge cases, accessibility, animation, empty states, keyboard support, mobile)
5. **Risk/eksiklik:** bilmediğin/varsayım yaptığın şey var mı? Listele. Kritikse Bash içinden RESULT_FILE'a "soru:" diye yaz, ben görür yanıtlarım.

Bu reasoning'i tamamlamadan implementasyona BAŞLAMA. Sığ çıktı kabul edilmeyecek, eleştirmenler her aşamayı denetleyecek.

=== TAMAMLANINCA ===
1) Önce sonuç dosyasını GÜNCELLE (overwrite):
$RESULT_FILE

---
status: TAMAMLANDI
bitiş: <tarih>
yaklaşım_seçimi: <hangisini niye seçtin, 2-3 satır>
özet: <ne yaptın 3-4 satır>
değişiklikler:
  - <dosya/işlem>
sığ_olmama_için_ekledikleri: <reasoning adım 4'teki şeyler — neyi gerçekten yaptın>
bilinen_eksikler: <açık kalan, bir sonraki turda iyileştirilebilecek>
bulgular: <varsa dikkat çekici>
---

2) SONRA mutlaka şu Bash komutunu çalıştır (orchestrator'a sinyal):
\`\`\`
touch $DONE_FLAG
\`\`\`

Şimdi REASONING ile başla.
PROMPT

# tmux session başlat (detached, sadece claude REPL aç)
tmux new-session -d -s "$SESSION_NAME" -c "$PROJECT_DIR" \
  "claude --dangerously-skip-permissions; echo '[AGENT KAPANDI]'; exec bash"

# claude REPL hazır olsun
sleep 3

# Prompt'u tmux buffer'a yükle ve session'a paste et
tmux load-buffer -b agent-prompt "$PROMPT_FILE"
tmux paste-buffer -b agent-prompt -t "$SESSION_NAME"
sleep 0.5
tmux send-keys -t "$SESSION_NAME" Enter

echo "✓ Agent başlatıldı"
echo "  agent:   $AGENT_NAME"
echo "  session: $SESSION_NAME"
echo "  proje:   $PROJECT_DIR"
echo "  sonuç:   $RESULT_FILE"

# NOT: Otomatik attach veya AppleScript yok. Spawn sadece tmux session başlatır.
# Görsel izleme isteyen kullanıcı manuel olarak şu komutu çalıştırır:
#   tmux attach -t <session>    (detach: Ctrl+B → D)
# Orkestrator (LLM) izleme için:
#   ~/.claude/scripts/monitor-agents.sh
#   ~/.claude/scripts/watch-agent.sh <session>
