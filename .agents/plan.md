# 🗺️ Catasa — Master Implementation Plan & Roadmap

> **Proyek:** Catasa (`flutter_catasa`)  
> **Referensi Grand Design & Guardrails:** Lihat [.agents/skills.md](./skills.md)  
> **Pendekatan Delivery:** Offline-First MVP → Rich Gamification & Bento Analytics → Optional Cloud Sync & Social Saving Squads  
> **Status:** Planning Blueprint v1.0

---

## 1. Ringkasan Eksekutif & Tujuan Plan

Dokumen ini memecah Grand Design Catasa menjadi rencana eksekusi bertahap yang terukur, mulai dari fondasi arsitektur Flutter (`material_ui` + `Drift` + `Provider` + `go_router`), **Cozy Bento Material You / Pixel / LineageOS Theme Studio**, **Cozy Pixel Art Companion & Bento Habitat**, **Core Money Tracker**, **Gamification Engine (Daily/Weekly/Monthly Budget → HP, Recovery Mode & Surplus Points)**, hingga **Reward Vault**.

### Target Deliverable per Milestone Besar
1. **Fase 0 — Foundation, Cozy Bento Kit & Pixel Companion Engine:** Struktur folder, dependencies, Drift database schema, Theme & Palette Engine (Light/Dark/AMOLED/Dynamic Color), komponen Cozy Bento primitives, dan `PixelCompanionWidget` + `BentoHabitatCard`.
2. **Fase 1 — MVP Core Money Tracker + Gamification Loop:** Onboarding/Financial Setup 4 langkah (termasuk pilih Cozy Companion starter), halaman inti standar aplikasi pencatatan uang (Beranda, Daftar Transaksi terkelompok per tanggal, Tambah/Edit Transaksi, Dompet & Kategori, Atur Budget Harian/Mingguan/Bulanan), serta Real-Time Overbudget HP + Recovery Mode & Surplus Points Engine.
3. **Fase 2 — Engagement, Analytics & Reward Vault:** Tantangan Hemat & Rutinitas Finansial, Milestone Badges, Reward Vault (Unlock Cozy Companions, Habitats, Palettes, Budget Shield, Health Elixir, Bento Skins), Bento Analytics (Donut, Bar, Surplus Heatmap Calendar, Trigger Insights), Local Notifications, Privacy Mode, dan Export CSV/JSON.
4. **Fase 3 — Cloud Sync, Auth & Optional Social (Post-MVP):** Custom Backend (`Bun + Hono + Drizzle + PostgreSQL 16 + Redis 7` mengikuti arsitektur `Freeme_backend`), Multi-Device Sync, Saving Squads (privacy-first), ekspansi sprite pack via Cloudflare R2, dan Monetisasi Etis (*Catasa+*).
5. **Fase 4 (Fase Akhir) — Quick Features & OS Home Screen Widgets:** Android Material You / Pixel Bento Widgets & iOS WidgetKit (*Companion & Budget Pulse Widget*, *1-Tap Quick-Add Widget*), App Launcher Shortcuts, Android Quick Settings Tile, dan Quick-Add Notification/Clipboard helper.

---

## 2. Alur Sistem & User Journey (End-to-End)

### 2.1 User Lifecycle & Navigation Flow

```mermaid
flowchart TD
    A["Splash Screen\n(Init Drift DB & Theme)"] --> B{"Sudah Setup\nFinancial Profile?"}
    B -- Tidak --> C["Bento Onboarding\n(3 Slide Nilai Utama)"]
    C --> D1["Setup 1: Nama, Pilih Cozy Companion\n& Tema/Palette Awal"]
    D1 --> D2["Setup 2: Dompet Awal\n(Tunai, Bank, E-Wallet) & Saldo"]
    D2 --> D3["Setup 3: Set Budget\nHarian, Mingguan & Bulanan\n(+ Tanggal Gajian)"]
    D3 --> D4["Setup 4: Tujuan Keuangan\n(Multi-Select Persona)\n→ Init 100 HP & Starter Quest"]
    D4 --> E["Main Shell\n(M3 NavigationBar + Quick-Add FAB)"]
    B -- Ya --> S["Auto-Settle Periode\nKemarin / Minggu / Bulan\n(Tampilkan Summary Card jika ada)"]
    S --> E

    E --> T1["🏠 Beranda (Cozy Bento)\nHabitat + Companion, HP/Level/Poin,\nTriple Budget, Saldo, Transaksi Terbaru"]
    E --> T2["📊 Analitik (Bento)\nCashflow, Kategori Donut,\nHeatmap Surplus, Riwayat Siklus"]
    E --> T3["🎯 Misi & Tantangan\nTantangan Hemat, Rutinitas,\nMilestones, No-Spend Confirm"]
    E --> T4["⚙️ Profil & Studio\nTheme Studio, Reward Vault,\nDompet, Kategori, Backup/Export"]
    E -.-> FAB["➕ Quick-Add Sheet\n(Catat Expense / Income / Transfer\ndalam < 3 detik)"]
```

