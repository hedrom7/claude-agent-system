<div align="center">

# 🤖 Claude Agent System

### Claude Code için **183 uzman agent** + **native Agent Teams** tabanlı, **token-aware**, **6 fazlı** otonom orkestrasyon sistemi

[![Claude Code](https://img.shields.io/badge/Claude_Code-Agent_Teams-7C3AED?style=for-the-badge&logo=anthropic&logoColor=white)](https://claude.ai/code)
[![Agents](https://img.shields.io/badge/Agents-183-10B981?style=for-the-badge)](#-agent-kataloğu-183-uzman)
[![Phases](https://img.shields.io/badge/Pipeline-6_Phases-F59E0B?style=for-the-badge)](#-6-fazlı-pipeline)
[![License](https://img.shields.io/badge/License-MIT-blue?style=for-the-badge)](#)
[![Lang](https://img.shields.io/badge/Dil-Türkçe-E11D48?style=for-the-badge)](#)

**Tek komutla kur. Tek slash command ile koş. 183 uzman agent paralel çalışsın.**

[Kurulum](#-kurulum) · [Mimari](#-mimari) · [Pipeline](#-6-fazlı-pipeline) · [Token Analizi](#-token-tasarrufu-analizi) · [Agent Kataloğu](#-agent-kataloğu-183-uzman) · [SSS](#-sık-sorulan-sorular)

</div>

---

## 🎯 Bu Sistem Ne Yapar?

> **TL;DR**: `/orchestrate` yaz → 6 derin soru cevapla → 10-30 dakika sonra **tasarlanmış, kodlanmış, eleştirilmiş, iterasyondan geçmiş** bir proje teslim alırsın. Sen sadece onay verirsin.

Tek bir Claude oturumu kullanmak yerine, **Claude Code'un native Agent Teams API'sini** kullanarak 5-15 uzman teammate'i paralel çalıştırır. Her teammate ayrı bir context'te işler (architect tasarlar, frontend frontend yapar, security güvenliği eleştirir), birbirleriyle `SendMessage` ile konuşur, sen sadece **lead/orchestrator** rolünde kararları onaylarsın.

### 3 Katmanlı Sistem

```mermaid
flowchart LR
    A[Kullanıcı görevi] --> B{Boyut?}
    B -->|Tek dosya<br/>küçük fix| C[Katman 1<br/>Direkt cevap<br/>0 agent]
    B -->|Çoklu dosya<br/>orta feature| D[Katman 2<br/>2-3 specialist<br/>paralel]
    B -->|Sıfırdan proje<br/>multi-modül| E[Katman 3<br/>/orchestrate<br/>6 faz pipeline]

    style C fill:#10B981,stroke:#059669,color:#fff
    style D fill:#F59E0B,stroke:#D97706,color:#fff
    style E fill:#7C3AED,stroke:#6D28D9,color:#fff
```

| Katman | Tetikleme | Ne olur? | Token maliyeti |
|--------|-----------|----------|----------------|
| **1** | Otomatik | Claude direkt cevap verir, agent yok | 1× (baseline) |
| **2** | Otomatik (orta görev tespiti) | 2-3 spesifik agent paralel spawn olur | 2-3× |
| **3** | Manuel: `/orchestrate` | Tam pipeline: brief → mimari → spawn → kalite → iter | 5-15× |

---

## 🏗 Mimari

### Eski Sistem (v1 — tmux) vs Yeni Sistem (v2 — Agent Teams)

```mermaid
flowchart TB
    subgraph V1[" ❌ v1 — Eski (tmux + sh scripts)"]
        L1[Lead Claude] -->|spawn-agent.sh| T1[tmux session 1]
        L1 -->|spawn-agent.sh| T2[tmux session 2]
        L1 -->|spawn-agent.sh| T3[tmux session 3]
        L1 -.->|polling<br/>watch-agent.sh| T1
        L1 -.->|polling<br/>watch-agent.sh| T2
        L1 -.->|tell-agent.sh<br/>keystroke sim| T3
    end

    subgraph V2[" ✅ v2 — Yeni (native Agent Teams)"]
        L2[Lead Claude<br/>Team Lead] -->|Agent tool<br/>team_name| TM1[teammate 1<br/>architect]
        L2 -->|Agent tool| TM2[teammate 2<br/>frontend]
        L2 -->|Agent tool| TM3[teammate 3<br/>backend]
        TM2 <-->|SendMessage<br/>peer-to-peer| TM3
        TM1 -->|idle notification<br/>automatic| L2
    end

    style V1 fill:#FEE2E2,stroke:#DC2626
    style V2 fill:#D1FAE5,stroke:#059669
```

**v2'nin kazandırdıkları:**

| Özellik | v1 (tmux) | v2 (Agent Teams) |
|---------|-----------|------------------|
| Spawn yöntemi | `spawn-agent.sh` + tmux | Native `Agent` tool |
| İletişim | Keystroke simülasyonu | `SendMessage` (peer-to-peer) |
| Durum izleme | `watch-agent.sh` polling | Otomatik idle notification |
| Bağımlılık | tmux gerekli | Sadece Claude Code |
| Concurrent task list | ❌ Yok | ✅ Paylaşılan, dependency-aware |
| Plan approval | ❌ Yok | ✅ `mode: "plan"` |
| Cleanup | Manuel `kill-agent.sh` | `TeamDelete` tek komut |
| Nested teams | Olası (riskli) | ❌ Yasak (no nested teams) |
| Klavye simülasyonu | ⚠️ Risky | ✅ Yasak |
| **Toplam satır** | ~1200 satır kod | ~260 satır markdown |

---

## 🚀 Kurulum

```bash
git clone https://github.com/hedrom7/claude-agent-system.git
cd claude-agent-system
bash install.sh
```

Kurulum scripti şunları yapar:

```mermaid
flowchart LR
    A[install.sh] --> B[183 agent kopyala<br/>→ ~/.claude/agents/]
    A --> C[Slash command'lar<br/>→ ~/.claude/commands/]
    A --> D[CLAUDE.md merge<br/>→ ~/.claude/CLAUDE.md]
    A --> E[Agent Teams flag<br/>→ settings.json]

    style A fill:#7C3AED,color:#fff
    style B fill:#10B981,color:#fff
    style C fill:#10B981,color:#fff
    style D fill:#10B981,color:#fff
    style E fill:#F59E0B,color:#fff
```

**Gereksinimler:**
- [Claude Code](https://claude.ai/code) (Agent Teams desteği olan sürüm)
- Geçerli Anthropic API key
- ❌ Eskisi gibi `tmux` GEREKMEZ

Kurulum sonrası Claude Code'u **yeniden başlat**, hazır.

---

## ⚙️ 6 Fazlı Pipeline

`/orchestrate` yazdığında çalışan akış:

```mermaid
flowchart TD
    START([/orchestrate]) --> CHECK{Ön Kontrol<br/>flag aktif mi?}
    CHECK -->|❌| ERR[Hata: install.sh çalıştır]
    CHECK -->|✅| F1

    F1[FAZ 1 — BRIEF<br/>6 derin soru<br/>brief.md yaz] --> F2

    F2[FAZ 2 — PLAN ONAYI<br/>Hangi teammate'ler<br/>Kullanıcı onayı] -->|Onay| F25

    F25[FAZ 2.5 — MİMARİ<br/>architect spawn<br/>design.md] --> CRIT1{2-3 critic<br/>paralel}
    CRIT1 --> REV[architect revize<br/>v2 design]
    REV -->|Kullanıcı 2. onay| F3

    F3[FAZ 3 — SPAWN<br/>impl teammate'ler<br/>paralel] --> F4

    F4[FAZ 4 — İZLEME<br/>idle notification<br/>polling YOK] --> F5

    F5[FAZ 5 — KALİTE KAPISI<br/>3 critic + iterasyon<br/>max 2-3 tur] -->|SHIP-READY| F6
    F5 -->|Bulgu var| ITER[impl revize<br/>SendMessage]
    ITER --> F5

    F6[FAZ 6 — FİNAL ÖZET<br/>TLDR'ları birleştir<br/>TeamDelete] --> END([✅ Teslim])

    style CHECK fill:#F59E0B,color:#fff
    style F1 fill:#7C3AED,color:#fff
    style F2 fill:#7C3AED,color:#fff
    style F25 fill:#EC4899,color:#fff
    style F3 fill:#3B82F6,color:#fff
    style F4 fill:#06B6D4,color:#fff
    style F5 fill:#10B981,color:#fff
    style F6 fill:#059669,color:#fff
    style END fill:#16A34A,color:#fff
    style ERR fill:#DC2626,color:#fff
```

### Faz Detayları

<table>
<tr>
<th width="120">Faz</th>
<th>Amaç</th>
<th>Çıktı</th>
<th>Süre (M proje)</th>
</tr>
<tr>
<td><b>0 — Ön Kontrol</b></td>
<td><code>settings.json</code>'da Agent Teams flag aktif mi?</td>
<td>OK / Hata mesajı</td>
<td>~1 sn</td>
</tr>
<tr>
<td><b>1 — Brief</b></td>
<td>6 derin soru: kullanıcı, referans, seviye, stack, stil, kırmızı çizgi</td>
<td><code>brief.md</code> + S/M/L boyut etiketi</td>
<td>~5 dk (kullanıcı)</td>
</tr>
<tr>
<td><b>2 — Plan Onayı</b></td>
<td>Hangi teammate'ler, hangi sırayla, bağımlılık nedir?</td>
<td>15 satır plan + kullanıcı onayı</td>
<td>~1 dk</td>
</tr>
<tr>
<td><b>2.5 — Mimari</b></td>
<td>Architect spawn → critic'ler eleştir → revize → kullanıcı onayı</td>
<td><code>design.md</code> (max 300 satır)</td>
<td>~10 dk</td>
</tr>
<tr>
<td><b>3 — Spawn</b></td>
<td>Implementation teammate'lerini paralel spawn et</td>
<td>3-5 paralel teammate başlatıldı</td>
<td>~5 sn spawn</td>
</tr>
<tr>
<td><b>4 — İzleme</b></td>
<td>Idle notification'ları beklenir, "needs input" → cevap</td>
<td>—</td>
<td>arka plan</td>
</tr>
<tr>
<td><b>5 — Kalite Kapısı</b></td>
<td>Her impl için 2-3 critic + TLDR → refine → 2. tur critic</td>
<td>SHIP-READY etiketi veya iter</td>
<td>~10-15 dk</td>
</tr>
<tr>
<td><b>6 — Final</b></td>
<td>TLDR'ları birleştir, kullanıcıya teslim, cleanup</td>
<td>20 satır özet + <code>TeamDelete</code></td>
<td>~30 sn</td>
</tr>
</table>

### Adaptif Davranış (Boyut Bazlı)

```mermaid
flowchart LR
    BRIEF[Brief alınır] --> SIZE{Boyut?}

    SIZE -->|S| S1[2 critic<br/>2 iter max<br/>FAZ 2.5 skip option]
    SIZE -->|M| M1[3 critic<br/>2 iter max<br/>FAZ 2.5 zorunlu]
    SIZE -->|L| L1[3 critic<br/>3 iter max<br/>Her impl için<br/>ayrı kalite turu]

    style SIZE fill:#F59E0B,color:#fff
    style S1 fill:#10B981,color:#fff
    style M1 fill:#3B82F6,color:#fff
    style L1 fill:#7C3AED,color:#fff
```

---

## 💰 Token Tasarrufu Analizi

Naive yaklaşım (her teammate çıktısı lead'in context'ine yüklenir) vs **v2 TLDR-driven** yaklaşım:

### Senaryo: M boyut proje (5 impl + 3 critic × 5 = 15 critic çıktısı)

```mermaid
xychart-beta
    title "Lead Context'e Yüklenen Token (yaklaşık)"
    x-axis ["Brief", "Design", "Plan Onayı", "Impl Çıktısı", "Critic v1", "Refine Loop", "Critic v2", "Final"]
    y-axis "Token (×1000)" 0 --> 200
    bar [3, 5, 2, 100, 75, 50, 30, 10]
    bar [3, 5, 2, 10, 7, 5, 3, 2]
```

> 🟦 **Naive** (full content): ~275K token lead'in context'inde birikir
> 🟧 **v2 TLDR-driven**: ~37K token — **%87 tasarruf**

### Tasarruf Mekanizmaları

| Mekanizma | Açıklama | Tasarruf |
|-----------|----------|----------|
| **Path geçişi** | Brief/design dosyalarını teammate kendi `Read` ile okur, lead context'ine yüklemez | ~15K/spawn |
| **TLDR zorunluluğu** | Critic/impl çıktılarının başında 3-5 maddelik `## TLDR`, lead sadece onu okur | ~90% per critic |
| **Satır limitleri** | design 300, impl 200, critic 150, refine 50 | Cap'ler şişmeyi önler |
| **Adaptif critic sayısı** | S=2, M=3, L=3 (sabit 3 yerine) | ~33% (S projelerde) |
| **Iterasyon limiti** | S=2 / M=2 / L=3 (sabit 3 yerine) | ~33% (M projelerde) |
| **Architect early-shutdown** | FAZ 2.5 sonunda kapanır, idle bekletilmez | Team slot + context |
| **2. tur critic = SendMessage** | Yeniden spawn yerine mevcut critic'i uyandır | Spawn maliyeti yok |
| **Refine'da sadece TLDR forward** | Full critique yerine sadece TLDR maddeleri impl'e iletilir | ~80% per refine |

### v1 vs v2 Karşılaştırma

```
v1 (tmux, full-content):
████████████████████████████████████████  ~275K token

v2 (Agent Teams, TLDR):
█████                                      ~37K token

Tasarruf: %87 ↓
```

---

## 📊 Agent Kataloğu (183 uzman)

```mermaid
pie title "Agent Kategorileri (183 toplam)"
    "Marketing" : 30
    "Engineering" : 29
    "Specialized (China/Cross-border)" : 11
    "Sales" : 10
    "Testing" : 8
    "Design" : 8
    "Paid Media" : 7
    "Support" : 6
    "Project Mgmt" : 6
    "Product/Finance/Academic" : 15
    "Game Dev (Unity/Unreal/Godot/Roblox)" : 14
    "Diğer (legal/health/etc)" : 39
```

### En Çok Kullanılan 15 Agent

| # | Agent slug | Kategori | Ne yapar? |
|---|-----------|----------|-----------|
| 1 | `engineering-frontend-developer` | Engineering | React/Vue/Next.js implementasyon |
| 2 | `engineering-backend-architect` | Engineering | API tasarımı, mikroservis, DB şeması |
| 3 | `engineering-software-architect` | Engineering | Genel sistem mimarisi, DDD, pattern seçimi |
| 4 | `engineering-senior-developer` | Engineering | Karmaşık feature impl, refactor |
| 5 | `engineering-security-engineer` | Engineering | OWASP, threat model, secure code review |
| 6 | `engineering-database-optimizer` | Engineering | Index, query plan, schema optim. |
| 7 | `engineering-code-reviewer` | Engineering | PR review, correctness, maintainability |
| 8 | `engineering-mobile-app-builder` | Engineering | iOS/Android/React Native/Flutter |
| 9 | `engineering-ai-engineer` | Engineering | ML model integration, LLM pipeline |
| 10 | `testing-reality-checker` | Testing | "Gerçekten çalışıyor mu" — edge cases |
| 11 | `testing-api-tester` | Testing | API contract test, load test |
| 12 | `testing-performance-benchmarker` | Testing | Performance regression, profiling |
| 13 | `design-ui-designer` | Design | Component library, pixel-perfect UI |
| 14 | `design-ux-architect` | Design | Information architecture, user flow |
| 15 | `product-manager` | Product | Roadmap, prioritization, stakeholder |

**Tam liste**: `ls ~/.claude/agents/ | sed 's/\.md$//'`

### Kategori Dağılımı (Tam Liste)

<details>
<summary>📂 183 agent — kategoriye göre genişlet</summary>

| Kategori | Sayı | Örnek |
|----------|------|-------|
| Marketing | 30 | tiktok-strategist, linkedin-content-creator, seo-specialist |
| Engineering | 29 | frontend-developer, backend-architect, devops-automator |
| Specialized (China) | 11 | wechat-mini-program, douyin-strategist, xiaohongshu |
| Sales | 10 | deal-strategist, sales-engineer, sales-coach |
| Testing | 8 | reality-checker, api-tester, performance-benchmarker |
| Design | 8 | ui-designer, ux-architect, brand-guardian |
| Paid Media | 7 | ppc-campaign, paid-social-strategist, search-query-analyst |
| Support | 6 | customer-service, support-responder |
| Project Mgmt | 6 | project-shepherd, sprint-prioritizer |
| Product | 5 | product-manager, feedback-synthesizer |
| Finance | 5 | financial-analyst, fp-and-a, tax-strategist |
| Academic | 5 | historian, psychologist, narratologist, geographer |
| Unreal/Unity/Godot/Roblox | 14 | unreal-systems-engineer, unity-architect, godot-multiplayer |
| Diğer | 39 | legal-document-review, healthcare-marketing, blockchain-audit, vs. |

</details>

---

## 🎨 Slash Command'lar

| Command | Ne yapar? |
|---------|-----------|
| `/orchestrate` | **Ana command** — 6 fazlı tam pipeline, Agent Teams ile |
| `/security-engineer` | OWASP Top 10, STRIDE threat modeling, CVE taraması |

---

## 📁 Dosya Yapısı

```
~/.claude/                            # Kurulum sonrası
├── agents/                           # 183 uzman agent
│   ├── engineering-frontend-developer.md
│   ├── engineering-backend-architect.md
│   └── ... (181 dosya daha)
├── commands/
│   ├── orchestrate.md                # /orchestrate slash command
│   └── security-engineer.md          # /security-engineer
├── orchestrator/                     # Pipeline artifacts (auto-create)
│   └── <proje-slug>/
│       ├── brief.md                  # FAZ 1 çıktısı
│       ├── design.md                 # FAZ 2.5 çıktısı
│       ├── critique-tech.md          # FAZ 2.5 ve 5 critic çıktıları
│       ├── critique-ux.md
│       ├── critique-sec.md
│       └── results/
│           ├── frontend-impl.md      # FAZ 3 impl özetleri
│           ├── backend-impl.md
│           └── db-impl.md
├── settings.json                     # CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1
└── CLAUDE.md                         # Katmanlı sistem + Türkçe kuralı
```

---

## 🎓 Örnek Akış

### Senaryo: "Müşteri randevu yönetim sistemi yap"

```mermaid
sequenceDiagram
    actor U as Kullanıcı
    participant L as Lead<br/>(/orchestrate)
    participant A as architect
    participant CT as critic-tech
    participant CU as critic-ux
    participant FE as frontend-impl
    participant BE as backend-impl
    participant CR as critic-reality

    U->>L: /orchestrate "randevu sistemi"
    L->>U: 6 derin soru
    U->>L: Cevaplar
    L->>L: brief.md yaz<br/>boyut=M
    L->>U: Plan (5 teammate, ~20 dk)
    U->>L: Onay ✓

    L->>A: spawn (architect)
    A->>A: design.md yaz
    A-->>L: idle (design v1 hazır)

    par 2 critic paralel
        L->>CT: spawn, design eleştir
        L->>CU: spawn, UX eleştir
    end
    CT-->>L: critique-tech.md (TLDR)
    CU-->>L: critique-ux.md (TLDR)

    L->>A: SendMessage (TLDR'lar birleşik)
    A-->>L: design v2 hazır
    L->>U: 2. onay
    U->>L: Onay ✓

    L->>CT: shutdown
    L->>CU: shutdown
    L->>A: shutdown

    par Implementation
        L->>FE: spawn (frontend-developer)
        L->>BE: spawn (backend-architect)
    end

    FE<<->>BE: SendMessage<br/>API kontratı sync

    FE-->>L: idle (frontend-impl.md)
    BE-->>L: idle (backend-impl.md)

    L->>CR: spawn (reality-checker)
    CR-->>L: TLDR — 2 bug bulundu

    L->>FE: SendMessage (bug listesi)
    FE-->>L: idle (v2 yazıldı)

    L->>CR: SendMessage (tekrar kontrol)
    CR-->>L: SHIP-READY ✓

    L->>U: Final özet (20 satır)
    L->>L: TeamDelete (cleanup)
```

---

## 🇹🇷 Dil Kuralı

Sistem varsayılan olarak **Türkçe** yanıt verir. Detaylar:

- ✅ Kullanıcıyla TÜM iletişim → Türkçe
- ✅ Teammate prompt içeriği → Türkçe (sen Türkçe yazarsın, onlar Türkçe çıktı verir)
- ⚠️ Spawn iskeletinde tek İngilizce ifade: `"Spawn a teammate using the <slug> agent type. Prompt: ..."` (Claude Code parser'ı için sabit)

İngilizce istiyorsan: `CLAUDE.md`'deki "Dil / Language" bölümünü sil.

---

## 🆚 Eski Sürümden Geçenler İçin

v1 → v2 migration:

```bash
# v1 artifacts varsa temizle (opsiyonel)
rm -f ~/.claude/scripts/spawn-agent.sh ~/.claude/scripts/tell-agent.sh \
      ~/.claude/scripts/monitor-agents.sh ~/.claude/scripts/kill-agent.sh \
      ~/.claude/scripts/watch-agent.sh ~/.claude/scripts/orchestrate-pipeline.sh \
      ~/.claude/scripts/check-agents.sh

# Yeni sürümü kur
cd claude-agent-system && git pull && bash install.sh
```

**Bilmen gerekenler:**
- `agents-orchestrator` subagent kaldırıldı — artık lead = senin ana Claude oturumun
- `tmux` artık gereksiz
- `osascript`/AppleScript/keystroke simülasyonu yasak
- Polling/`ScheduleWakeup` yok — idle notification otomatik

---

## ❓ Sık Sorulan Sorular

<details>
<summary><b>Agent Teams flag'i nedir, niye gerekli?</b></summary>

`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` Claude Code'un native multi-agent API'sini aktif eder. `install.sh` bunu `settings.json`'a otomatik ekler. Aktif olmadan `/orchestrate` çalışmaz — Ön Kontrol fazı bunu doğrular.
</details>

<details>
<summary><b>Paralel teammate'leri nasıl izlerim?</b></summary>

Kendi terminalinde:
```bash
claude agents
```
Her teammate ayrı satır olarak görünür. Shift+Down ile aralarında cycle edebilirsin, doğrudan yazıp mesaj atabilirsin.
</details>

<details>
<summary><b>Token bütçemi nasıl kontrol ederim?</b></summary>

`/orchestrate` boyut etiketi (S/M/L) ile adaptif çalışır. Küçük görevde küçük bütçe. Brief'te "MVP" dediysen otomatik S kategorize eder. "L" demek sadece çok modüllü projeler için.
</details>

<details>
<summary><b>Belirli bir agent'ı manuel çağırabilir miyim?</b></summary>

Evet — Agent tool ile direkt çağır veya `/orchestrate` dışında doğal dilde "X agent'ını çalıştır" diyebilirsin. Katman 2 otomatik tetiklenir.
</details>

<details>
<summary><b>v2 critic loop kaliteyi düşürmez mi (TLDR ile)?</b></summary>

Hayır. TLDR sadece **lead'in context'i** için. Critic'in TAM çıktısı dosyada (`critique-*.md`) korunur, impl ona ihtiyaç duyarsa `Read` ile direkt okur. Refine turu sadece TLDR'ı forward eder çünkü TLDR zaten "eyleme dönük" maddelerden oluşur — detay bilgiye refine için gerek yok, sadece "şunu şöyle düzelt" maddesi yeterli.
</details>

<details>
<summary><b>Hangi dilleri/framework'leri destekliyor?</b></summary>

Agent'lar dil-agnostik. React, Vue, Next.js, Django, Rails, Flutter, Swift, Kotlin, Go, Rust, Python, TypeScript, PHP, Laravel, Unity, Unreal, Godot, Roblox — hepsinde uzman agent var. Brief'te stack belirtirsen ona göre teammate atar.
</details>

<details>
<summary><b>Lisans?</b></summary>

MIT. İstediğin gibi kullan, fork'la, dağıt.
</details>

---

## 🤝 Katkı

PR'lar açık. Özellikle:
- Yeni agent ekleme (yeni domain/specialization)
- Phase optimizasyonu (token tasarrufu/kalite)
- Hata düzeltme
- Çeviri (İngilizce versiyon)

**Issue açmadan önce**: `~/.claude/orchestrator/<slug>/` altındaki artifacts'ı sil (kişisel proje verisi olabilir).

---

## 📝 Lisans

MIT © [hedrom7](https://github.com/hedrom7)

---

<div align="center">

**Made with 🧠 by Claude Code Agent Teams**

[⬆ Başa dön](#-claude-agent-system)

</div>
