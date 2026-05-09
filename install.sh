#!/bin/bash
set -e

CLAUDE_DIR="$HOME/.claude"
AGENTS_DIR="$CLAUDE_DIR/agents"
SCRIPTS_DIR="$CLAUDE_DIR/scripts"
COMMANDS_DIR="$CLAUDE_DIR/commands"
CLAUDE_MD="$CLAUDE_DIR/CLAUDE.md"
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "🤖 Claude Agent System kurulumu başlıyor..."
echo ""

# Dizinleri oluştur
mkdir -p "$AGENTS_DIR" "$SCRIPTS_DIR" "$COMMANDS_DIR"

# 1. Agent dosyalarını kopyala
echo "📦 184 agent kopyalanıyor..."
cp -r "$REPO_DIR/agents/"*.md "$AGENTS_DIR/"
echo "✅ $(ls "$AGENTS_DIR" | wc -l | tr -d ' ') agent kuruldu → $AGENTS_DIR"

# 2. Orchestrator script'lerini kopyala
echo ""
echo "⚙️  Orchestrator script'leri kopyalanıyor..."
cp -r "$REPO_DIR/scripts/"*.sh "$SCRIPTS_DIR/"
chmod +x "$SCRIPTS_DIR/"*.sh
echo "✅ Script'ler kuruldu → $SCRIPTS_DIR"

# 3. Slash command'ları kopyala
echo ""
echo "🎯 Slash command'lar kopyalanıyor..."
cp -r "$REPO_DIR/commands/"*.md "$COMMANDS_DIR/"
echo "✅ Command'lar kuruldu → $COMMANDS_DIR"

# 4. CLAUDE.md — mevcut dosya varsa birleştir, yoksa oluştur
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

# 5. tmux kontrolü (orchestrator için gerekli)
echo ""
if command -v tmux &>/dev/null; then
    echo "✅ tmux kurulu (orchestrator için gerekli)"
else
    echo "⚠️  tmux kurulu değil — orchestrator için gerekli!"
    echo "   macOS: brew install tmux"
    echo "   Ubuntu: sudo apt install tmux"
fi

echo ""
echo "🎉 Kurulum tamamlandı!"
echo ""
echo "Nasıl kullanılır:"
echo "  /orchestrate  → Tam otonom pipeline başlatır (6 faz)"
echo "  /security-engineer → Güvenlik analizi"
echo "  Katman 2      → Orta görevde Claude otomatik 2-3 agent spawn eder"
echo "  Katman 1      → Basit görevde direkt cevap verir"
echo ""
echo "Not: Claude Code'u yeniden başlatın."