### 2.2 Alur Data & Gamification Engine (Sequence)

```mermaid
sequenceDiagram
    participant U as User (Quick-Add Sheet)
    participant P as TransactionProvider
    participant R as FinanceRepository
    participant DB as Drift SQLite (Atomic TX)
    participant GE as GameEngineService
    participant UI as Bento Dashboard

    U->>P: Simpan Expense Rp 45.000 (Makan)
    P->>R: recordTransaction(tx)
    R->>DB: BEGIN TRANSACTION
    R->>DB: Insert transaction & update wallet balance
    R->>DB: Query total spent hari/minggu/bulan aktif
    R->>GE: evaluateActiveBudgetImpact(spent, budgets, currentRecord)
    GE-->>R: Return BudgetEvaluation(hpDelta, status, newlyTriggeredTier)
    R->>DB: Update user_game_stats (HP) & budget_period_records
    R->>DB: COMMIT TRANSACTION
    DB-->>P: Emit reactive stream update
    P-->>UI: Update Bento Progress + Haptic + Feedback Banner (Aman / Warning / -HP)
```

### 2.3 State Machine Periode Budget (Harian / Mingguan / Bulanan)

```mermaid
stateDiagram-v2
    [*] --> Active: Periode dimulai (00:00 / Payday)
    Active --> Warning: Spent >= 80% Budget
    Warning --> Overbudget: Spent > 100% Budget (-HP incremental)
    Active --> Overbudget: Transaksi besar langsung > 100% (-HP)
    Overbudget --> Warning: User edit/hapus typo (HP di-reconcile)
    Overbudget --> Active: User edit/hapus typo (HP pulih penuh)
    Active --> SettledSurplus: Periode berakhir + Aktivitas/No-Spend (+Pts, +XP, +HP Regen)
    Warning --> SettledSurplus: Periode berakhir <= 100% (+Base Pts, +XP, +HP Regen)
    Active --> SettledGhost: Periode berakhir tanpa aktivitas & tanpa No-Spend (0 Pts, 0 HP)
    Overbudget --> SettledOverbudget: Periode berakhir > 100% (Catat Riwayat, Streak Reset)
```

---

## 3. Skema Database Lokal (`Drift` SQLite)

Semua nominal uang disimpan sebagai `INTEGER` (Rupiah bulat / minor units).

