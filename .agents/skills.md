# 💎 Catasa — Grand Design, Skills & Engineering Guardrails

> **Proyek:** Catasa (`flutter_catasa`) — Gamified Personal Money Tracker  
> **Inspirasi Alur Bisnis:** Adaptasi alur gamifikasi & retensi dari proyek referensi `~/Projects/Freeme` (Habit/Recovery Tracker → Personal Finance Tracker)  
> **Bahasa UI Utama:** Bahasa Indonesia (arsitektur siap i18n `id_ID` / `en_US`)  
> **Target Stack:** Flutter `>=3.47.0` (`package:material_ui/material_ui.dart`) · Dart `^3.14.0` · Offline-First (`Drift` SQLite) · `Provider` · `go_router`  
> **Fungsi Dokumen Ini:** Sumber kebenaran utama (*Single Source of Truth*) untuk Grand Design, Design System, Mekanik Gamifikasi, Arsitektur Kode, dan Guardrail ketat yang WAJIB dipatuhi oleh setiap developer & AI agent.

---

## 1. Visi Produk & Perbandingan dengan Freeme

**Catasa** adalah aplikasi pencatatan keuangan personal berbasis **gamifikasi disiplin anggaran (budget-discipline gamification)** dengan estetika **Cozy Bento Material You / Google Pixel / LineageOS** dan ditemani **Cozy Pixel Art Companion**. Alih-alih sekadar mencatat pengeluaran yang terasa kaku, menegangkan, atau membosankan, Catasa menghadirkan pengalaman finansial yang **hangat, menenangkan (*cozy*), dan suportif** — mengubah kepatuhan terhadap **Budget Harian, Mingguan, dan Bulanan** menjadi loop permainan yang sehat, memuaskan, dan tetap akurat secara finansial.

### 1.1 Matriks Adaptasi Bisnis: Freeme → Catasa

| Dimensi | Freeme (Referensi) | Catasa (Target Produk) | Prinsip Adaptasi |
|---|---|---|---|
| **Kategori** | Habit & Anti-PMO Recovery Tracker | Personal Money & Budget Tracker | Fokus berubah dari *menahan kecanduan* menjadi *mengendalikan cashflow & budget*. |
| **Onboarding / Diagnose** | 4 langkah (Nama → Gender → Avatar → Alasan Kuat) | 4 langkah (Nama, Pilih Cozy Companion & Tema → Dompet & Saldo Awal → Set Budget Harian/Mingguan/Bulanan → Tujuan Finansial) | Tetap 4 langkah personalisasi yang menghasilkan rekomendasi awal, namun 100% relevan dengan keuangan & **zero-friction** (bisa langsung mode lokal/guest). |
| **Aksi Inti Harian** | Timer Streak 24 jam + Set Goals ↔ Relapse | Catat Transaksi (`Expense`/`Income`/`Transfer`) + Konfirmasi *No-Spend Day* + Siklus Budget | Setiap transaksi langsung mengevaluasi konsumsi budget secara real-time. |
| **Mekanik Hukuman** | Relapse / Habit `-` → `-HP` | **Overbudget** (Harian / Mingguan / Bulanan) → **`-HP` proporsional** + *Financial Recovery Mode* saat `HP = 0` | Hukuman proporsional terhadap tingkat kelebihan budget, dengan *edit-safety* jika salah input dan pemulihan suportif (*cozy resting*). |
| **Mekanik Hadiah** | Streak selesai / Habit `+` / Rutinitas → `+EXP`, `+Coin`, `+Gem` | **Surplus / Under-Budget** (Harian / Mingguan / Bulanan) → **`+Poin (Catasa Points)`, `+XP`, `+HP Regen`, Streak Sehat** | Mendorong konsistensi hemat yang wajar (ada *cap* surplus agar tidak mendorong perilaku pelit ekstrem). |
| **Identitas & Penukaran Poin** | Karakter RPG manusia + Shop Kostum/Pet | **Cozy Pixel Art Companion & Reward Vault:** Koleksi Pixel Companion, Dekorasi Bento Habitat, Tema/Palette Material You Eksklusif, *Budget Shield*, *Health Elixir*, & Badge | Karakter pixel mungil tinggal di *Bento Habitat Tile* dan bereaksi sesuai kesehatan budget — membuat poin langsung seru dikumpulkan sejak hari pertama. |
| **Tantangan & Rutinitas** | Tab Habits (`+`/`-`) & Rutinitas (tanpa penalti HP) | **Tantangan Hemat** (*No-Coffee Day*, *Masak Sendiri*) & **Rutinitas/Tagihan Berkala** (cek tagihan, sisihkan tabungan — tanpa penalti HP jika lupa) | Menjaga engagement harian bahkan di hari tanpa belanja. |
| **Visual & Tema** | Dark Mode neon-purple RPG gaming (`CeraRoundPro`, border indigo) | **Cozy Bento Material You / Google Pixel / LineageOS × Cozy Pixel Art** (Multi-theme: Light, Dark, AMOLED Pure Black, Dynamic Color & Multi-Palette) | Hangat, tenang, lega, modern, nyaman dipakai di ruang publik maupun malam hari. |
| **Arsitektur Data** | Online-first + fallback lokal (`Bun + Hono + PG`) | **Offline-First Wajib** (`Drift` SQLite lokal sebagai sumber kebenaran di MVP; opsional Cloud Sync `Bun + Hono + PG` di Fase 3+) | Pencatatan transaksi di kasir WAJIB instan (<100ms) tanpa bergantung sinyal internet. |

---

## 2. Grand Design: Sistem Gamifikasi Keuangan (Core Game Engine)

