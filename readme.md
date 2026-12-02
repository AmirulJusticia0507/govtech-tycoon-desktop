
Berikut paket dokumentasi lengkap (blueprint repositori) yang sudah disesuaikan untuk arsitektur hybrid Tauri v2 (Desktop) + Vue 3 / Next.js + Tailwind CSS + C++20 WebAssembly + Godot/Redot Engine.

Struktur folder repositori:

Plaintext

govtech-tycoon-desktop/
├── README.md
├── AGENTS.md
├── SKILLS.md
├── TODO.md
├── docs/
│   ├── ARCHITECTURE.md
│   └── DESIGN.md
├── core-engine/            # C++20 Simulation Core (dikompilasi ke .wasm)
├── godot-map/              # Proyek Godot / Redot Engine (di-export ke HTML5/Wasm)
├── src/                    # Web UI Overlay (Vue 3 + TypeScript + Tailwind CSS)
└── src-tauri/              # Wrapper Desktop Native (Tauri v2)

1. README.md
   Markdown

# GovTech Tycoon: Command Center (Desktop Edition)

Game simulasi manajemen infrastruktur digital dan layanan publik (*GovTech Tycoon*) yang dikemas sebagai aplikasi desktop native menggunakan **Tauri v2**, memadukan **C++20 WebAssembly** untuk kalkulasi simulasi, **Godot / Redot Engine** untuk peta kota isometrik interaktif, serta **Vue 3 + Tailwind CSS** untuk antarmuka HUD Command Center.

## Fitur Utama (MVP)

- **Simulasi C++ Tick-Based Real-Time:** Perhitungan trafik warga, beban server, konsumsi daya, dan APBD berjalan di *Web Worker* terpisah agar UI tetap mulus 60 FPS pada kecepatan hingga `4x`.
- **Peta Kota Isometrik Interaktif:** Visualisasi gedung instansi pemerintahan, jalur kabel fiber optik, titik CCTV AI, dan indikator status insiden secara langsung.
- **Integrasi Data Antar-Instansi:** Menghubungkan layanan terpisah (Dukcapil, Dinsos, Perizinan, Dishub) ke *Data Hub* untuk menghilangkan penalti *silo data*.
- **Sistem Krisis & Random Events:** Penanganan lonjakan trafik pendaftaran, pemadaman listrik, kabel fiber optik putus, hingga insiden keamanan siber.

## Tech Stack

- **Desktop Wrapper:** Tauri v2 (Rust backend + native OS WebView, hasil build `.exe` ringan)
- **Simulation Core:** C++20 dikompilasi ke WebAssembly (`.wasm`) via Emscripten
- **Game Map Viewport:** Godot 4 / Redot Engine (HTML5/Wasm export)
- **Frontend & HUD:** Vue 3 (Composition API) + TypeScript + Tailwind CSS + Pinia

## Prasyarat & Cara Menjalankan (Local Development)

```bash
# 1. Install dependencies frontend & Tauri CLI
npm install

# 2. Kompilasi core simulasi C++ ke WebAssembly (.wasm)
npm run build:wasm

# 3. Jalankan mode development desktop (Tauri + Vite)
npm run tauri dev

# 4. Build installer desktop (.exe / .msi)
npm run tauri build

---

### 2. `AGENTS.md`
```markdown
# AGENTS.md — Pedoman Pengembangan AI Agent

Dokumen ini menjadi aturan kerja wajib bagi AI coding agents yang menulis atau memodifikasi kode pada repositori **GovTech Tycoon Desktop**.

## 1. Batasan Arsitektur (Strict Layering)
- **C++ (`core-engine/`):** Hanya berisi logika matematika murni, struktur data simulasi (`GameState`), generator RNG insiden, dan fungsi *tick* (`step_tick()`). Dilarang menyertakan dependensi UI atau platform OS tertentu agar tetap portabel ke `.wasm`.
- **Godot / Redot (`godot-map/`):** Hanya bertugas merender peta kota, kamera (*pan/zoom*), animasi partikel/ikon status, dan meneruskan event klik gedung ke Web UI melalui `JavaScriptBridge`. Dilarang menyimpan logika perhitungan uang atau rumus IKM di GDScript.
- **Web UI (`src/`):** Bertugas merender HUD Tailwind CSS, menyimpan snapshot state di Pinia, menjalankan C++ Wasm di dalam `simulation.worker.ts`, dan menjembatani komunikasi ke `<canvas>` Godot.
- **Tauri (`src-tauri/`):** Mengurus operasi file lokal (*save/load* file `.json` ke direktori `AppData`), pengaturan jendela (*fullscreen/borderless*), dan shortcut native.