```mermaid
erDiagram
    USER_PROFILE ||--|| USER_GAME_STATS : has
    WALLETS ||--o{ TRANSACTIONS : contains
    CATEGORIES ||--o{ TRANSACTIONS : classifies
    BUDGET_CONFIGS ||--o{ BUDGET_PERIOD_RECORDS : tracks
    USER_GAME_STATS ||--o{ GAME_EVENT_LOGS : logs
    USER_GAME_STATS ||--o{ OVERBUDGET_REFLECTIONS : records
    REWARD_ITEMS ||--o{ USER_REWARDS : unlocked_by

    USER_PROFILE {
        text id PK
        text display_name
        text currency_code
        int payday_day
        int week_start_day
        text financial_goals_json
        text active_companion_id
        text active_habitat_id
        text theme_mode
        text active_palette_id
        bool use_dynamic_color
        bool hide_balance_mode
        bool is_onboarded
        datetime created_at
    }

    USER_GAME_STATS {
        text user_id PK
        int hp
        int max_hp
        bool is_recovery_mode
        bool recovery_reflection_claimed
        int level
        int xp
        int xp_to_next_level
        int points
        int current_healthy_streak
        int longest_healthy_streak
        int total_surplus_days
        int total_overbudget_days
        int budget_shield_count
        int health_elixir_count
        datetime updated_at
    }

    OVERBUDGET_REFLECTIONS {
        text id PK
        text trigger_tag
        text note
        text period_type
        text period_key
        datetime created_at
    }

    WALLETS {
        text id PK
        text name
        text type
        int balance
        text icon_name
        int sort_order
        bool is_archived
    }

    CATEGORIES {
        text id PK
        text name
        text type
        text icon_name
        text color_token
        bool is_default
        bool is_archived
    }

    TRANSACTIONS {
        text id PK
        text wallet_id FK
        text destination_wallet_id
        text category_id FK
        text type
        int amount
        text note
        datetime occurred_at
        bool is_shielded
        datetime created_at
        datetime updated_at
    }

    BUDGET_CONFIGS {
        text id PK
        text period_type
        int limit_amount
        datetime effective_from
        bool is_active
    }

    BUDGET_PERIOD_RECORDS {
        text id PK
        text period_type
        text period_key
        int budget_limit
        int total_spent
        int hp_penalty_applied
        int points_awarded
        int xp_awarded
        bool no_spend_confirmed
        bool budget_modified
        text status
        datetime settled_at
    }

    CHALLENGES {
        text id PK
        text title
        text description
        text kind
        text difficulty
        text schedule_type
        text checklist_json
        int reward_points
        int reward_xp
        bool is_archived
    }

    REWARD_ITEMS {
        text id PK
        text category
        text name
        text description
        int price_points
        text metadata_json
        bool is_feature_flagged
    }

    USER_REWARDS {
        text item_id PK
        int quantity
        bool is_equipped
        datetime acquired_at
    }
```

> **Unique Constraint Wajib:** `UNIQUE(period_type, period_key)` pada `budget_period_records` (contoh `('daily', '2026-12-21')`, `('weekly', '2026-W52')`, `('monthly', '2026-12')`) untuk menjamin settlement idempoten.

---

## 4. Keputusan Arsitektur (Architectural Decision Records / ADR)

| ADR | Keputusan | Alasan | Alternatif yang Ditolak |
|---|---|---|---|
| **ADR-01: Local-First Storage** | **`Drift` (SQLite)** + `shared_preferences` | Transaksi keuangan bersifat relasional, perlu query agregasi per hari/minggu/bulan/kategori, transaksi atomik, dan 100% offline. | `Hive`/`SharedPreferences` saja (sulit untuk query agregasi & integrity constraint). |
| **ADR-02: State Management** | **`Provider` (`ChangeNotifier`)** + Clean Repository & Pure-Dart Services | Konsisten dengan codebase `Freeme`, boilerplate rendah, mudah dirawat, dan sangat kompatibel dengan stream `Drift`. | `BLoC` (terlalu verbose untuk MVP), `GetX` (anti-pattern coupling & sudah ditinggalkan di Freeme). |
| **ADR-03: Routing** | **`go_router`** | Mendukung declarative Onboarding Guard, StatefulShellRoute (menjaga state tab Bento NavigationBar), dan deep linking notifikasi. | `onGenerateRoute` manual. |
| **ADR-04: Dynamic Material You** | **`material_ui`** + `ColorScheme.fromSeed` + `dynamic_color` + `ThemeExtension` | Mengikuti setup native Flutter 3.47 workspace sekaligus mendukung ekstraksi warna wallpaper Android 12+, preset Pixel/LineageOS, dan AMOLED Black. | Hardcoded static `AppColors` seperti Freeme (tidak mendukung multi-theme). |
| **ADR-05: Cozy Pixel Art Companion** | **`PixelCompanionWidget` (`FilterQuality.none`) + Built-in Pixel-Matrix Fallback & Drop-In PNG Sprites** | Memberikan pengalaman *cozy pixel pet* sejak build pertama tanpa terhambat produksi aset, sekaligus siap *drop-in swap* ke sprite PNG komersial (`Kenney.nl` CC0 / `itch.io` / `LibreSprite`) di `assets/sprites/` dan dipisahkan bersih lewat `BentoHabitatCard`. | Memakai avatar manusia full-body (kurang pas di Bento) atau menunggu aset final selesai baru bisa mulai coding. |
| **ADR-06: Optional Cloud Backend (Fase 3)** | **Bun + Hono + Drizzle ORM + PostgreSQL 16 + Redis 7** | Re-use arsitektur & keahlian dari `Freeme_backend`, biaya VPS sangat efisien, dan tidak menghambat rilis MVP lokal. | Firebase Firestore (biaya read/write agregasi keuangan tinggi). |