### 2.1 Pilar Gamifikasi Catasa
1. **Financial Health (`HP`: 0 – 100):** Merepresentasikan kondisi kesehatan disiplin anggaran pengguna saat ini.
2. **Catasa Points (`Points` / `Pts`):** Mata uang reward hasil surplus & kepatuhan budget yang dapat ditukarkan di **Reward Vault**.
3. **Experience & Level (`XP` & `Level`):** Progres jangka panjang pengguna (misal `Lv. 1 Budak Gajian` → `Lv. 5 Budget Keeper` → `Lv. 10 Surplus Architect` → `Lv. 20 Financial Sage`).
4. **Healthy Budget Streak (`Streak`):** Jumlah hari berturut-turut pengguna menyelesaikan hari tanpa overbudget.
5. **Financial Milestones:** Lencana pencapaian (`3`, `7`, `30`, `90`, `180`, `365` hari sehat + milestone total surplus/tabungan).

### 2.2 Hirarki Budget 3-Lapis (Daily, Weekly, Monthly)
Pengguna mengatur tiga batas anggaran utama yang saling terkait:
- **Budget Harian ($B_d$):** Reset setiap pukul `00:00` waktu lokal perangkat.
- **Budget Mingguan ($B_w$):** Reset setiap Senin pukul `00:00` waktu lokal (dapat dikustomisasi: Senin atau Minggu).
- **Budget Bulanan ($B_m$):** Reset setiap tanggal `1` atau **Tanggal Gajian Kustom (Payday Cycle)**, misal setiap tanggal `25` (sangat penting untuk pola keuangan Indonesia).
- **Smart Auto-Split Helper:** Saat pengguna mengisi $B_m$ (misal `Rp 3.000.000`), UI otomatis menawarkan saran $B_w \approx \text{round}(B_m / 4.33)$ dan $B_d \approx \text{round}(B_m / \text{daysInCycle})$, namun pengguna bebas mengubah masing-masing secara independen.
- **Kategori Budget Opsional (Fase 2):** Sub-budget per kategori (*Makan*, *Transport*, *Hiburan*) bersifat *informational warning* di MVP agar perhitungan HP inti tetap sederhana, transparan, dan mudah dipahami dari 3 budget utama ($B_d, B_w, B_m$).

### 2.3 Aturan Transaksi terhadap Budget
| Tipe Transaksi | Dampak ke Saldo Dompet | Dampak ke Konsumsi Budget | Catatan |
|---|---|---|---|
| **Pengeluaran (`expense`)** | Mengurangi saldo dompet | **Menambah** total pengeluaran periode aktif | Dapat memicu *Overbudget* jika melampaui $B_d$, $B_w$, atau $B_m$. |
| **Pemasukan (`income`)** | Menambah saldo dompet | **Tidak mengubah** batas budget | Menjaga agar bonus/pemasukan tak terduga tidak otomatis memicu gaya hidup boros (*lifestyle creep*). |
| **Transfer (`transfer`)** | Kurangi dompet asal, tambah dompet tujuan | **Netral (0)** | Mencegah *double-counting* saat top-up e-wallet / tarik tunai. |
| **Tabungan / Investasi (`saving_allocation`)** | Pindah ke dompet tabungan | **Netral (0)** (opsional beri bonus XP rutin) | Menyisihkan uang ke tabungan bukan pengeluaran konsumtif. |

### 2.4 Mekanik Overbudget → Pengurangan Health (`-HP`)
Hukuman HP dihitung secara **proporsional** berdasarkan rasio kelebihan anggaran agar terasa adil:

$$\text{overRatio} = \frac{\text{TotalSpent} - \text{Budget}}{\text{Budget}}$$

#### A. Penalti Overbudget Harian (Dievaluasi Real-Time & Di-reconcile saat Edit)
| Tingkat Kelebihan (`overRatio`) | Label Status | Penalti HP | Indikator Visual Bento |
|---|---|---|---|
| `0% < overRatio <= 20%` | *Sedikit Melenceng* | `-5 HP` | Warning Amber (`tertiaryContainer`) |
| `20% < overRatio <= 50%` | *Overbudget* | `-12 HP` | Soft Error (`errorContainer`) |
| `50% < overRatio <= 100%` | *Kritis* | `-20 HP` | Error (`error`) |
| `overRatio > 100%` | *Darurat Finansial* | `-30 HP` | High-Contrast Error + Haptic Heavy |

> **Aturan Incremental Tier (Anti-Spam Damage):** Pada satu hari yang sama, jika user sudah terkena tier `-5 HP` (karena over 10%), lalu menambah transaksi lagi hingga total over menjadi 35% (tier `-12 HP`), HP hanya dikurangi **selisihnya** (`-7 HP`), BUKAN `-5 + -12 = -17 HP`.

#### B. Penalti Overbudget Mingguan & Bulanan
- **Mingguan ($B_w$ terlewati):** Penalti tambahan 1x per minggu saat melewati tier (`-10 HP` jika `<= 25%`, `-20 HP` jika `> 25%`).
- **Bulanan ($B_m$ terlewati):** Penalti tambahan 1x per bulan (`-20 HP` jika `<= 25%`, `-35 HP` jika `> 25%`).

#### C. Edit & Typo Safety (Wajib!)
Jika pengguna salah ketik nominal pada **periode yang masih aktif** (misal mengetik `Rp 500.000` padahal `Rp 50.000`) lalu mengedit atau menghapus transaksi tersebut, **Engine WAJIB menghitung ulang (*reconcile*) HP delta periode aktif tersebut** sehingga HP kembali ke nilai yang benar.

#### D. Mekanik `HP = 0` — *Financial Recovery Mode* (Hybrid Opsi 4 — Finalized)
Saat overbudget menyebabkan `HP` menyentuh `0`, Catasa menjaga keseimbangan antara **meaningful stakes** dan **anti rage-quit** melalui alur 3 tahap:

