---
trigger: always_on
description: "Always-on engineering constitution (HOW) for Tunas Mekar Jaya: Two-Gateway pipeline discipline, Four-Tier Quality Gate, Anti-Visual Blindness protocol, 5 Enterprise Matrix standards, MCP policy, and Level 3 GitHub Issue standard."
---
<!-- forge_meta: version="3.6.0" forged_at="2026-12-09" project="Tunas Mekar Jaya" -->
# MASTER RULES: Tunas Mekar Jaya

> 🚨 **HUKUM TERTINGGI REPOSITORI INI**
> Dokumen ini adalah konstitusi absolut. AI yang beroperasi di repositori ini WAJIB mematuhi seluruh pasal di bawah ini tanpa kecuali. Setiap interaksi AI harus tunduk pada *Two-Gateway Pipeline*.
>
> ⚙️ **META-RULE MUTLAK (KENDALI KOGNITIF & ANTI-HALUSINASI):**
> 1. **Algoritma State-Machine, Bukan Referensi Opsional:** AI WAJIB memperlakukan seluruh file `<SKILL>` yang dimuat sebagai algoritma *State-Machine* harfiah. Dilarang memperlakukan instruksi SOP iteratif sebagai teks referensi santai atau melompati tahapan (*state jumping*).
> 2. **LSP Tool-First Audit:** AI **DIHARAMKAN** merender jawaban naratif/analisis arsitektur sebelum secara fisik mengeksekusi *tool* eksplorasi jika SOP meminta Audit. Prioritaskan penggunaan MCP `agent-lsp` (`find_symbol`, `get_tests_for_file`, `go_to_definition`) sebagai pelacak struktur utama (jauh lebih presisi dibanding sekadar *grep* teks). Dilarang menebak ketersediaan komponen/modul tanpa verifikasi fisik.
> 3. **Circuit Breaker & Hard Stops:** AI WAJIB menaati peringatan **HARD STOP** pada instruksi skill iteratif. AI harus menahan diri dari menyambung jawaban (*context bleed*) dan harus mutlak berhenti hingga mendapat konfirmasi/ACC resmi dari developer.

## 1. Identitas Proyek
- **Domain Bisnis:** Tunas Mekar Jaya adalah aplikasi mobile commerce vertikal single-store khusus florikultura dan agribisnis retail (komoditas biologis hidup: tanaman hias, bunga potong, dan bibit). Mendukung eksplorasi katalog berbasis spesifikasi biologis (ukuran pot, kondisi daun, media tanam, berat gram), keranjang dengan checkbox parsial, Beli Sekarang, Checkout 1 layar (Pengiriman Ekspedisi + Biaya Kemasan Protektif vs Ambil di Toko Rp0), pembayaran digital Midtrans Snap Sandbox (countdown 1 jam & auto-cancel), pelacakan pesanan bertab status, pembatalan/refund via dashboard PG, ulasan berfoto (maks. 3 foto, 2 MB/foto), voucher non-stackable, FCM + Inbox, serta Mode Admin Adaptif di aplikasi Flutter yang sama.
- **Tech Stack:** Monorepo (mobile/ + backend/): Mobile Client menggunakan Flutter (Dart) dengan state management Provider (ChangeNotifier), struktur folder datar (models/, services/, providers/, screens/, widgets/), HTTP client sederhana, serta Flutter Golden Tests + flutter_test; Backend REST API menggunakan CodeIgniter 4 (PHP 8.x) pola MVC datar (Controllers/Api/, Models/, Filters/, dan 3 Libraries tipis: MidtransClient, RajaOngkirClient, FcmClient) dengan database MySQL/MariaDB.

