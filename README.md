# Claude Agent System

Claude Code için **184 uzman agent** + **katmanlı orkestrasyon sistemi**.

## Ne içerir?

- **184 agent** → Engineering, Design, Marketing, Finance, Legal, Gaming ve daha fazlası
- **Katmanlı orkestrasyon** → Görevin büyüklüğüne göre otomatik agent yönetimi  
- **`/orchestrate` komutu** → Tek komutla tam development pipeline'ı

## Kurulum

```bash
git clone https://github.com/KULLANICI_ADI/claude-agent-system.git
cd claude-agent-system
bash install.sh
```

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

### Katman 3 — Büyük pipeline
```
/orchestrate
```
Tam otonom pipeline: **PM → Mimar → Dev↔QA döngüsü → Entegrasyon**

Her task QA'den geçmeden bir sonrakine geçilmez. Başarısız task'lar otomatik retry eder (max 3).

## Gereksinimler

- [Claude Code](https://claude.ai/code) kurulu olmalı
- Geçerli Anthropic API key'i

## Dil

Sistem varsayılan olarak **Türkçe** yanıt verecek şekilde ayarlıdır.  
İngilizce istiyorsanız `CLAUDE.md` içindeki dil kuralını silin.