1. **Last-Stand Prompt (`Budget Shield`):**
   - Jika transaksi yang baru dicatat akan membuat `HP <= 0` dan pengguna memiliki `>= 1 Budget Shield`, tampilkan prompt detik terakhir (*"Pengeluaran darurat? Gunakan 1 Budget Shield untuk menahan damage ini"*).
   - Jika digunakan, transaksi ditandai `is_shielded = true` dan fatal damage dibatalkan.
2. **Masuk `Recovery Mode` (Nuansa *Battery Saver* Google Pixel):**
   - Jika tidak memakai Shield dan `HP` mencapai `0`:
     - **Streak Sehat** saat ini berhenti (tetap tersimpan rapi di *Riwayat Siklus*).
     - Flag `is_recovery_mode = true`, **`HP` di-reset ke `30/100`** (bukan langsung `100`).
     - **Surplus Points Multiplier** turun sementara ke **`0.5x`** hingga pengguna keluar dari `Recovery Mode`.
     - Kartu Hero Bento beralih ke aksen tenang *"Mode Pemulihan Finansial"* (ala *Battery Saver* Pixel/LineageOS) dengan indikator progres pemulihan menuju `80 HP`.
     - **LARANGAN KERAS:** Transaksi riil, saldo dompet, tabungan poin (kecuali user memilih Bailout secara sadar), dan Level **100% aman** (tidak boleh dihapus/diturunkan).
3. **2 Jalur Bangkit (*Player Agency* — Pengguna Memilih):**
   - **Jalur Disiplin (Gratis + Insight Finansial):**
     - Pengguna memilih 1-tap **Refleksi Pemicu Overbudget** (*Jajan/Impulsif*, *Nongkrong/Sosial*, *Kebutuhan Darurat*, *Tagihan Tak Terduga*, atau *Budget Terlalu Ketat*) → langsung memulihkan **`+20 HP`** (naik ke `50/100`, berlaku 1x per siklus *Recovery Mode*).
     - Selama di `Recovery Mode`, hari on-budget memulihkan **`+25 HP`** dan *No-Spend Day* memulihkan **`+35 HP`** (*Accelerated Recovery Regen*).
     - Status `Recovery Mode` otomatis selesai begitu **`HP >= 80`** (multiplier kembali normal).
     - **Dampak Analitik Pintar:** Tag refleksi direkam ke tabel `overbudget_reflections` untuk statistik *"Pemicu Boros Terbesar"*. Jika tag *"Budget Terlalu Ketat"* dipilih `>= 2x` dalam 30 hari, aplikasi otomatis menawarkan **Kalibrasi Ulang Budget**.
   - **Jalur Instan (*Bailout*):**
     - Pengguna dapat memilih menukar **`50 Poin`** (atau menggunakan **`1x Health Elixir`** dari *Reward Vault*) untuk langsung keluar dari `Recovery Mode` dengan **`100/100 HP`** dan multiplier kembali normal (`1.0x`).

### 2.5 Mekanik Surplus → Perolehan Poin, XP & Pemulihan HP
Dievaluasi secara deterministik melalui **Period Settlement Engine** saat periode berakhir (atau ketika aplikasi pertama kali dibuka melewati batas periode yang belum di-settle):

$$\text{surplusRatio} = \frac{\text{Budget} - \text{TotalSpent}}{\text{Budget}} \quad (\text{jika } \text{TotalSpent} \le \text{Budget})$$

| Periode | Syarat Validitas | Base Points | Surplus Bonus (Capped) | XP Gain | HP Regen |
|---|---|---|---|---|---|
| **Harian** | `Spent <= B_d` DAN (min. 1 transaksi ATAU klik *"Konfirmasi No-Spend Day"*) | `+10 Pts` | `min(20, floor(surplusRatio * 25))` Pts | `+20 XP` | `+5 HP` |
| **Mingguan** | `Spent <= B_w` DAN min. 4 hari aktif tercatat dalam minggu itu | `+50 Pts` | `min(50, floor(surplusRatio * 60))` Pts | `+100 XP` | `+15 HP` |
| **Bulanan** | `Spent <= B_m` DAN min. 15 hari aktif tercatat dalam bulan itu | `+200 Pts` | `min(150, floor(surplusRatio * 180))` Pts | `+350 XP` | `+30 HP` |

- **Streak Multiplier (Berlaku pada Poin Harian):**
  - Saat `is_recovery_mode == true`: dikunci sementara di **`0.5x`** (keluar otomatis saat `HP >= 80`, dengan *Accelerated HP Regen*: `+25 HP` hari on-budget / `+35 HP` *No-Spend Day*).
  - Mode Normal — Hari `1 – 6`: `1.0x` | Hari `7 – 29`: `1.2x` | Hari `30 – 89`: `1.5x` | Hari `90+`: `2.0x`.
- **Formula Leveling:** $\text{expToNextLevel} = 100 \times \text{currentLevel}$ (konsisten dengan Freeme, mudah dipahami dan seimbang).

### 2.6 Anti-Cheat & Fairness Rules (Ekonomi Sehat)
1. **Anti-Ghost-Day:** Hari tanpa transaksi TIDAK otomatis memberi poin kecuali user menekan 1-tap **"Hari Tanpa Pengeluaran (No-Spend Day)"** (dapat dikonfirmasi hari itu atau H+1 saat membuka app). Ini mencegah farming poin pasif bagi user yang tidak membuka app berminggu-minggu.
2. **Budget Lock Rule:** Mengubah nominal budget ke angka jauh lebih besar pada hari/minggu/bulan yang sedang berjalan menandai periode tersebut sebagai `budget_modified = true` (atau perubahan baru berlaku pada siklus berikutnya) untuk mencegah exploit *"naikkan budget jam 23:55 demi panen poin"*.
3. **Surplus Cap:** Bonus surplus memiliki batas atas (*cap*) agar game mendorong **pengeluaran sehat & sadar**, bukan memaksa user tidak makan demi poin maksimal.

