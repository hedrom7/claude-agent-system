#!/bin/bash
# orchestrate-pipeline.sh — Agent'ları gerçekten çalıştırır, izler, fazları otomatik geçer
# Kullanım: orchestrate-pipeline.sh <proje-adı> <proje-dizini>

PROJECT_NAME="${1:-todo-app}"
PROJECT_DIR="${2:-/Users/hedrom/Desktop/adsdsa/todo-app}"
BASE="$HOME/.claude/orchestrator/$PROJECT_NAME"
RESULTS="$BASE/results"
LOG="$BASE/pipeline.log"
mkdir -p "$RESULTS"

log() { echo "[$(date '+%H:%M:%S')] $*" | tee -a "$LOG"; }

# ─── Agent'ı kuyruğa AL ve GERÇEKTEN ÇALIŞTIR ───────────────────────────────
run_agent() {
  local agent="$1"
  local task="$2"
  local result_file="$RESULTS/${agent}.md"

  # 1) Görsel kuyruk için spawn-agent.sh
  ~/.claude/scripts/spawn-agent.sh "$agent" "$PROJECT_DIR" "$task" >> "$LOG" 2>&1

  local work_dir="$BASE/agents/$agent"
  mkdir -p "$work_dir"

  # 2) Sonuç dosyasını sıfırla, başlangıç damgası ekle
  echo "# $agent" > "$result_file"
  echo "started_at: $(date '+%Y-%m-%dT%H:%M:%S')" >> "$result_file"
  echo "" >> "$result_file"

  # 3) GERÇEKTEN ÇALIŞTIR — claude CLI, arka planda, dangerously-skip-permissions
  (
    cd "$work_dir"
    claude --dangerously-skip-permissions -p "$task" >> "$result_file" 2>&1
    echo "" >> "$result_file"
    echo "---" >> "$result_file"
    echo "status: TAMAMLANDI" >> "$result_file"
    echo "completed_at: $(date '+%Y-%m-%dT%H:%M:%S')" >> "$result_file"
  ) &

  local pid=$!
  log "✓ ÇALIŞIYOR: $agent (PID: $pid)"
  echo $pid
}

# ─── Fazın tamamlanmasını bekle ───────────────────────────────────────────────
wait_phase() {
  local phase_name="$1"
  shift
  local agents=("$@")
  local timeout=600  # 10 dakika max
  local elapsed=0

  log "⏳ $phase_name tamamlanması bekleniyor: ${agents[*]}"

  while true; do
    local done_count=0
    for agent in "${agents[@]}"; do
      if grep -q "status: TAMAMLANDI" "$RESULTS/${agent}.md" 2>/dev/null; then
        ((done_count++))
      fi
    done

    if [ "$done_count" -eq "${#agents[@]}" ]; then
      log "✅ $phase_name TAMAMLANDI (${#agents[@]}/${#agents[@]} agent)"
      return 0
    fi

    if [ "$elapsed" -ge "$timeout" ]; then
      log "⚠️  $phase_name ZAMAN AŞIMI ($elapsed sn) — mevcut sonuçlarla devam"
      return 1
    fi

    log "   → $done_count/${#agents[@]} hazır, 30sn bekliyor..."
    sleep 30
    ((elapsed+=30))
  done
}

# ─── Sonuçları oku ve özet çıkar ─────────────────────────────────────────────
read_phase_results() {
  local phase_name="$1"
  shift
  local agents=("$@")
  local summary_file="$BASE/phase-summary-${phase_name}.md"

  log "📖 $phase_name sonuçları okunuyor..."
  {
    echo "# $phase_name — Faz Özeti"
    echo "generated_at: $(date '+%Y-%m-%dT%H:%M:%S')"
    echo ""
    for agent in "${agents[@]}"; do
      local rf="$RESULTS/${agent}.md"
      echo "## $agent"
      if [ -f "$rf" ]; then
        # Son 100 satırı al (genellikle asıl içerik sonda)
        tail -100 "$rf"
      else
        echo "(Sonuç dosyası bulunamadı)"
      fi
      echo ""
      echo "---"
      echo ""
    done
  } > "$summary_file"

  log "📄 Özet kaydedildi: $summary_file"
  cat "$summary_file"
}

# ════════════════════════════════════════════════════════════════════════════
# FAZ 1 — PLANLAMA EKİBİ (Paralel)
# ════════════════════════════════════════════════════════════════════════════
log "═══════════════════════════════════════"
log "🚀 FAZ 1 BAŞLIYOR — PLANLAMA EKİBİ"
log "Proje: $PROJECT_DIR"
log "═══════════════════════════════════════"

