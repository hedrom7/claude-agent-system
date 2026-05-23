# Claude Agent System

Claude Code için **183 uzman agent** + **6 fazlı otonom orkestrasyon sistemi** (Agent Teams tabanlı).

Tek komutla kur, tek komutla çalıştır.

## İçerik

| Klasör | Ne var |
|--------|--------|
| `agents/` | 183 uzman agent (engineering, design, marketing, finance, legal, gaming…) |
| `commands/` | `/orchestrate` ve `/security-engineer` slash command'ları |
| `CLAUDE.md` | Katmanlı orkestrasyon kuralları + Türkçe dil ayarı |

## Kurulum

```bash
git clone https://github.com/hedrom7/claude-agent-system.git
cd claude-agent-system
bash install.sh
```

Gereksinimler: **Claude Code** (yeni sürüm — Agent Teams desteği için).

Kurulum sonrası Claude Code'u yeniden başlatın.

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

### Katman 3 — `/orchestrate` (Agent Teams)

```
/orchestrate
```

Claude **Team Lead** olur ve sana **6 derin soru** sorar, ardından tam otonom pipeline'ı başlatır:

1. **BRIEF** — Kullanıcı ihtiyacını derinlemesine anla, `brief.md` yaz
2. **PLAN ONAYI** — Hangi teammate'ler, hangi sırayla
3. **MİMARİ** — Architect teammate spawn, 2 critic turu, kullanıcı 2. onayı
4. **SPAWN** — İmplementasyon teammate'lerini paralel başlat (paylaşılan task list, dependency-aware)
5. **İZLEME** — Agent Teams idle bildirimleri otomatik gelir, polling yok
6. **KALİTE KAPISI** — Her implementasyon için 3 perspektifli critic + zorunlu iterasyon (max 3 tur)

Her teammate kendi `SendMessage` ile diğerlerine mesaj atabilir. Sen sadece kullanıcı onayı veya "needs input" durumunda müdahale edersin.

Kullanıcı paralel görmek isterse kendi terminalinde `claude agents` ile teammate view'i açabilir; her teammate ayrı satır olarak görünür.

### `/security-engineer`

Uygulama güvenlik analizi: OWASP Top 10, threat modeling, STRIDE, CVE taraması.

## Eski Sürümden Geçenler İçin

v1 (tmux + `spawn-agent.sh`) artık kullanılmıyor. Yeni sürüm Claude Code'un native **Agent Teams** API'sini kullanır — tmux gerektirmez, klavye simülasyonu yok, idle bildirimleri otomatik gelir. `install.sh` settings.json'a `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` flag'ini ekler.

## Dil

Sistem varsayılan olarak **Türkçe** yanıt verecek şekilde ayarlıdır.
İngilizce istiyorsanız `CLAUDE.md` içindeki "Dil / Language" bölümünü silin.

## Gereksinimler

- [Claude Code](https://claude.ai/code) (Agent Teams destekli sürüm) + geçerli Anthropic API key