### 2.7 Sistem Penukaran Poin — Reward Vault (Cozy Companions, Habitats, Themes & Utility)
Poin surplus (`Catasa Points`) dapat ditukarkan di **Reward Vault** melalui arsitektur katalog modular (`RewardCategory`):

| Kategori Reward | Status | Fungsi & Nilai bagi Pengguna |
|---|---|---|
| `companion` | **Wajib (MVP — Aktif)** | Koleksi **Cozy Pixel Art Companion** tambahan (selain 3 starter gratis saat setup) yang tinggal di *Bento Habitat* dan bereaksi terhadap kesehatan finansial pengguna. |
| `habitat` | **Fase 1/2** | Latar/suasana **Bento Habitat** untuk Companion (*Kamar Hangat*, *Kedai Kopi Hujan*, *Taman Piknik*, *Perpustakaan Malam*, *Atap Berbintang*) yang adaptif Light/Dark/AMOLED. |
| `themePalette` | **Wajib (Fase 1/2)** | Membuka koleksi palet warna Material You / Pixel / LineageOS premium (*Matcha Zen*, *Sakura Rose*, *Cyber Cobalt*, *Amber Mint*). |
| `utilityItem` | **Wajib (Fase 1/2)** | ***Budget Shield*** (melindungi HP dari 1x pengeluaran darurat/Last-Stand), ***Health Elixir*** (keluar instan dari *Recovery Mode* / pulih ke `100 HP`), ***Streak Freeze*** (1x perlindungan streak). |
| `bentoStyle` & `badgeTitle` | **Fase 2** | Variasi gaya kartu Bento (*Cozy Soft Tonal*, *Lineage Crisp Outline*), custom App Icon pack, dan gelar profil (*Frugal Monk*, *Cozy Saver*, *Surplus Architect*). |

---

## 3. Visual Design System: Cozy Bento Material You × Cozy Pixel Art

Estetika Catasa memadukan **kehangatan & ketenangan (*Cozy UI/UX*)**, ketajaman fungsional **Google Pixel Android 15/16 (Material 3 Expressive)** & **LineageOS**, serta pesona nostalgia **Cozy Pixel Art Companion**.

### 3.1 Filosofi Visual & Prinsip Cozy UI/UX (Wajib Dipatuhi!)
1. **Hangat, Lega & Menenangkan (*Breathable Cozy Bento*):**
   - Informasi dikelompokkan dalam blok Bento modular asimetris (1-kolom Hero Habitat + 2-kolom setengah lebar) dengan *whitespace* lega agar layar tidak pernah terasa sesak seperti spreadsheet keuangan tradisional.
   - Mode Terang memakai *warm tinted Monet surface* (nuansa kertas lembut/sage hangat, **bukan** putih klinis `#FFFFFF` yang menyilaukan); Mode Gelap memakai *warm charcoal*; Mode AMOLED memakai `#000000` dengan border tonal super halus.
2. **Empathetic & Non-Judgmental Tone of Voice (Cozy Copywriting):**
   - Aplikasi keuangan sering memicu stres/rasa bersalah. Copywriting Catasa WAJIB terdengar seperti **teman yang hangat dan suportif**:
     - *Budget Aman:* `"Hari ini adem, sisa Rp 45.000 lagi."`
     - *Warning (>=80%):* `"Pelan-pelan ya, budget hari ini tinggal sedikit."`
     - *Overbudget:* `"Nggak apa-apa, yuk evaluasi sebentar biar besok makin tenang."`
     - *Recovery Mode (`HP = 0`):* `"Waktunya istirahat sejenak — kita pulihkan pelan-pelan bareng ya."`
     - *Surplus:* `"Keren! Kemarin kamu hemat Rp 30.000, Mochi ikut senang!"`
   - **DILARANG** memakai copy bernada menyalahkan, warna merah neon berkedip, atau ikon tengkorak/mati saat `HP = 0`.
3. **Tonal Surface Hierarchy (Bukan Neon/Heavy Shadow):**
   - Gunakan peran warna Material 3 resmi: `surface`, `surfaceContainerLowest`, `surfaceContainerLow`, `surfaceContainer`, `surfaceContainerHigh`, `surfaceContainerHighest`, `primaryContainer`, `secondaryContainer`, `tertiaryContainer`, `errorContainer`.
   - Hindari `BoxShadow` tebal atau gradient mencolok. Hierarki visual dibangun melalui perbedaan *tonal lightness* dan padding yang konsisten.
4. **Geometry, Spacing & Gentle Motion:**
   - **Bento Card Outer Radius:** `24.0` – `28.0` dp (`BorderRadius.circular(24)` standar, `28` untuk Hero Habitat Card & Bottom Sheet).
   - **Inner Nested Element / Pill / Button Radius:** `16.0` dp atau Full Pill (`999.0` dp untuk Chip, Segmented Button, Progress Bar, & Navigation Indicator).
   - **Bento Grid Gutter (Jarak antar kartu):** `12.0` dp (konsisten horizontal & vertikal); **Screen Horizontal Padding:** `16.0` dp; **Internal Card Padding:** `16.0` – `20.0` dp.
   - **Gentle Motion & Soft Haptics:** Transisi tenang (`Curves.easeOutCubic`, durasi `250–350ms`), *light haptic feedback* (`HapticFeedback.lightImpact()`), dan sunyi secara default (*soundless by default* agar nyaman dibuka di kasir/ruang publik).
