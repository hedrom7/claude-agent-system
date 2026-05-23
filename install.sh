#!/bin/bash
set -e

CLAUDE_DIR="$HOME/.claude"
AGENTS_DIR="$CLAUDE_DIR/agents"
COMMANDS_DIR="$CLAUDE_DIR/commands"
CLAUDE_MD="$CLAUDE_DIR/CLAUDE.md"
SETTINGS="$CLAUDE_DIR/settings.json"
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "🤖 Claude Agent System kurulumu başlıyor..."
echo ""

mkdir -p "$AGENTS_DIR" "$COMMANDS_DIR"

# 1. Agent dosyalarını kopyala
echo "📦 Agent'lar kopyalanıyor..."
cp -r "$REPO_DIR/agents/"*.md "$AGENTS_DIR/"
echo "✅ $(ls "$AGENTS_DIR" | wc -l | tr -d ' ') agent kuruldu → $AGENTS_DIR"

# 2. Slash command'ları kopyala
echo ""
echo "🎯 Slash command'lar kopyalanıyor..."
cp -r "$REPO_DIR/commands/"*.md "$COMMANDS_DIR/"
echo "✅ Command'lar kuruldu → $COMMANDS_DIR"

# 3. CLAUDE.md — mevcut dosya varsa birleştir, yoksa oluştur
echo ""
if [ -f "$CLAUDE_MD" ]; then
    echo "📝 Mevcut CLAUDE.md bulundu, birleştiriliyor..."
    if grep -q "Agency Agents — Katmanlı Orkestrasyon" "$CLAUDE_MD" 2>/dev/null; then
        echo "⚠️  Sistem zaten kurulu görünüyor, CLAUDE.md değiştirilmedi."
    else
        echo "" >> "$CLAUDE_MD"
        echo "---" >> "$CLAUDE_MD"
        cat "$REPO_DIR/CLAUDE.md" >> "$CLAUDE_MD"
        echo "✅ CLAUDE.md güncellendi"
    fi
else
    cp "$REPO_DIR/CLAUDE.md" "$CLAUDE_MD"
    echo "✅ CLAUDE.md oluşturuldu → $CLAUDE_MD"
fi

# 4. Agent Teams flag'ini settings.json'a ekle
echo ""
echo "⚙️  Agent Teams flag'i (CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1) ayarlanıyor..."
if [ -f "$SETTINGS" ]; then
    if grep -q "CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS" "$SETTINGS"; then
        echo "✅ Flag zaten settings.json'da mevcut"
    else
        echo "⚠️  settings.json mevcut ama flag yok. Manuel olarak ekleyin:"
        echo '    "env": { "CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS": "1" }'
    fi
else
    cat > "$SETTINGS" <<'EOF'
{
  "env": {
    "CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS": "1"
  }
}
EOF
    echo "✅ settings.json oluşturuldu, Agent Teams aktif"
fi

echo ""
echo "🎉 Kurulum tamamlandı!"
echo ""
echo "Nasıl kullanılır:"
echo "  /orchestrate       → Tam otonom pipeline başlatır (6 faz, Agent Teams)"
echo "  /security-engineer → Güvenlik analizi"
echo "  Katman 2           → Orta görevde Claude otomatik 2-3 agent spawn eder"
echo "  Katman 1           → Basit görevde direkt cevap verir"
echo ""
echo "Not: Claude Code'u yeniden başlatın."
echo "Paralel teammate'leri izlemek için: 'claude agents'"