PHASE1_AGENTS=()

run_agent "product-manager" \
"Sen bu Todo uygulaması projesinin Product Manager'ısın. Görev: Next.js 14 App Router + TypeScript + Tailwind + Supabase stack ile Todo MVP PRD'sini yaz. İçermesi ZORUNLU: (1) MVP kapsam kararı — hangi özellikler var (CRUD todo, auth, kategoriler, öncelik, tarih) hangisi MVP sonrası (AI, işbirliği, entegrasyon). (2) 5 kullanıcı hikayesi acceptance kriterleriyle. (3) Teknik stack kararı gerekçesiyle. (4) Başarı metrikleri. (5) MVP tanımı: hangi özelliklerin TAMAMI bitmeden deploy edilemez. Çıktı: tam PRD belgesi. Sonucu $RESULTS/product-manager.md dosyasına yaz."
PHASE1_AGENTS+=("product-manager")

run_agent "sales-deal-strategist" \
"Todo uygulaması go-to-market stratejisi yaz. Zorunlu bölümler: (1) ICP — ideal kullanıcı profili kim, B2C mi B2B mi? (2) Rakip matrisi: Todoist, TickTick, Notion, Things 3 — fiyat/özellik/hedef kitle karşılaştırması. (3) Farklılaşma açısı — neden bu Todo uygulaması? Bir 'neden biz' cümlesi. (4) Fiyatlandırma modeli — freemium vs paid, price points. (5) İlk 90 gün: ilk 100 kullanıcıyı nereden, nasıl kazanırız? Kanallar, taktikler, bütçe varsayımları. Çıktı: actionable GTM plan. Sonucu $RESULTS/sales-deal-strategist.md dosyasına yaz."
PHASE1_AGENTS+=("sales-deal-strategist")

run_agent "design-ux-researcher" \
"Todo uygulaması UX araştırması ve tasarım kararları belgesi hazırla. Zorunlu: (1) 3 kullanıcı personası — isim, meslek, kullanım senaryosu, acı noktaları. (2) Ana user journey: todo oluşturma, tamamlama, filtreleme — her adımda duygu/sürtünme haritası. (3) Rakip UX analizi: Todoist'in iyi/kötü UX'i, Linear'ın iyi/kötü UX'i. (4) MVP için kritik UX kararları: navigasyon yapısı (sidebar mı? top nav mi?), todo oluşturma akışı (modal mı inline mı?), mobile-first mi desktop-first mi, boş durum tasarımı. (5) Kaçınılması gereken UX anti-pattern'lar. Sonucu $RESULTS/design-ux-researcher.md dosyasına yaz."
PHASE1_AGENTS+=("design-ux-researcher")

run_agent "product-trend-researcher" \
"2024-2025 task management uygulama trendlerini araştır ve Todo MVP için stratejik öneriler yaz. Zorunlu: (1) Sektördeki top 5 trend (AI entegrasyonu, offline-first, fokus modu, vs). (2) Next.js ile yapılmış başarılı productivity uygulamaları — ne öğrenebiliriz? (3) 'Winner feature' önerisi — rakiplerden sıyrılacak, build edilmesi 1-2 gün sürecek ama kullanıcının aklında kalacak TEK özellik. (4) PWA stratejisi — ne zaman, nasıl? (5) Teknik trend: React Server Components Todo uygulamasında nasıl kullanılmalı? Sonucu $RESULTS/product-trend-researcher.md dosyasına yaz."
PHASE1_AGENTS+=("product-trend-researcher")

run_agent "product-sprint-prioritizer" \
"Todo uygulaması Next.js MVP için 3 sprint planı yaz. Her sprint: hedef, teslim edilecekler, story point tahmini, bağımlılıklar. Sprint 1 (Hafta 1-2): Temel CRUD + Next.js App Router yapısı + Supabase auth + temel UI. Sprint 2 (Hafta 3): Kategoriler + öncelik + tarih + filtreler + polish. Sprint 3 (Hafta 4): Performans + PWA + deployment + monitoring. Her sprint için 'Definition of Done' yaz. Hangi özellikler sprint 1'e SOKULAMAZ (MVP sonrası backlog). Sonucu $RESULTS/product-sprint-prioritizer.md dosyasına yaz."
PHASE1_AGENTS+=("product-sprint-prioritizer")