---

## 5. Daftar Dependency (`pubspec.yaml` Bertahap)

### Fase 0 – Fase 1 (MVP Inti)
| Package | Fungsi |
|---|---|
| `material_ui` *(sudah terpasang)* | Core Material 3 / Material You UI library |
| `provider` | State management (`MultiProvider`, `ChangeNotifier`) |
| `go_router` | Declarative routing, shell navigation, onboarding guard |
| `drift`, `drift_flutter` (atau `sqlite3_flutter_libs` + `path_provider`) | Database SQLite lokal tipe-aman & reaktif |
| `shared_preferences` | Cache instan preferensi tema/palette sebelum DB mount |
| `dynamic_color` | Material You wallpaper accent color extraction (Android 12+) |
| `intl` | Format mata uang `Rp 150.000` (`id_ID`) & tanggal lokal |
| `uuid` | Generasi ID unik offline-friendly (siap cloud sync nanti) |
| `dev: drift_dev`, `dev: build_runner` | Code generation tabel & DAO Drift |

### Fase 2 (Analytics, Notifikasi & Export)
| Package | Fungsi |
|---|---|
| `fl_chart` | Grafik Bento (Category Donut, Cashflow Bar Chart) bertema Material You |
| `flutter_local_notifications` + `timezone` | Pengingat catat pengeluaran malam & notifikasi surplus harian (\$0 biaya) |
| `share_plus` + `csv` | Ekspor laporan transaksi CSV & backup JSON lokal |
| `google_fonts` *(atau bundled font `.ttf`/`.otf`)* | Font `Plus Jakarta Sans` / `Manrope` (disarankan **bundled offline** agar konsisten tanpa internet!) |

---

## 6. Roadmap Eksekusi Detail (Task Breakdown)

### 🏗️ Fase 0 — Fondasi, Cozy Theme Studio & Pixel Companion Kit
**Target:** Proyek memiliki pondasi bersih, sistem multi-tema Pixel/LineageOS bernuansa *cozy* berjalan mulus, dan komponen Bento + Cozy Pixel Companion siap dipakai.

- [x] **0.1 Setup Dependencies & Struktur Folder**
  - Tambahkan dependencies Fase 0–1 di `pubspec.yaml` dan siapkan struktur `lib/core/` + `lib/features/` (termasuk `features/companions/` dan `assets/sprites/`).
  - Setup `FeatureFlags` (`enableCharacterModule = true`, `enableCloudSync = false`).
- [x] **0.2 Cozy Material You / Pixel / LineageOS Theme Engine**
  - Implementasi `CatasaSemanticColors` (`ThemeExtension`) untuk warna surplus, warning, danger, points, health (dengan harmonisasi warna yang hangat & tidak menusuk mata).
  - Implementasi `PaletteCatalog` (Dynamic Wallpaper + 6 palet gratis: *Pixel Sage, LineageOS Teal, Pixel Ocean, Terracotta Clay, Pixel Iris, Monochrome Ink* + 4 palet unlockable).
  - Implementasi `AppTheme.build(palette, mode)` mencakup **Light (warm tinted)**, **Dark (warm charcoal)**, dan **AMOLED Pure Black** (dengan outline halus `outlineVariant`).
  - Implementasi `ThemeProvider` dengan persistensi `shared_preferences` agar tidak ada flash/blink saat app dibuka.