## 2. Protokol Komunikasi Antar-Layer
- **C++ $\rightarrow$ Web Worker $\rightarrow$ Pinia:** C++ mengekspor struct state atau JSON ringan setiap *tick* selesai.
- **Pinia $\rightarrow$ Godot:** Gunakan wrapper `src/bridge/godotBridge.ts` untuk memanggil fungsi global Godot (`window.updateCityState(jsonPayload)`). Jangan memanggil `window` langsung dari dalam komponen Vue.
- **Godot $\rightarrow$ Pinia:** Godot memanggil `window.onBuildingSelected(agencyId)` saat pemain mengklik gedung di peta.

## 3. Aturan UI/UX & Styling
- Gunakan tema gelap (*NOC / Command Center aesthetic*) berbasis `slate-950` dengan aksen status `emerald-500` (optimal), `amber-500` (waspada), dan `rose-500` (kritis).
- Pastikan seluruh overlay HUD di atas viewport Godot menggunakan `pointer-events-none` pada container pembungkus dan `pointer-events-auto` hanya pada panel/tombol aktif agar interaksi *drag* dan *scroll zoom* peta Godot tidak terblokir.
3. SKILLS.md
Markdown


# SKILLS.md — Kapabilitas & Modul Domain

Daftar modul keahlian teknis yang digunakan untuk membangun ekosistem hybrid *GovTech Tycoon*.

## Skill 1: C++ Wasm Simulation Engine (`cpp-wasm-engine`)
- **Lokasi:** `core-engine/`
- **Tujuan:** Menjalankan loop simulasi ribuan entitas warga dan node jaringan tanpa membebani *main thread* UI.
- **Tanggung Jawab:**
  - Mengelola struct memori kontigu untuk `AgencyNode`, `ServerNode`, dan `ActiveIncident`.
  - Mengekspor fungsi C ABI (`extern "C"`) untuk `init_game()`, `step_tick()`, `dispatch_command()`, dan `get_state_json()`.

## Skill 2: Godot / Redot Isometric Viewport (`godot-map-bridge`)
- **Lokasi:** `godot-map/`
- **Tujuan:** Menyajikan representasi visual kota yang hidup dan responsif.
- **Tanggung Jawab:**
  - Merender peta kota isometrik, jalur kabel fiber optik antar-gedung, dan animasi paket data.
  - Menampilkan indikator visual (lampu status gedung, efek asap saat server *overheat*, ikon peringatan saat gangguan).
  - Menyediakan jembatan komunikasi dua arah via `JavaScriptBridge`.

## Skill 3: Tailwind Command Center HUD (`tailwind-noc-hud`)
- **Lokasi:** `src/components/`
- **Tujuan:** Menyediakan kontrol manajemen birokrasi, anggaran, dan topologi data yang cepat dibaca.
- **Tanggung Jawab:**
  - Merender Top HUD (APBD, IKM, Tanggal, Kontrol Kecepatan), Right Panel (Feed Tiket & Insiden), dan Modal Manajemen Infrastruktur.

## Skill 4: Tauri Desktop Integration (`tauri-native-shell`)
- **Lokasi:** `src-tauri/`
- **Tujuan:** Mengemas aplikasi web menjadi game desktop mandiri dengan fitur native.
- **Tanggung Jawab:**
  - Menyimpan dan memuat file *save game* langsung ke disk lokal pengguna via Tauri Command (`save_game_to_disk`, `load_game_from_disk`).
  - Mengatur mode jendela desktop (*borderless fullscreen*, resolusi, dan penutupan aplikasi yang bersih).
4. docs/ARCHITECTURE.md
Markdown


# Arsitektur Sistem — GovTech Tycoon (Desktop Hybrid)