run_agent "design-ui-designer" \
"Todo uygulaması Next.js + Tailwind + shadcn/ui için tam tasarım sistemi ve bileşen mimarisi belgesi hazırla. Zorunlu: (1) Renk paleti — primary/secondary/accent/neutral/error hex kodlarıyla, dark mode karşılıklarıyla. (2) Tipografi — font seçimi (Inter? Geist?), heading h1-h4 ve body size/weight sistemi. (3) Spacing sistemi — 4px base grid, bileşen içi padding kuralları. (4) Bileşen listesi ve öncelikleri: TodoCard, TodoList, AddTodoForm, FilterBar, Sidebar/Navigation, EmptyState, LoadingState — her biri için props ve state tanımı. (5) Animasyon/transition kuralları — ne animate edilmeli, ne edilmemeli. Sonucu $RESULTS/design-ui-designer.md dosyasına yaz."
PHASE1_AGENTS+=("design-ui-designer")

# Fazı bekle
wait_phase "FAZ_1_PLANLAMA" "${PHASE1_AGENTS[@]}"
PHASE1_STATUS=$?

# Sonuçları oku
read_phase_results "FAZ_1_PLANLAMA" "${PHASE1_AGENTS[@]}"

log "═══════════════════════════════════════"
log "🎨 FAZ 2 BAŞLIYOR — FRONTEND GELİŞTİRİCİ"
log "═══════════════════════════════════════"

# ════════════════════════════════════════════════════════════════════════════
# FAZ 2 — FRONTEND GELİŞTİRİCİ (Faz 1 planlarını kullanarak)
# ════════════════════════════════════════════════════════════════════════════

# Faz 1 özetini al
PLAN_CONTEXT=""
for agent in "${PHASE1_AGENTS[@]}"; do
  rf="$RESULTS/${agent}.md"
  [ -f "$rf" ] && PLAN_CONTEXT="$PLAN_CONTEXT\n\n### $agent sonucu:\n$(tail -50 "$rf")"
done

FRONTEND_TASK="Sen bu Todo uygulamasının Frontend Developer'ısın. Proje dizini: $PROJECT_DIR.

PLANLAMA EKİBİNİN KARARLARI:
$PLAN_CONTEXT

GÖREVİN: Yukarıdaki planları kullanarak $PROJECT_DIR dizininde Next.js 14 App Router + TypeScript + Tailwind CSS Todo uygulaması frontend'ini GERÇEKTEN KODLA. Yapman gerekenler:
1. next create-app ile proje başlat (zaten varsa temizle)
2. shadcn/ui kur ve konfigüre et
3. Supabase client kur (supabase-js)
4. Sayfa yapısı: app/page.tsx (todo listesi), app/layout.tsx (sidebar layout)
5. Bileşenler: TodoCard, TodoList, AddTodoForm, FilterBar, Sidebar — GERÇEK çalışan kod
6. Supabase bağlantısı için .env.example dosyası
7. Mock data ile çalışan demo (Supabase olmadan da açılsın)
8. Tüm kod TypeScript strict, tüm UI responsive ve dark mode destekli

Sonucu $RESULTS/engineering-frontend-developer.md dosyasına yaz (status + değişiklikler listesi)."

run_agent "engineering-frontend-developer" "$FRONTEND_TASK"
wait_phase "FAZ_2_FRONTEND" "engineering-frontend-developer"
read_phase_results "FAZ_2_FRONTEND" "engineering-frontend-developer"

log "═══════════════════════════════════════"
log "⚙️  FAZ 3 BAŞLIYOR — ALTYAPI EKİBİ"
log "═══════════════════════════════════════"

# ════════════════════════════════════════════════════════════════════════════
# FAZ 3 — ALTYAPI EKİBİ (Paralel)
# ════════════════════════════════════════════════════════════════════════════
PHASE3_AGENTS=()

run_agent "engineering-backend-architect" \
"Todo uygulaması backend mimarisi tasarla ve Supabase şemasını yaz. Proje: $PROJECT_DIR. Zorunlu: (1) Supabase PostgreSQL şeması: todos tablosu (id, user_id, title, description, completed, priority, due_date, category_id, created_at), categories tablosu, profiles tablosu. (2) RLS (Row Level Security) politikaları — kullanıcı sadece kendi todo'larını görsün. (3) Supabase Edge Functions gerekli mi? Hangileri? (4) API tasarımı: Next.js route handlers mı, Supabase doğrudan mı? Karar ver ve gerekçe. (5) migration dosyalarını SQL olarak yaz. Çıktıyı $PROJECT_DIR/supabase/ dizinine yaz. Sonucu $RESULTS/engineering-backend-architect.md dosyasına yaz."
PHASE3_AGENTS+=("engineering-backend-architect")

