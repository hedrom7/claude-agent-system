## Dil / Language
ZORUNLU: Kullanıcıya yönelik TÜM yanıtlar, sorular, açıklamalar ve üretilen belgeler (PR açıklaması, design doc, changelog, test raporu dahil) TÜRKÇE olmalıdır. Skill prompt'ları İngilizce olsa bile kullanıcıya Türkçe yanıt ver.

## Agency Agents — Katmanlı Orkestrasyon

`~/.claude/agents/` dizininde 183 uzman agent mevcuttur. Görevin büyüklüğüne göre 3 katmanlı sistem çalışır:

### Katman 1 — Küçük Görev (Agent YOK)
Şu durumlarda direkt kendin halleder, hiçbir agent spawn etme:
- Tek dosyada küçük düzeltme (typo, renk, margin, tek satır fix)
- Basit soru veya açıklama
- Tek bir fonksiyon değişikliği

### Katman 2 — Orta Görev (2-3 Spesifik Agent)
Şu durumlarda ilgili 2-3 agent'ı paralel spawn et ve kısaca bildir:
- Birden fazla dosya veya domain etkiliyor
- Yeni özellik ekleniyor
- Hata araştırması (birden fazla katman)

Domain → Agent eşleştirmesi:
- UI/Frontend → `engineering-frontend-developer`, `design-ui-designer`
- Backend/API → `engineering-backend-architect`, `engineering-senior-developer`
- Veritabanı → `engineering-database-optimizer`
- Güvenlik → `engineering-security-engineer`
- Test/QA → `testing-reality-checker`, `testing-api-tester`
- Performans → `testing-performance-benchmarker`, `engineering-sre`
- Mobil → `engineering-mobile-app-builder`
- AI/ML → `engineering-ai-engineer`

### Katman 3 — Büyük Pipeline (`/orchestrate` komutu — Agent Teams)

Kullanıcı `/orchestrate` yazarsa **sen direkt Team Lead olursun** (eski `agents-orchestrator` subagent'ı kaldırıldı — Agent Teams "no nested teams" kuralı nedeniyle). `/orchestrate` komutu 6 fazlık playbook'u içerir: BRIEF → PLAN → MİMARİ → SPAWN → MONITOR → CRITIQUE+ITERASYON → FİNAL.

Altyapı: resmi Claude Code **Agent Teams** (experimental flag `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` settings.json'da aktif olmalı). Teammate'ler `SendMessage` ile birbiriyle direkt mesajlaşır, paylaşılan task list üzerinden iş claim eder, idle olduklarında otomatik bildirim gelir (polling YOK). Kullanıcı paralel görmek isterse kendi terminalinde `claude agents` komutuyla agent view'i açabilir.

Eski sh tabanlı sistem (`spawn-agent.sh`, `tell-agent.sh`, tmux session'lar) tamamen kaldırıldı, çağırma. Kullanıcı bu komutu vermeden orkestratörü asla tetikleme.