5. **Typography & Tabular Numerals:**
   - Gunakan font geometric-humanist yang ramah dan membulat halus (`Plus Jakarta Sans` atau `Manrope` bundled offline).
   - **WAJIB:** Setiap nominal uang, persentase budget, HP, Poin, dan angka statistik HARUS menggunakan `fontFeatures: [FontFeature.tabularFigures()]` agar digit sejajar sempurna dan tidak bergeser saat angka berubah/beranimasi.
   - Angka Hero (sisa budget harian / total saldo) menggunakan ukuran ekspresif (`DisplaySmall` / `HeadlineLarge`, weight `w700`–`w800`, letter-spacing negatif halus `-0.5`).
6. **Komponen Khas Pixel / LineageOS:**
   - **Navigation:** Material 3 `NavigationBar` (pill indicator aktif, 4 destinasi) + M3 Squircle `FloatingActionButton` (`borderRadius: 18`) untuk aksi cepat **Catat Transaksi**.
   - **Controls:** `SegmentedButton` M3, `FilterChip` rounded, `Switch` M3, dan `LinearProgressIndicator` / `CircularProgressIndicator` berujung membulat (*rounded stroke cap*).
   - **Settings & Lists:** Grouped rounded list containers bergaya Pixel/LineageOS Settings (radius luar `24dp`, radius antar item `4dp`, jarak antar item `2dp`).

### 3.2 Sistem Multi-Tema & Color Palette Engine

#### A. Mode Tema (Theme Modes)
| Mode | Deskripsi | Keterangan Teknis |
|---|---|---|
| **Ikuti Sistem (`system`)** | Otomatis mengikuti Light/Dark OS | Default saat install pertama. |
| **Terang (`light`)** | Material You Light Tonal | Background `surface` lembut (bukan `#FFFFFF` menyilaukan, melainkan tinted Monet surface). |
| **Gelap (`dark`)** | Material You Dark Tonal | Background gelap bernuansa tonal (`#111413` / `#141218` sesuai seed). |
| **AMOLED Pure Black (`amoled`)** | Khas LineageOS / Pixel Enthusiast | `scaffoldBackgroundColor: #000000`, `surface: #000000`, kartu `surfaceContainer: #111114` dengan 1px `outlineVariant` halus. Hemat baterai OLED & kontras tinggi! |

#### B. Koleksi Color Palette (Monet Seed + Dynamic Scheme Variant)
Semua palet dibangkitkan secara konsisten lewat `ColorScheme.fromSeed(seedColor: ..., brightness: ..., dynamicSchemeVariant: ...)` + **Semantic Finance Extension (`CatasaSemanticColors`)** agar warna indikator keuangan (Surplus/Aman, Waspada, Overbudget/Bahaya, Poin/Gold) selalu terbaca jelas di semua tema!

| ID Palette | Nama Tampilan | Seed Color | DynamicSchemeVariant | Akses |
|---|---|---|---|---|
| `dynamic` | **Ikuti Warna Sistem** | Ekstraksi warna aksen sistem (`SystemColor`) | System Monet | Gratis |
| `pixel_sage` | **Sage** *(Default)* | `#3E6851` | `tonalSpot` | Gratis |
| `lineage_teal` | **Teal** | `#167C80` | `tonalSpot` | Gratis |
| `pixel_ocean` | **Ocean** | `#1B6EF3` | `tonalSpot` | Gratis |
| `terracotta` | **Terracotta** | `#B85A3A` | `tonalSpot` | Gratis |
| `lavender_dusk` | **Lavender** | `#6750A4` | `tonalSpot` | Gratis |
| `monochrome_ink` | **Monochrome** | `#2B2B2B` | `monochrome` | Gratis |
| `matcha_zen` | **Matcha** | `#658E3C` | `vibrant` | Unlockable (Points) |
| `sakura_clay` | **Sakura** | `#C84B78` | `expressive` | Unlockable (Points) |
| `cyber_cobalt` | **Cobalt** | `#2E5BFF` | `vibrant` | Unlockable (Points) |
| `amber_gold` | **Amber** | `#C48300` | `fidelity` | Unlockable (Points) |

#### C. Semantic Finance Color Extension (`ThemeExtension<CatasaSemanticColors>`)
Jangan pernah mencampur warna brand/palette dengan warna status keuangan tanpa harmonisasi! Definisikan `ThemeExtension`:
- `surplus` / `onSurplus` / `surplusContainer`: Hijau sehat yang diharmonisasi dengan `ColorScheme.primary`.
- `warning` / `onWarning` / `warningContainer`: Amber peringatan saat budget terpakai `>= 80%`.
- `danger` / `onDanger` / `dangerContainer`: Merah terharmonisasi saat overbudget (`> 100%`) & pengurangan HP.
- `points` / `pointsContainer`: Emas/Amber hangat untuk Catasa Points & Streak.
- `health` / `healthContainer`: Hijau/Coral untuk HP Bar (berubah warna saat HP kritis `< 30%`).

### 3.3 Cozy Pixel Art Companion & Bento Habitat System
Karakter di Catasa menggunakan gaya **Cozy Pixel Art (`32x32` / `48x48` px)** yang diletakkan di dalam **Bento Habitat Tile** (*"Google Pixel meets Cozy Pixel Pet"*):

1. **Pixel-Perfect Rendering Standard:**
   - Semua sprite PNG WAJIB dirender dengan **`FilterQuality.none`** dan **`isAntiAlias: false`** pada skala bilangan bulat (`2x`, `3x`, `4x`) agar tepi piksel selalu tajam (*crisp*) di semua kepadatan layar (HiDPI/Retina).