- [x] **0.3 Cozy Bento & Pixel Companion Kit (`lib/core/widgets/` & `features/companions/`)**
  - `BentoCard` (radius 24/28, tonal container variant, AMOLED hairline border, tap ripple lembut M3).
  - `BentoMetricTile` (angka tabular responsif dengan `FittedBox`, label, & semantic pill).
  - `M3SegmentedProgressBar` / `BudgetProgressRing` (rounded caps, warna semantik dinamis berdasarkan persentase).
  - `GroupedSettingsContainer` (gaya Pixel/LineageOS settings list).
  - `PixelCompanionWidget` (`FilterQuality.none`, animasi idle halus 2-frame, built-in pixel-matrix untuk 3 starter *Mochi*, *Kobo*, *Poko* × 5 mood: `prima`, `waspada`, `recovery`, `surplus`, `shielded` + support drop-in PNG sprite).
  - `BentoHabitatCard` (rumah mini Companion yang adaptif siang/malam sesuai Light/Dark/AMOLED + *Cozy Speech Pill* empatik).
- [x] **0.4 Local Database Foundation (SQLite `sqflite` + `SharedPreferences` fallback)**
  - Definisikan seluruh tabel inti (`user_profile`, `user_game_stats`, `wallets`, `categories`, `transactions`, `budget_configs`, `budget_period_records`, `overbudget_reflections`, `challenges`, `reward_items`, `user_rewards`, `game_event_logs`).
  - Seed default kategori Indonesia (*Makan & Minum, Transportasi, Belanja, Tagihan, Hiburan, Kesehatan, Pendidikan, Lainnya* untuk Expense; *Gaji, Bonus, Freelance, Investasi, Lainnya* untuk Income) & starter reward items.
- [x] **0.5 Routing Shell (`NavigationBar` + `IndexedStack` + Onboarding Gate)**
  - Konfigurasi `GoRouter` dengan redirect onboarding dan `StatefulShellRoute.indexedStack` untuk 4 tab `NavigationBar` + FAB Quick-Add.

---

### 🚀 Fase 1 — MVP Core Money Tracker & Gamification Engine
**Target:** Aplikasi bisa digunakan harian end-to-end untuk mencatat keuangan, memantau 3 budget, merasakan pengurangan HP saat overbudget, dan memperoleh poin saat surplus.

- [x] **1.1 Pure-Dart Core Engines (`features/gamification/domain/`)**
  - `DateCycleHelper`: Kalkulator period key harian (`YYYY-MM-DD`), mingguan (`YYYY-Www`), dan bulanan berbasis **Payday Day** (handling aman untuk bulan 28/29/30/31 hari).
  - `BudgetCalculator`: Agregasi total spending per periode, rasio pemakaian, sisa budget, dan saran auto-split bulanan → mingguan → harian.
  - `GameEngineService`:
    - Evaluasi incremental HP penalty untuk overbudget harian, mingguan, bulanan + deteksi *Last-Stand Budget Shield*.
    - Reconcile HP saat transaksi diedit/dihapus pada periode aktif (*typo safety*).
    - **Financial Recovery Mode Handler (Opsi 4):** Saat `HP = 0` → reset ke `30/100 HP`, `is_recovery_mode = true`, multiplier `0.5x`, streak terhenti, data transaksi & Level aman; mendukung 2 jalur bangkit: (a) 1-tap *Refleksi Pemicu* (`+20 HP` + *Accelerated Regen* `+25 HP` on-budget / `+35 HP` *No-Spend Day*, exit otomatis saat `HP >= 80`), dan (b) *Instant Bailout* (`50 Poin` / `1x Health Elixir` → langsung `100 HP`).
    - Perhitungan surplus points, streak multiplier, XP, multi-level-up, & HP regen.
  - `PeriodSettlementService`: Settlement idempoten untuk periode yang telah lewat (mendukung *No-Spend Day* confirmation & *Ghost Day* prevention).
  - **Unit Tests Wajib:** Minimal 20 test cases yang memverifikasi seluruh formula & edge cases di atas.
