#!/bin/bash
set -e

CLAUDE_DIR="$HOME/.claude"
AGENTS_DIR="$CLAUDE_DIR/agents"
CLAUDE_MD="$CLAUDE_DIR/CLAUDE.md"
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "🤖 Claude Agent System kurulumu başlıyor..."
echo ""

# ~/.claude/agents dizinini oluştur
mkdir -p "$AGENTS_DIR"

# Agent dosyalarını kopyala
echo "📦 184 agent kopyalanıyor..."
cp -r "$REPO_DIR/agents/"*.md "$AGENTS_DIR/"
echo "✅ $(ls "$AGENTS_DIR" | wc -l | tr -d ' ') agent kuruldu → $AGENTS_DIR"

# CLAUDE.md — mevcut dosya varsa birleştir, yoksa oluştur
echo ""
if [ -f "$CLAUDE_MD" ]; then
    echo "📝 Mevcut CLAUDE.md bulundu, birleştiriliyor..."
    # Zaten kuruluysa tekrar ekleme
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

echo ""
echo "🎉 Kurulum tamamlandı!"
echo ""
echo "Nasıl kullanılır:"
echo "  /orchestrate  → Tam pipeline başlatır (PM → Mimar → Dev↔QA → Entegrasyon)"
echo "  Katman 2      → Claude otomatik 2-3 agent spawn eder"
echo "  Katman 1      → Basit görevlerde agent yok, direkt cevap verir"
echo ""
echo "Not: Claude Code'u yeniden başlatmanız gerekebilir."