2. **Bento Habitat Tile (Jembatan Harmoni Warna):**
   - Karena pixel art memiliki palet warna tetap, Companion selalu tinggal di dalam **Bento Habitat Tile** berlatar `secondaryContainer` / `surfaceContainerHigh` dengan elemen latar pixel lembut yang beradaptasi otomatis terhadap tema:
     - **Light Mode:** Suasana siang hangat (jendela cerah / awan lembut / tanaman).
     - **Dark & AMOLED Mode:** Suasana malam nyaman (langit berbintang / lampu meja hangat *warm glow*).
   - Di sudut tile tersedia gelembung dialog singkat (*Cozy Speech Pill*) yang menyapa sesuai status budget.
3. **5 Mood / Ekspresi Companion (`CompanionMood`):**
   - `prima`: Senang / idle santai (HP `>= 70`, budget aman) — animasi idle lembut 2–4 frame.
   - `waspada`: Berpikir / keringat kecil (budget `>= 80%` atau HP `31–69`).
   - `recovery`: **Istirahat berselimut hangat (*Cozy Sleepy/Resting*)** saat `is_recovery_mode == true` (`HP = 0` → `30`) — hangat dan memotivasi untuk bangkit, bukan visual horor/mati.
   - `surplus`: Melompat bahagia dengan *pixel sparkles* saat klaim surplus, level up, atau *No-Spend Day*.
   - `shielded`: Memegang perisai pixel mungil saat *Budget Shield* aktif melindungi pengeluaran darurat.
4. **3 Starter Companions (Gratis saat Setup Awal):**
   - **Mochi** (*Cozy Cat* — Kucing penjaga dompet)
   - **Kobo** (*Frugal Fox* — Rubah hangat pengatur budget)
   - **Poko** (*Saving Sprout* — Tunas mungil yang tumbuh bersama tabungan)
   - Companion tambahan (*Boba Bear*, *Taro Owl*, *Pixel Shiba*, *Cloud Frog*, dst.) dapat ditukar pakai Poin di **Reward Vault**.
5. **Hybrid Asset Pipeline (Bebas Bottleneck Produksi):**
   - **Tahap MVP Awal (Zero-Asset Blocker):** `PixelCompanionWidget` dilengkapi **built-in pixel-matrix renderer** (pure Dart grid `16x16` / `24x24` *real cozy pixel art* untuk 3 starter × 5 mood) sehingga tampilan langsung cozy & tajam sejak build pertama tanpa placeholder ikon polos!
   - **Drop-In PNG Sprite Upgrade:** Saat aset final masuk ke `assets/sprites/companions/<id>/<mood>.png` (sumber legal aman komersial: **Kenney.nl CC0**, **itch.io CC0/commercial pack**, atau konsep AI yang dirapikan pixel-perfect di **LibreSprite / Piskel**), renderer otomatis memuat PNG sprite dengan `FilterQuality.none` tanpa mengubah satu baris pun kode UI/gamifikasi!

---

## 4. Arsitektur Teknis & Struktur Kode

### 4.1 Environment & Platform Facts (Wajib Diketahui Agent!)
- **Flutter SDK:** `>=3.47.0` (terpasang `3.50.1` di `/home/itsmallix/Library/flutter`) · **Dart SDK:** `^3.14.0` (mendukung *dot-shorthand* seperti `.center`, `.fromSeed`, records, sealed classes, exhaustive `switch`).
- **Material Library:** Proyek ini menggunakan **`package:material_ui/material_ui.dart`** (`material_ui: ^1.1.0` di `pubspec.yaml`, resolved `1.14.0`) sebagai library Material utama. Pertahankan konsistensi import `package:material_ui/material_ui.dart` di seluruh codebase (jangan campur sembarangan dengan `package:flutter/material.dart` tanpa mengecek kompatibilitas compiler!).
- **Linter:** `flutter_lints: ^6.0.0`. Wajib lolos `flutter analyze` tanpa error/warning baru.

### 4.2 Struktur Folder (Feature-First Clean Architecture)
```text
lib/
├── main.dart                          # Bootstrap DB, Theme, MultiProvider, GoRouter
├── app.dart                           # MaterialApp.router + DynamicColorBuilder + ThemeController
├── core/
│   ├── constants/                     # Game config constants, currency formatting, app metadata
│   ├── database/                      # Drift AppDatabase, tables, DAOs, migrations
│   ├── router/                        # GoRouter config + Onboarding/Auth guards
│   ├── theme/
│   │   ├── app_theme.dart             # ThemeData builder (Light, Dark, AMOLED)
│   │   ├── palette_catalog.dart       # Preset Pixel/LineageOS palettes + unlock metadata
│   │   ├── semantic_colors.dart       # ThemeExtension<CatasaSemanticColors>
│   │   ├── app_typography.dart        # TextTheme + tabular numeral helpers
│   │   └── theme_provider.dart        # ChangeNotifier untuk ThemeMode & Palette aktif
│   ├── utils/                         # CurrencyFormatter (IDR), DateCycleHelper (Payday), Haptics
│   └── widgets/                       # Shared Bento primitives (BentoCard, BentoStatTile,
│                                      # GroupedSettingsList, M3ProgressBar, BentoHabitatCard)
└── features/
    ├── onboarding/                    # Splash, 3-slide Bento Onboarding, 4-step Financial Setup/Diagnose
    ├── dashboard/                     # Bento Home (Cozy Habitat + HP, Triple Budget Pulse, Quick Stats, Recent Tx)
    ├── companions/                    # Cozy Pixel Art Companion catalog, CompanionMood resolver,
    │                                  # PixelMatrixRenderer + PNG Sprite loader, Habitat scenes
    ├── transactions/                  # Quick-Add Bottom Sheet, Transaction List, Filter, Search, Detail/Edit
    ├── budgets/                       # Setup & Tuning Daily/Weekly/Monthly Budget + Payday Cycle + History
    ├── gamification/                  # Core GameEngineService (pure Dart!), SettlementService,
    │                                  # HP/Points/XP/Streak/Milestones/Challenges/Routines
    ├── rewards/                       # Reward Vault (Unlock Companions, Habitats, Palettes, Budget Shield, Skins)
    ├── analytics/                     # Bento Charts (Category Donut, Cashflow Bar, Surplus Heatmap Calendar)
    ├── wallets/                       # Manajemen Dompet (Tunai, Bank, E-Wallet) & Kategori Transaksi
    └── settings/                      # Profile Summary, Theme & Palette Studio, Export/Backup, Reset/Delete
assets/
├── fonts/                             # Bundled Plus Jakarta Sans / Manrope (offline-ready)
└── sprites/
    ├── companions/                    # Pixel-perfect PNG sprites (<id>/<mood>.png, 32x32 / 48x48)
    └── habitats/                      # Pixel habitat backdrops (light & dark variants)
```