## 1. Diagram Alur Sistem
```text
+-----------------------------------------------------------------------+
|                     Tauri v2 Desktop Window (.exe)                    |
|                                                                       |
|  +-----------------------------------------------------------------+  |
|  |         Web UI Layer (Vue 3 + TypeScript + Tailwind CSS)        |  |
|  |  [Top HUD: APBD & IKM]  [Right Panel: Tiket]  [Bottom Dock]     |  |
|  |                                                                 |  |
|  |  +-----------------------------------------------------------+  |  |
|  |  |      Godot / Redot Viewport (Embedded HTML5 Canvas)       |  |  |
|  |  |  - Peta Kota Isometrik, Animasi Kabel FO & Status Gedung  |  |  |
|  |  +-----------------------------+-----------------------------+  |  |
|  +--------------------------------|--------------------------------+  |
|                                   | JavaScriptBridge (JSON Events)    |
|  +--------------------------------v--------------------------------+  |
|  |                Pinia Store & Bridge Controller                  |  |
|  +--------------------------------+--------------------------------+  |
|                                   | postMessage (Command / Snapshot)  |
|  +--------------------------------v--------------------------------+  |
|  |           Web Worker: C++20 Simulation Core (.wasm)             |  |
|  |  - TrafficGenerator -> LoadBalancer -> HealthMonitor -> RNG     |  |
|  +-----------------------------------------------------------------+  |
|                                   | Tauri IPC Invoke                  |
|  +--------------------------------v--------------------------------+  |
|  |           Rust Backend (Tauri): Local Disk Save/Load            |  |
|  +-----------------------------------------------------------------+  |
+-----------------------------------------------------------------------+
2. Alur Eksekusi Per-Tick (step_tick)
Timer Trigger: simulation.worker.ts memanggil fungsi C++ step_tick() sesuai interval kecepatan (1000ms untuk 1x, 500ms untuk 2x, 250ms untuk 4x).

Simulasi C++:

Menghitung total permintaan layanan (RPS) dari setiap gedung instansi.

Mengecek status koneksi ke Data Hub (instansi yang belum terintegrasi mendapat penalti overhead beban +35%).

Menghitung rasio beban terhadap kapasitas server aktif; menurunkan health perangkat jika beban melampaui 100%.

Menghitung perubahan skor IKM, memotong biaya operasional harian dari saldo APBD, dan mengevaluasi probabilitas munculnya insiden baru.

Sinkronisasi State: Worker mengirimkan state snapshot ke Pinia Store (useGameStore).

Update Visual:

Komponen HUD Tailwind memperbarui angka metrik dan grafik secara reaktif.

godotBridge.ts mengirimkan diff status gedung/jaringan ke Godot/Redot untuk memperbarui animasi pada peta isometrik.

3. Strategi Build & Packaging
Tahap 1: emcc mengompilasi core-engine/src/*.cpp menjadi public/wasm/govtech_core.wasm dan govtech_core.js.

Tahap 2: Godot/Redot mengekspor proyek peta ke public/godot/ dengan opsi Threads Support dimatikan (atau header COOP/COEP diaktifkan di konfigurasi server Tauri).

Tahap 3: vite build membundel UI Vue/Tailwind beserta aset Wasm dan Godot ke folder dist/.

Tahap 4: cargo tauri build membungkus dist/ ke dalam executable desktop mandiri.


---

### 5. `docs/DESIGN.md`
```markdown
# Game Design Document (GDD) — GovTech Tycoon

## 1. Konsep & Pengalaman Bermain
Pemain berperan sebagai Kepala Dinas / Arsitek Sistem Pemerintahan yang bertugas memodernisasi layanan publik kota. Layar utama menampilkan **peta kota isometrik hidup** (dirender oleh Godot/Redot) yang dikelilingi oleh **antarmuka HUD Command Center** bergaya taktis modern (Tailwind CSS).

## 2. Core Gameplay Loop
1. **Observasi Peta & Tiket:** Pemain memantau aliran paket data antar-gedung di peta kota dan membaca tiket keluhan masuk di panel kanan.
2. **Ekspansi Infrastruktur:** Pemain mengklik gedung instansi atau membuka menu infrastruktur untuk membeli rak server lokal, menyewa *cloud instance*, memasang CCTV AI, atau menarik jalur fiber optik.
3. **Integrasi Data Hub:** Pemain menghubungkan instansi-instansi yang masih terisolasi (*silo*) ke *Data Hub* kota untuk mempercepat layanan dan membuka bonus efisiensi anggaran.
4. **Mitigasi Krisis:** Pemain merespons insiden mendadak (lonjakan pendaftar, pemadaman listrik, serangan siber) sebelum skor kepercayaan publik anjlok.
5. **Evaluasi Kuartalan:** Setiap 90 hari simulasi, pagu APBD baru dicairkan berdasarkan rata-rata skor **Indeks Kepuasan Masyarakat (IKM)**.