run_agent "engineering-database-optimizer" \
"Todo uygulaması Supabase PostgreSQL veritabanı optimizasyonu. Proje: $PROJECT_DIR. Zorunlu: (1) Index stratejisi — hangi sorgular sık çalışır, hangi kolonlar index'lenmeli? (2) Query örnekleri — 'user'ın bugün biten todo'ları', 'kategoriye göre filtrele', 'tamamlanmamış öncelikli todo'lar' — optimize edilmiş SQL. (3) Realtime subscription stratejisi — hangi tablo değişikliklerini realtime dinleyelim? (4) Pagination stratejisi — cursor-based mi offset mi? (5) Connection pooling konfigürasyonu. $PROJECT_DIR/supabase/optimizations.sql dosyasına yaz. Sonucu $RESULTS/engineering-database-optimizer.md dosyasına yaz."
PHASE3_AGENTS+=("engineering-database-optimizer")

run_agent "engineering-devops-automator" \
"Todo uygulaması CI/CD ve deployment pipeline'ı kur. Proje: $PROJECT_DIR. Zorunlu: (1) GitHub Actions workflow: lint + type-check + build on PR, deploy to Vercel on main push. (.github/workflows/ci.yml ve deploy.yml yaz). (2) Vercel konfigürasyonu: vercel.json, environment variables listesi. (3) .env dosyaları: .env.local.example, .env.production.example — hangi değişkenler gerekli. (4) Pre-commit hooks: husky + lint-staged konfigürasyonu. (5) Monitoring: Vercel Analytics + Sentry entegrasyonu adımları. Tüm config dosyalarını $PROJECT_DIR altına yaz. Sonucu $RESULTS/engineering-devops-automator.md dosyasına yaz."
PHASE3_AGENTS+=("engineering-devops-automator")

run_agent "engineering-software-architect" \
"Todo uygulaması Next.js 14 yazılım mimarisi belgesi yaz. Proje: $PROJECT_DIR. Zorunlu: (1) Klasör yapısı kararları — app/ vs components/ vs lib/ vs hooks/ vs types/ — hangi dosya nereye gider kuralı. (2) State management — Zustand mı, Context mı, Server State (React Query/SWR) mı? Karar ver ve örnek kod. (3) Supabase SSR entegrasyonu — @supabase/ssr paketi kullanımı, cookies yönetimi, middleware.ts. (4) Hata yönetimi — error.tsx, not-found.tsx, loading.tsx kullanım kılavuzu. (5) Performance: Image optimization, lazy loading, bundle splitting stratejisi. Belgeyi $PROJECT_DIR/ARCHITECTURE.md olarak yaz. Sonucu $RESULTS/engineering-software-architect.md dosyasına yaz."
PHASE3_AGENTS+=("engineering-software-architect")

# Faz 3'ü bekle
wait_phase "FAZ_3_ALTYAPI" "${PHASE3_AGENTS[@]}"
read_phase_results "FAZ_3_ALTYAPI" "${PHASE3_AGENTS[@]}"

# ════════════════════════════════════════════════════════════════════════════
# PİPELİNE TAMAMLANDI
# ════════════════════════════════════════════════════════════════════════════
log "═══════════════════════════════════════"
log "🏁 TÜM PIPELINE TAMAMLANDI"
log "Sonuçlar: $RESULTS/"
log "═══════════════════════════════════════"

# Final durum raporu
echo "status: TAMAMLANDI" > "$BASE/pipeline-status.md"
echo "completed_at: $(date '+%Y-%m-%dT%H:%M:%S')" >> "$BASE/pipeline-status.md"
echo "" >> "$BASE/pipeline-status.md"
echo "## Tamamlanan Agent'lar" >> "$BASE/pipeline-status.md"
ls "$RESULTS/"*.md | while read f; do
  agent=$(basename "$f" .md)
  status=$(grep "^status:" "$f" 2>/dev/null | head -1)
  echo "- $agent: $status" >> "$BASE/pipeline-status.md"
done

cat "$BASE/pipeline-status.md"