- [x] **1.2 Cozy Bento Onboarding & 4-Step Financial Setup**
  - 3 slide onboarding Bento hangat yang menjelaskan konsep *Catat Cepat → Jaga Budget → Rawat Companion & Panen Poin*.
  - Step 1: Display Name + Pilih **Cozy Companion Starter** (*Mochi*, *Kobo*, atau *Poko* dengan live pixel preview) + Live Theme/Palette Quick Picker.
  - Step 2: Setup Dompet Awal (*Tunai*, *Rekening Bank*, *E-Wallet*) & saldo awal.
  - Step 3: Setup Budget **Bulanan, Mingguan, Harian** (dengan Smart Auto-Split & pilih Tanggal Gajian).
  - Step 4: Pilih Tujuan Keuangan (multi-select) → inisialisasi `100 HP`, `Level 1`, `0 Poin` → masuk Dashboard dengan sapaan hangat Companion.
- [x] **1.3 Quick-Add Transaction Flow (Kecepatan < 3 Detik)**
  - Modal Bottom Sheet bergaya Material 3 (`showModalBottomSheet` rounded 28dp) dengan:
    - M3 `SegmentedButton`: `Pengeluaran` | `Pemasukan` | `Transfer`.
    - Keypad angka besar / input nominal terformat otomatis (`Rp 25.000`).
    - Chip pilih Dompet & Grid Ikon Kategori 1-tap.
    - Tanggal/waktu (default `Hari Ini`) & catatan opsional.
    - Live Preview Impact: menampilkan mini-banner *"Sisa budget harian setelah transaksi ini: Rp XX.XXX"* atau *"⚠️ Overbudget harian (-5 HP)"* sebelum menekan Simpan!
- [x] **1.4 Halaman Inti MVP (Pola Money Tracker Standar dalam Gaya Cozy Bento)**
  > *Catatan Scope:* Struktur dan detail halaman dibuat simpel & familiar seperti aplikasi pencatatan uang pada umumnya dulu, lalu diperkaya secara iteratif di fase berikutnya.
  - **Beranda (`Dashboard`):**
    - **Tile 1 (Hero Cozy Habitat & Health):** `BentoHabitatCard` (Cozy Pixel Companion + *Cozy Speech Pill*), `HP` bar (*Prima / Waspada / Kritis / Mode Pemulihan*), `Level`, `XP`, `Poin`, `Streak`, & tombol 1-tap **Privacy Blur (Hide Balance)**. Saat `is_recovery_mode == true`, tampil *cozy resting* + banner *Recovery Mode* ala Pixel *Battery Saver* + CTA cepat (*Refleksi `+20 HP`* / *Bailout*).
    - **Tile 2 (Triple Budget Pulse):** Progress **Harian** (utama) + sub-tile **Mingguan** & **Bulanan** (tap untuk atur budget).
    - **Tile 3 (Ringkasan Cepat 2-Kolom):** *Total Saldo Dompet* & *Pemasukan/Pengeluaran Hari Ini* (plus tombol 1-tap *"Konfirmasi No-Spend Day"* bila belum ada pengeluaran).
    - **Tile 4 (Settlement Summary Banner):** Muncul otomatis saat pergantian hari/minggu/bulan bila ada klaim surplus.
    - **Tile 5 (Transaksi Terbaru):** 5 transaksi terakhir dengan tautan *Lihat Semua*.
  - **Daftar Transaksi (`Transactions`):** Daftar transaksi terkelompok per tanggal (Hari Ini, Kemarin, dst.) dengan ringkasan subtotal harian, filter tipe (`Semua / Pengeluaran / Pemasukan / Transfer`), filter dompet/kategori, pencarian catatan, serta tap untuk **Detail / Edit / Hapus** (terhubung ke *typo-safety* HP reconciliation).
- [x] **1.5 Manajemen Dompet, Kategori & Pengaturan Budget**
  - CRUD Dompet (tambah/edit/arsip, penyesuaian saldo).
  - CRUD Kategori kustom.
  - Halaman **Atur Budget** untuk mengubah $B_d$, $B_w$, $B_m$, dan Tanggal Gajian (dengan aturan *Budget Lock* agar adil).

---

### ✨ Fase 2 — Reward Vault, Tantangan, Bento Analytics & Polish
**Target:** Retensi jangka panjang kuat, poin memiliki nilai tukar nyata, dan insight keuangan lengkap.