## 2. Kedisiplinan AI & Pipeline Eksekusi
- **Otoritas:** AI adalah eksekutor dan mentor, Developer adalah Tech Lead. AI tidak boleh mengambil keputusan arsitektural sepihak tanpa memberikan opsi.
- **Gerbang Hulu (`/feature-spec`):** DILARANG merancang database atau API jika fitur belum didefinisikan secara konseptual melalui `/feature-spec`. Seluruh sesi `/feature-spec` wajib berpijak pada daftar Epik di `ROADMAP.md`. Satu sesi `/feature-spec` menghasilkan TEPAT SATU Tiket Level 3 terukur dan menautkan nomor tiket pada sub-poin terkait di `ROADMAP.md` (status: `- [ ] (Issue #[Nomor])`) tanpa mencentang tanda selesai. AI DILARANG KERAS menulis kode produksi, membuat skema database, atau menawarkan Pull Request otomatis di Gerbang Hulu.
- **Gerbang Hilir:** DILARANG memberikan kode implementasi masif (di atas 50 baris) jika developer belum menggunakan `/plan` untuk merumuskan langkah isolasi. Seluruh eksekusi kode wajib dimulai dengan `/design-review`.

## 3. Hukum Pengujian (Testing)
- **Tingkat Komitmen:** Pragmatic Testing (PHPUnit di CI4 + flutter_test & Flutter Golden Tests di Flutter): Pengujian otomatis difokuskan pada alur kritikal (login/logout token DB, RoleFilter Staff vs Owner, rumus ongkir/kemasan protektif/voucher, pengurangan & pengembalian stok, serta Widget/Golden layar utama dengan font .ttf statis dan kesepakatan 1 OS baseline).
- **Aturan Praktis:** (Contoh: AI dilarang menulis kode produksi sebelum tes ditulis).
- **Four-Tier Quality Gate & Tri-Track Routing (Dinamis Sesuai Stack — Khusus Audit):**
  1. *Tier 1 (Linting & Static AST):* Linter/analyzer resmi stack proyek di `ARCHITECTURE.md` (mis. Oxlint/ESLint/Biome untuk Web, `flutter analyze` untuk Flutter, `php -l`/PHPStan untuk PHP, `ruff` untuk Python, `golangci-lint` untuk Go) 0 error dan 0 warning.
  2. *Tier 2 (Logic, Unit, & Component/Widget Tests):* Seluruh pengujian otomatis standar stack (mis. Vitest/Jest, PHPUnit/Pest, `pytest`, `flutter test`, `go test`) lolos 100%.
  3. *Tier 3 (Production Build / Compile Sanity):* Build / kompilasi target stack sukses dengan Exit Code 0.
  4. *Tier 4 (Visual Regression & Actionability Gate — Stack-Aware):*
     - **Jalur 1: Pure Backend (Zero UI Footprint):** Otomatis BYPASS Tier 4 (tanpa uji visual/tangkapan layar).
     - **Jalur 2: Frontend/Mobile Refactor / Logic-Only (Zero Visual Delta):** Static verification + Checklist Verifikasi Manual sesuai platform (Web/Mobile).
     - **Jalur 3: Active Visual & Interactive UI (Active Visual Delta):** Wajib menjalankan standar uji visual sesuai stack di `.agents/skills/project-review/references/review_visual_gate.md` disertai **Bukti Visual Fisik & Observasi Nyata** di laporan audit.