Setiap feature mengikuti 3 sub-layer yang rapi:
- `data/` — Drift DAO adapter, repository implementation, serialization/DTO.
- `domain/` — Immutable entity/model, pure business logic & calculators (ZERO Flutter widget import!), repository interface.
- `presentation/` — `ChangeNotifier` providers, pages, dan Bento widgets.

---

## 5. Engineering Guardrails (Aturan Wajib & Larangan Keras)

Setiap AI agent dan developer yang berkontribusi pada `flutter_catasa` **WAJIB** mematuhi guardrail berikut:

### 5.1 Guardrail Arsitektur & Kode
1. **Pure-Dart Game & Finance Engine (`DO`):** Seluruh logika kalkulasi budget, rasio overbudget, penalti HP, bonus surplus, settlement harian/mingguan/bulanan, dan leveling HARUS ditulis di pure Dart (`features/gamification/domain/`) tanpa dependensi ke `BuildContext` atau widget agar 100% bisa diuji lewat unit test deterministik.
2. **Integer Minor Units untuk Nominal Uang (`DO`):** Simpan nominal uang dalam **`int`** (satuan Rupiah bulat untuk `IDR`, atau minor units untuk mata uang berdesimal di masa depan). **DILARANG** memakai `double` untuk menyimpan saldo, nominal transaksi, atau batas budget guna mencegah *floating-point rounding error*.
3. **Offline-First & Instant Feedback (`DO`):** Semua operasi CRUD transaksi, dompet, budget, dan evaluasi gamifikasi WAJIB menulis ke `Drift` SQLite lokal secara atomik (`database.transaction(...)`) sehingga aplikasi bekerja 100% offline dengan respons UI `<100ms`.
4. **Decoupled Companion Renderer (`DO`):** Pisahkan logika mood dari rendering sprite! `GameEngineService` cukup menghasilkan enum pure-Dart `CompanionMood` (`prima`, `waspada`, `recovery`, `surplus`, `shielded`), sedangkan `PixelCompanionWidget` menangani rendering (mendukung *built-in pixel-matrix* sekaligus *drop-in PNG sprite sheet* tanpa mengubah logika inti).
5. **Satu Library Material Konsisten (`DO`):** Ikuti konvensi workspace `import 'package:material_ui/material_ui.dart';` dan hindari API deprecated (misal gunakan `.withValues(alpha: ...)` daripada `.withOpacity(...)`).
6. **Tidak Ada Hardcoded Data di Widget (`DON'T`):** Berbeda dari kondisi awal Freeme, DILARANG menaruh list data dummy permanen di dalam `build()` widget. Gunakan seed data yang terpisah di layer database/repository atau fixture khusus test.
7. **Tidak Ada Business Logic di Widget (`DON'T`):** Widget hanya membaca state (`context.watch` / `Selector`) dan memanggil method di Provider/Controller. Kalkulasi HP/Poin/Budget dilarang berada di dalam `onPressed` widget.

### 5.2 Guardrail UI/UX Bento Material You
8. **Zero Hardcoded Colors (`DON'T`):** DILARANG menulis `Color(0xFF...)` langsung di halaman atau widget fitur! Seluruh warna WAJIB diambil dari `Theme.of(context).colorScheme` atau `Theme.of(context).extension<CatasaSemanticColors>()!`. Pengecualian hanya di `core/theme/palette_catalog.dart` dan `core/theme/semantic_colors.dart`.
9. **Bento Rhythm & Radius Consistency (`DO`):** Gunakan komponen dasar `BentoCard` dari `core/widgets/` agar radius (`24dp`/`28dp`), gutter (`12dp`), padding (`16dp`/`20dp`), dan border halus mode AMOLED selalu seragam di semua layar.
10. **Tabular Figures untuk Semua Angka (`DO`):** Semua nominal uang, timer, HP, XP, Poin, dan persentase WAJIB memakai `FontFeature.tabularFigures()`.
11. **Responsif & Anti-Overflow (`DO`):** Belajar dari bug overflow label di `CharacterStats` Freeme, selalu gunakan `Expanded`, `Flexible`, `FittedBox(fit: BoxFit.scaleDown)`, dan `maxLines + TextOverflow.ellipsis` pada semua Bento Tile terutama tile 2-kolom untuk nominal Rupiah besar (misal `Rp 12.500.000`).
12. **AMOLED & Contrast Safety (`DO`):** Setiap komponen baru WAJIB diuji tampilannya di 3 mode: **Light**, **Dark**, dan **AMOLED Pure Black** untuk menjamin keterbacaan teks (WCAG AA contrast) dan kejelasan batas antar Bento Card.
13. **Zero Dark Patterns & Privacy-First (`DO`):** Jangan memaksa paywall pada fitur pencatatan keuangan dasar, jangan pernah memasang iklan interstitial yang menghambat input transaksi, dan jaga privasi angka nominal (sediakan tombol **Privacy Blur / Hide Balance** 1-tap di Dashboard!).
14. **Pixel-Perfect, Material Symbols & Expressive Cozy Guardrail (`DO` / `DON'T`):**
    - `DO`: Gunakan **Material Symbols Rounded** (`AppSymbols` / `MsIcon` dengan font variabel `assets/fonts/MaterialSymbolsRounded.ttf`) untuk seluruh ikon di aplikasi — dilarang memakai legacy `Icons.*`.
    - `DO`: Gunakan variasi bentuk **Material 3 Expressive** (`ExpressiveShape`: `sunburst`, `cookie`, `diamond`, `arch`, `clover`, `flower`, `hexagon`, `ExpressiveWavyProgressBar`, `ExpressiveLiquidGauge`) agar tampilan Bento variatif & hidup.
    - `DO`: Render seluruh sprite pixel art & diorama Habitat (`CozyHabitatSceneWidget`) dengan `FilterQuality.none` / `isAntiAlias = false` agar tidak pernah blur.
    - `DO`: Semua dialog yang memiliki `TextEditingController` WAJIB memakai `StatefulWidget` terpisah dan melakukan `dispose()` di dalam `State.dispose()` (dilarang memanggil `dispose()` tepat setelah `await showDialog(...)`).
    - `DO`: Jaga microcopy tetap hangat, empatik, dan menenangkan (*cozy*) termasuk saat overbudget dan *Recovery Mode*; penamaan palet warna cukup nama warnanya saja (*Sage, Teal, Ocean, Terracotta*, dll.).
    - `DON'T`: Jangan pernah menggunakan ikon/animasi kematian yang menyeramkan (tengkorak, darah, layar merah agresif) saat `HP = 0` — gunakan visual *Cozy Resting* (tidur berselimut hangat).