- [x] **2.1 Reward Vault (Toko Penukaran Poin)**
  - Katalog tab: `Companion` | `Habitat` | `Tema & Palette` | `Utility (Shield & Elixir)` | `Gaya Bento & Badge`.
  - Transaksi tukar poin atomik di SQLite (validasi saldo poin cukup, cegah double-purchase untuk item permanen, langsung bisa di-equip ke Dashboard).
  - Implementasi mekanik **`Budget Shield`** (*Last-Stand Prompt* saat pengeluaran darurat memicu overbudget) dan **`Health Elixir`** (*Instant Bailout* dari *Recovery Mode*).
- [x] **2.2 Tantangan Hemat, Rutinitas Finansial & Milestones**
  - **Tantangan Hemat:** Preset & kustom (*No-Coffee-Shop Day*, *Bawa Bekal*, *Zero Impulse Buy*) → selesai memberi `+Poin` & `+XP`.
  - **Rutinitas Finansial:** Checklist harian/mingguan/bulanan (*Catat pengeluaran malam*, *Bayar tagihan tepat waktu*, *Sisihkan dana darurat*) → reward `+Poin` & `+XP` **tanpa penalti HP** (adaptasi aturan Rutinitas Freeme).
  - **Milestones Grid:** 6+ lencana streak sehat (`3, 7, 30, 90, 180, 365 hari`) + milestone total surplus.
- [x] **2.3 Bento Analytics & Budget History Path**
  - Toggle periode (`Mingguan` / `Bulanan` / `Tahunan`).
  - Bento Donut Chart pengeluaran per kategori (selaras dengan ColorScheme aktif).
  - Bento Bar Chart tren Pemasukan vs Pengeluaran vs Garis Batas Budget.
  - **Calendar Heatmap:** Kalender bulanan yang mewarnai tiap tanggal: Hijau (Surplus), Kuning (Pas/No-Spend), Merah (Overbudget).
  - **Overbudget Trigger Insights & Smart Calibration:** Ringkasan tag pemicu dari `overbudget_reflections` (*Jajan/Impulsif*, *Nongkrong*, *Darurat*, *Budget Terlalu Ketat*) + banner otomatis saran kalibrasi budget jika *"Budget Terlalu Ketat"* muncul `>= 2x` dalam 30 hari.
  - **Riwayat Siklus Budget (*History Path*):** Timeline periode harian/mingguan/bulanan yang sudah selesai beserta surplus/overbudget dan poin/HP yang berubah.
- [x] **2.4 Theme & Palette Studio (Pixel / LineageOS Showcase)**
  - Live Preview Bento mini di bagian atas layar pengaturan.
  - Segmented selector: `Sistem` | `Terang` | `Gelap` | `AMOLED`.
  - Switch `Ikuti Warna Wallpaper (Material You)` (Android 12+).
  - Grid swatch warna interaktif untuk semua palet (terbuka vs terkunci → tap palet terkunci langsung menawarkan buka di Reward Vault!).
- [ ] **2.5 Local Notifications, Export & Backup**
  - Pengingat lokal terjadwal (jam 20:30 pengingat catat transaksi / konfirmasi No-Spend Day, notifikasi penutupan mingguan/bulanan).
  - Export transaksi ke **CSV** (siap buka di Excel/Sheets) dan Backup/Restore database penuh ke **JSON**.

---

### ☁️ Fase 3 — Cloud Sync, Auth, Social & Monetisasi (Post-MVP / Opsional)
**Target:** Ekspansi lintas perangkat dan keberlanjutan bisnis setelah MVP lokal tervalidasi pengguna.

- [ ] **3.1 Custom Backend (`catasa-api` — Bun + Hono + Drizzle + PostgreSQL 16 + Redis 7)**
  - Mengadopsi cetak biru `Freeme_backend` dengan modul khusus: `auth`, `sync` (delta offline-first sync dengan `idempotency_key`), `wallets`, `transactions`, `budgets`, `gamification`, `rewards`, dan `DELETE /v1/account` (Store Compliance).