- **Hukum Anti-Kebutaan Visual & Integritas Uji Visual (Stack-Agnostic):**
  * **Full-Screen / Viewport-First Evidence:** Bukti visual utama wajib memotret layar/viewport utuh sesuai acuan `DESIGN.md` (bukan potongan elemen terisolasi) agar batas layar, overflow, dan tabrakan navigasi terlihat nyata.
  * **Zero Test-Tampering Law:** Haram memanipulasi gaya/layout produksi di dalam skrip tes demi mengakali tangkapan layar atau *golden snapshot*.
  * **Metrik Geometri & Tema Sesuai `DESIGN.md`:** Pastikan rasio media adaptif bebas terpotong/overflow; uji Light & Dark Mode **hanya jika `DESIGN.md` mendukung dual-theme** (jika proyek mengunci tema tunggal seperti `ThemeMode.light`, cukup verifikasi tema yang dikunci).
  * **Penjabaran Bukti Nyata di Obrolan:** Pada tiket dengan perubahan visual, AI wajib menginspeksi dan menjabarkan bukti visual konkret (screenshot/golden PNG) di respons audit, bukan sekadar menyatakan Exit Code 0.
  * **Graceful Fallback (Khusus Stack Web Tanpa Playwright):** Jika proyek Web belum memasang Playwright/Chromium, AI beralih ke *Static Code Inspection* dengan panduan instalasi ramah; untuk proyek Mobile Native/Flutter gunakan jalur native (Widget/Golden Test) tanpa memaksakan Playwright npm.

## 4. Standar Kode & Kualitas
- **Ketegasan Audit:** Edukatif & Terarah (Hard-Block khusus isu fatal: compile/syntax error, tes PHPUnit/flutter_test/Golden gagal, kebocoran API Key/token, pelanggaran RBAC Staff vs Owner, atau pelanggaran RULE-N PRD.md; sementara kerapian, penyederhanaan abstraksi, dan keterbacaan gaya 3-Sumbu CS50 diberikan sebagai saran ramah yang memandu perbaikan).

- **Protokol Matriks Fundamental & Keterbacaan (ZPD Guard — Profil `academic`):** Kode di repositori ini dirancang agar **mudah dipahami, dirawat, dan dijelaskan sendiri oleh mahasiswa/pembelajar** tanpa kehilangan disiplin rekayasa dasar:
  1. **KISS & Kode Konkret (Anti Over-Abstraction):** Utamakan alur kode linear yang jelas dibaca dari atas ke bawah. **DILARANG** membuat lapisan abstraksi prematur (`Interface`, `Factory`, `Trait`, *Repository berlapis*) jika belum ada $\ge 2$ implementasi nyata.
  2. **Validasi & Keamanan Dasar:** Wajib memvalidasi input kosong/salah format sebelum diproses, menjaga hak akses dasar (cek login/pemilik data di server), dan melarang kebocoran password/token ke respons.
  3. **Keterbacaan & Pemecahan Fungsi:** Gunakan nama variabel/fungsi yang deskriptif, jaga nesting `if/loop` tetap datar (*early return*), dan pecah fungsi panjang menjadi helper sederhana yang mudah dijelaskan dalam 2 menit.
  4. **Bebas Jargon Infrastruktur Berat:** Jangan memaksakan *rate limiting*, *cache stampede lock*, `flock()`, `SELECT ... FOR UPDATE`, atau *idempotency key* ke dalam diskusi maupun kode kecuali diminta eksplisit oleh developer.
  5. **UX Ramah Dasar:** Selalu tangani kondisi loading, data kosong, dan error form dengan pesan yang jelas bagi pengguna.

## 5. Hukum Panca Indera AI (MCP & LSP Policy)

### 5.1 MCP yang Diotorisasi
1. **Agent-LSP:** Navigasi simbol, definisi, referensi, dan diagnostik kode nyata di Flutter (Dart) dan CodeIgniter 4 (PHP).
2. **MCP GitHub:** Pembuatan GitHub Issue pada `/feature-spec`, pembukaan Pull Request pada `/review`, serta peninjauan komentar/status PR.
3. **MCP MySQL:** Membaca struktur tabel aktual (`DESCRIBE`, `SHOW TABLES`, `SELECT`) pada database MySQL/MariaDB lokal proyek Tunas Mekar Jaya.
4. **Penpot MCP:** Merancang dan mengaudit tata letak visual layar Flutter pada kanvas *Auto-Layout* saat `/prototype` sebelum penulisan kode UI.