### 5.3 Guardrail Integritas Data & Testing
15. **Idempotent Settlement (`DO`):** Menjalankan `PeriodSettlementService.settlePendingPeriods(now)` berulang kali pada hari yang sama WAJIB bersifat **idempoten** (tidak pernah memberi poin surplus 2x atau memotong HP 2x untuk periode yang sama; gunakan unique constraint `(period_type, period_key)` di tabel `budget_period_records`).
16. **Timezone-Safe Dates (`DO`):** Gunakan helper terpusat (`DateCycleHelper`) untuk menghitung awal/akhir hari, minggu, dan siklus gajian bulanan berdasarkan waktu lokal agar tidak terjadi bug pergeseran hari (off-by-one) di sekitar pukul `00:00` WIB/WITA/WIT.
17. **Mandatory Tests untuk Engine & DB (`DO`):** Setiap perubahan pada `GameEngineService`, `SettlementService`, atau `BudgetCalculator` WAJIB disertai unit test yang mencakup edge case:
    - Overbudget multi-tier & incremental damage
    - Edit/hapus transaksi memulihkan HP periode aktif (*typo safety*)
    - HP menyentuh 0 (`Recovery Mode` di `30 HP` & `0.5x` multiplier, *Last-Stand Budget Shield*, 1-tap Refleksi `+20 HP`, exit otomatis saat `HP >= 80`, & jalur instan Bailout `50 Pts` / *Health Elixir*) tanpa merusak transaksi atau Level
    - Surplus dengan streak multiplier & cap
    - Ghost day vs No-Spend Day confirmation
    - Pergantian siklus tanggal gajian (termasuk bulan 28/29/30/31 hari, misal payday tanggal 31 pada bulan Februari!).
18. **Wajib Verifikasi Sebelum Selesai (`DO`):** Sebelum menganggap sebuah fitur selesai, jalankan `flutter analyze` dan `flutter test` hingga 100% hijau.

---

## 6. Checklist Kesiapan & Keputusan Terbuka

- [x] **Mekanik `HP = 0` (Finalized — Opsi 4 Hybrid):** *Last-Stand Budget Shield* → *Financial Recovery Mode* (`30/100 HP`, `0.5x` multiplier, UI *Battery Saver* vibe) → 2 jalur bangkit (*Refleksi Pemicu `+20 HP` + Accelerated Regen* atau *Instant Bailout `50 Pts` / Health Elixir*) + analitik pemicu boros & saran kalibrasi budget.
- [x] **Gaya Karakter & Nuansa UI/UX (Finalized):** **Cozy Pixel Art Companion** (`32x32` / `48x48` pixel-perfect, `FilterQuality.none`, 3 starter gratis + 5 mood di dalam *Bento Habitat Tile*) dipadukan dengan **Cozy Bento Material You / Google Pixel / LineageOS UI/UX** (hangat, lega, empatik).
- [x] **Struktur Halaman Awal (Finalized):** Detail halaman awal dibuat mengikuti alur aplikasi pencatatan uang pada umumnya (*Beranda*, *Transaksi*, *Budget/Misi & Analitik*, *Profil/Dompet/Tema*) agar intuitif, simpel, dan mudah dikembangkan bertahap.
- [x] **Quick Features & Home Screen Widgets (Scoped ke Fase Akhir):** Home Screen Bento Widgets (Android Material You / iOS WidgetKit) dan Quick Features (App Shortcuts, Android Quick Settings Tile, Quick-Add Action) dijadwalkan di **Fase Akhir**; state ringkasan (`BudgetSnapshot` + `CompanionMood`) dirancang ringan/serializable agar siap di-bridge ke OS widget nanti.
- [ ] **Format Ekspor & Backup:** Prioritaskan backup lokal JSON/CSV terlebih dahulu (Fase 2) sebelum menambah biaya infrastruktur Cloud Backend (Fase 3+).
- [ ] **Konfigurasi Bahasa & Mata Uang:** Default `id_ID` (`Rp`, pemisah ribuan `.`), namun simpan kode mata uang (`IDR`) pada tabel `user_preferences` agar mudah diekspansi ke multi-currency.
