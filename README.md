# Claude Agent System

Claude Code için **184 uzman agent** + **6 fazlı otonom orkestrasyon sistemi**.

Tek komutla kur, tek komutla çalıştır.

## İçerik

| Klasör | Ne var |
|--------|--------|
| `agents/` | 184 uzman agent (engineering, design, marketing, finance, legal, gaming…) |
| `commands/` | `/orchestrate` ve `/security-engineer` slash command'ları |
| `scripts/` | Orchestrator'ın tmux tabanlı agent yönetim script'leri |
| `CLAUDE.md` | Katmanlı orkestrasyon kuralları + Türkçe dil ayarı |

## Kurulum

```bash
git clone https://github.com/KULLANICI_ADI/claude-agent-system.git
cd claude-agent-system
bash install.sh
```

Gereksinimler: **Claude Code** + **tmux** (`brew install tmux`)

Claude Code'u yeniden başlatın, hazır.

## Nasıl çalışır?

### Katman 1 — Küçük görev
Tek satır fix, basit soru → Claude direkt cevaplar, agent yok.

### Katman 2 — Orta görev
Yeni özellik, çoklu dosya → Claude otomatik 2-3 ilgili agent'ı paralel çalıştırır.

| Domain | Agent |
|--------|-------|
| UI/Frontend | `engineering-frontend-developer`, `design-ui-designer` |
| Backend/API | `engineering-backend-architect`, `engineering-senior-developer` |
| Veritabanı | `engineering-database-optimizer` |
| Güvenlik | `engineering-security-engineer` |
| Test/QA | `testing-reality-checker`, `testing-api-tester` |
| Performans | `testing-performance-benchmarker`, `engineering-sre` |

### Katman 3 — `/orchestrate`

```
/orchestrate
```

Claude sana **6 derin soru** sorar, sonra tam otonom pipeline başlatır:

1. **BRIEF** — Kullanıcı ihtiyacını derinlemesine anla
2. **PLAN ONAYI** — Hangi agent'lar, hangi sırayla
3. **MİMARİ** — Kod yazmadan önce tasarım + 2 eleştirmen turu
4. **SPAWN** — İmplementasyon agent'larını paralel başlat
5. **İZLEME** — tmux üzerinden canlı izle, onay prompt'larını otomatik geç
6. **KALİTE KAPISI** — Her implementasyon için 3 perspektiften eleştiri + iterasyon

Her task QA'den geçmeden bir sonrakine geçilmez. VSCode'da `tmux attach -t <session>` ile agent'ları canlı izleyebilirsin.

### `/security-engineer`

Uygulama güvenlik analizi: OWASP Top 10, threat modeling, STRIDE, CVE taraması.

## Dil

Sistem varsayılan olarak **Türkçe** yanıt verecek şekilde ayarlıdır.  
İngilizce istiyorsanız `CLAUDE.md` içindeki "Dil / Language" bölümünü silin.

## Gereksinimler

- [Claude Code](https://claude.ai/code) + geçerli Anthropic API key
- [tmux](https://github.com/tmux/tmux) (`brew install tmux` veya `apt install tmux`)