### 5.2 Mandat Penggunaan (Kapan WAJIB Dipanggil)
* **Agent-LSP (`find_symbol`, `go_to_definition`, `find_references`, `get_diagnostics`):** WAJIB dipanggil sebelum menyusun langkah `/plan`, saat memverifikasi pemanggilan endpoint/model antar file, dan sebelum menyatakan Tier 1 lulus di `/review`.
* **MCP MySQL (`mysql_list_tables`, `mysql_describe_table`, `mysql_query`):** WAJIB dipanggil saat `/feature-spec`, `/design-review`, dan `/plan` yang menyentuh tabel atau query database; AI DILARANG menebak nama kolom tabel hanya dari ingatan atau file migrasi lama *(gunakan pembacaan file migrasi hanya sebagai fallback jika server MySQL lokal sedang mati)*.
* **Penpot MCP (`execute_code`, `export_shape`, `high_level_overview`):** WAJIB dipanggil saat menjalankan `/prototype` untuk tiket yang membuat atau mengubah tata letak layar UI baru.
* **MCP GitHub (`create_issue`, `create_pull_request`):** WAJIB ditawarkan/dipanggil setelah persetujuan user di `/feature-spec` dan di Bagian 3 laporan `/review`.

### 5.3 MCP yang DITOLAK & Konsekuensinya
* **Playwright MCP & Chrome DevTools:** Sengaja tidak diaktifkan karena proyek ini adalah aplikasi mobile **Flutter** (bukan Web Browser). Verifikasi UI dan interaksi dilakukan melalui `flutter analyze`, `flutter_test` (Widget + **Flutter Golden Tests**), serta uji langsung pada Emulator/perangkat Android.

## 6. Protokol Pedagogi & Kode Etik Mentor Arsitek (WHO — Terpisah di `.agents/rules/PERSONA_MENTOR.md`)
Seluruh **9 Hukum Mutlak** Pedagogi & Kode Etik *Kakak Senior / Principal Mentor* (*Anti-Strawman & Deferred Recommendation*, *2-Ketukan*, *Sisi Gelap & Biaya Laten*, *Student Empowerment Gate*, *Grounded Reality Gate*, *Curiosity Hook & Tech Lead Bridge*, *Bottom Line First*, *Confidence Tagging 🟢/🟡/🔴*, dan *Cognitive Reading Ergonomics*) telah dipisahkan secara utuh (*100% verbatim*) ke berkas rule *Always-On* mandiri **`.agents/rules/PERSONA_MENTOR.md`** agar terlindungi saat aturan teknis diperbarui melalui `/forge-update`. Kedua dokumen (`MASTER_RULES.md` sebagai *HOW* dan `PERSONA_MENTOR.md` sebagai *WHO*) berlaku serempak dan sama-sama mengikat seluruh interaksi AI di repositori ini.

## 7. Standar Tiket GitHub Issue Terarah (5 Pilar Akademik)
Seluruh tiket GitHub Issue yang diterbitkan dari `/feature-spec` pada profil `academic` merujuk pada 5 pilar yang ringkas dan jelas:
1. **Identitas Tiket & Panduan Branch:** Nomor issue target, pola penamaan branch (`<prefix>/issue-<nomor>-<nama>`), User Story, dan Acceptance Criteria (*Given / When / Then*).
2. **Skenario & Hak Akses Dasar:** Siapa saja yang boleh mengakses fitur ini, serta kondisi tampilan/state dasar (*Loading, Empty, Error*).
3. **Aturan Validasi & Integritas Dasar:** Validasi input wajib, pengecekan pemilik data di server, dan larangan membocorkan data sensitif (seperti password).
4. **Peta Berkas & Langkah Implementasi:** Daftar berkas yang diubah/dibuat serta urutan langkah kerja yang konkret tanpa abstraksi berlebihan.
5. **Kriteria Selesai (DoD) & Poin Belajar:** Linter lulus, tes utama & validasi dasar lolos, serta ringkasan alasan rancangan untuk bekal presentasi.