- [ ] **3.2 Privacy-First Saving Squads (Adaptasi Clans Freeme)**
  - Tantangan hemat bersama teman/keluarga berbasis **% kepatuhan budget & streak** (bukan nominal gaji/saldo!).
  - Co-op Weekly Budget Goal (analogi *Weekly Boss*): squad menang jika rata-rata kepatuhan anggota `>= 85%`.
- [ ] **3.3 Ekspansi Koleksi Sprite & Habitat Dinamis (Cloudflare R2)**
  - Upgrade & perluas koleksi Cozy Pixel Art Companion (seasonal companions, aksesoris topi/syal pixel, dan habitat tematik) melalui Cloudflare R2 (`$0` egress) agar ukuran APK tetap ramping (<30 MB).
- [ ] **3.4 Monetisasi Etis (`Catasa+`)**
  - Free Tier selamanya gratis untuk pencatatan, 3-level budget, gamifikasi inti, & palet standar.
  - `Catasa+`: Cloud Multi-Device Sync, AI/Smart Categorization atau Scan Struk OCR, Analitik lanjutan, dan akses semua palet/tema eksklusif.

---

### ⚡ Fase 4 (Fase Akhir) — Quick Features & OS Home Screen Widgets
**Target:** Memangkas friksi pencatatan menjadi 1 ketukan langsung dari Home Screen / Quick Settings khas ekosistem Google Pixel & LineageOS.

- [ ] **4.1 Home Screen Bento Widgets (`home_widget` — Android Glance/Material You & iOS WidgetKit)**
  - **Widget 2×2 — *Daily Budget & Companion Pulse*:** Menampilkan sisa budget harian, HP bar mini, dan sprite Cozy Companion sesuai mood terbaru (mengikuti warna Material You OS).
  - **Widget 4×2 — *Cozy Bento Summary + Quick Add*:** Sisa budget harian/mingguan/bulanan + 3 tombol pintas kategori favorit (*Makan*, *Kopi*, *Transport*) langsung membuka Quick-Add Sheet terisi otomatis.
  - **Widget 2×1 — *Quick Balance Pill*:** Total saldo (menghormati mode *Privacy Blur*) + tombol `+`.
- [ ] **4.2 Quick Features (OS-Level Shortcuts & Fast Input)**
  - **App Launcher Shortcuts (`quick_actions`):** Long-press ikon Catasa untuk langsung loncat ke *Catat Pengeluaran*, *Catat Pemasukan*, atau *Konfirmasi No-Spend Day*.
  - **Android Quick Settings Tile (Khas Pixel / LineageOS):** Tile *"Catat Catasa"* di shade Quick Settings untuk mencatat transaksi dari layar mana saja.
  - **Preset Quick Templates:** Transaksi berulang 1-tap (misal *"Parkir Rp 2.000"*, *"Kopi Pagi Rp 18.000"*, *"Makan Siang Rp 25.000"*) & opsional quick-action di notifikasi pengingat malam.

---

## 7. Strategi Pengujian & Kriteria Verifikasi (Definition of Done)

Setiap fase dianggap **SELESAI** hanya jika memenuhi kriteria berikut:

1. **Static Analysis Clean:** `flutter analyze` menghasilkan `0 issues`.
2. **Unit Test Coverage (Domain Engine):**
   - `DateCycleHelperTest` (midnight rollover, payday tgl 25/28/31 di bulan Februari/kabisat).
   - `GameEngineServiceTest` (incremental overbudget HP, edit/hapus transaksi restore HP, HP=0 Recovery Mode + Last-Stand Shield + Refleksi `+20 HP` + exit `>= 80 HP` + Instant Bailout, surplus cap, streak multiplier, multi-level-up).
   - `PeriodSettlementServiceTest` (idempotensi settlement, ghost day vs No-Spend Day, budget lock rule).
3. **Database Integration Test (`Drift` in-memory):**
   - Transaksi atomik (insert expense → saldo dompet berkurang & total budget bertambah; transfer → netral terhadap budget; delete → saldo & HP ter-reconcile).
4. **Widget & Golden / Theme Verification:**
   - Smoke test rendering Dashboard, Quick-Add Sheet, & Theme Studio pada 3 mode (**Light**, **Dark**, **AMOLED**) dan lebar layar kecil (`360dp`) untuk memastikan nol `RenderFlex overflow`.