## 3. Rumus Keseimbangan Ekonomi & Sistem
- **Skor Kepuasan Layanan ($S$):**
  $$S = 100 - (\text{ErrorRate} \times 1.5) - (\text{UnresolvedTickets} \times 3) + \text{IntegrationBonus}$$
- **Pencairan Anggaran Kuartalan:**
  $$\text{APBD}_{\text{baru}} = \text{BaseBudget} \times \left(0.5 + \frac{\text{IKM}}{100}\right)$$
  *(Batas kritis: IKM < 40% memicu surat teguran pimpinan daerah; IKM < 20% pada akhir kuartal menyebabkan Game Over).*

## 4. Pohon Teknologi (Tech Tree)
- **Tier 1 (Digitalisasi Dasar):** Server Rak Lokal, Portal Layanan Satu Pintu, Sistem Tiket Helpdesk.
- **Tier 2 (Integrasi & Jaringan):** *Enterprise Service Bus / Data Hub*, Jaringan Fiber Optik Kota, Sistem UPS & Genset Otomatis.
- **Tier 3 (Smart City & AI):** *Auto-Scaling Cloud Cluster*, CCTV AI Pemantau Lalu Lintas, *Zero-Trust Security & SOC*.

## 5. Tata Letak Layar Desktop (16:9 Command Center)
- **Full Viewport Canvas (100% Layar):** Peta kota isometrik Godot/Redot dengan kontrol kamera *pan* (klik tengah/kanan) dan *zoom* (scroll).
- **Floating Top HUD:** Saldo APBD, Arus Kas Harian, Skor IKM (%), Tanggal Simulasi, serta tombol kecepatan (`Pause`, `1x`, `2x`, `4x`).
- **Floating Right Panel:** Daftar tiket keluhan warga, kartu peringatan insiden aktif dengan tombol aksi cepat, dan ringkasan beban server.
- **Floating Bottom Dock:** Tombol akses cepat ke modal `Infrastruktur`, `Topologi Data Hub`, `SDM Teknis`, `Riset Teknologi`, dan `Laporan APBD`.
6. TODO.md
Markdown


# TODO.md — Roadmap Pengembangan Desktop Hybrid

## Fase 1: Setup Proyek & Jembatan Arsitektur
- [ ] Inisialisasi proyek Tauri v2 + Vue 3 + TypeScript + Tailwind CSS + Pinia.
- [ ] Konfigurasi skrip kompilasi Emscripten (`core-engine/`) untuk menghasilkan modul `.wasm`.
- [ ] Buat proyek dasar Godot/Redot (`godot-map/`) dengan peta grid isometrik sederhana dan kamera *pan/zoom*.
- [ ] Ekspor proyek Godot/Redot ke HTML5/Wasm dan uji pemuatannya di dalam viewport Tauri.
- [ ] Implementasikan `godotBridge.ts` dan `simulation.worker.ts` untuk memverifikasi komunikasi dua arah (C++ $\leftrightarrow$ Vue $\leftrightarrow$ Godot).

## Fase 2: Core Simulation Engine (C++20)
- [ ] Implementasikan struktur data `GameState`, `AgencyNode`, `ServerNode`, dan `Incident` di C++.
- [ ] Tulis logika `step_tick()` untuk kalkulasi trafik harian, penalti *silo data*, beban server, dan arus kas APBD.
- [ ] Tambahkan generator *random event* berbasis ambang batas risiko (overheat, mati listrik, lonjakan trafik, serangan siber).

## Fase 3: HUD Command Center & Interaksi Peta
- [ ] Bangun layout *floating HUD* Tailwind CSS (`pointer-events-none` pada wrapper, `pointer-events-auto` pada panel).
- [ ] Buat modal detail gedung instansi saat gedung diklik pada peta Godot/Redot.
- [ ] Buat antarmuka pembelian aset infrastruktur, perekrutan staf IT, dan penyambungan node ke *Data Hub*.
- [ ] Tambahkan animasi status gedung dan aliran paket data di scene Godot/Redot berdasarkan data *tick* C++.

## Fase 4: Fitur Desktop Native & Packaging
- [ ] Implementasikan Tauri Command (Rust) untuk menyimpan dan memuat file *save game* JSON ke folder `AppData` lokal.
- [ ] Tambahkan pengaturan grafis/performa, *sound effects* ringan, dan shortcut keyboard (`Space` untuk Pause, `1/2/3` untuk kecepatan).
- [ ] Lakukan uji *build* installer desktop (`npm run tauri build`) dan *playtesting* 3 kuartal penuh.
```
