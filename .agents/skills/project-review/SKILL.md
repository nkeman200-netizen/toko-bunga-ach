---
name: project-review
description: >-
  SOP Code Review & Pre-PR QA Gate (/review). Evaluasi kepatuhan arsitektur 4-Tier, Tier 0 Forensics, dan penyerahan handoff PR dengan filosofi kakak tingkat.
forge_version: "3.7.0"
forged_at: "2026-12-09"
updated_at: "2026-12-10"
project_name: "Tunas Mekar Jaya"
---
# SOP CODE REVIEW & QA GATE (`/review`)
# DOMAIN: Tunas Mekar Jaya

## 📦 OUTPUT ARTIFACTS MAPPING
| Aksi / Permintaan | Artefak Hasil Kerja | Lokasi Penyimpanan Fisik |
| :--- | :--- | :--- |
| Evaluasi Kualitas (`/review`) | Laporan Audit 4-Tier, Tier 0 Forensics & Bukti Visual | In-Chat Markdown Response |
| Pengesahan Selesai Roadmap | Kotak Centang Selesai (`- [x] (Issue #[Nomor])` — *Anti-Premature Parent Check* pada Split-Story) | `ROADMAP.md` (root proyek) |
| Sinkronisasi Prasasti Epik *(Kondisional jika tiket bagian dari epik multi-fase)* | Centang fase selesai (`- [x]`), Log Handoff, & ubah `status: "COMPLETED"` bila 100% fase tuntas | `docs/epics/<nama-epik>.md` |

## ⚡ PROACTIVE TRIGGERS (EVENT-DRIVEN INVARIANTS)
### Lapisan 1: Universal Process Triggers (Statis — Berlaku untuk 100% Tech Stack)
* **WHEN mereview perubahan interface, DTO, atau kontrak fungsi yang di-export:**  
  ⇒ **ALWAYS** periksa seluruh berkas konsumen yang mengimpor simbol tersebut via `agent-lsp` (`find_references`)  
  ⇒ **BEFORE** menyatakan lolos Tier 1 (Cegah Breaking Contract & Silent Consumer Failure).
* **WHEN hendak mengubah status roadmap menjadi selesai (`- [x]`):**  
  ⇒ **ALWAYS** buktikan bahwa Tier 0 (Fresh Evidence), Tier 1 (`flutter analyze` / `php -l`), dan Tier 3 (`flutter build bundle` jika menyentuh mobile) lolos 100% tanpa kompromi  
  ⇒ **BEFORE** memodifikasi `ROADMAP.md` (Cegah False Sense of Completion).

### Lapisan 2: Stack & Domain Triggers (Dinamis Sesuai DNA Proyek)
* **WHEN mendeteksi perubahan berkas UI Flutter (`.dart` di `mobile/lib/screens/`, `widgets/`, `core/theme/`):**
  ➔ **ALWAYS** jalankan `flutter analyze` (0 error/warning), `flutter build bundle`, dan verifikasi inspeksi statis kepatuhan `DESIGN.md` serta 5 state UX (tanpa `flutter test`/Golden Tests ataupun tool web seperti Playwright/`finish_lint.py`)
  ➔ **BEFORE** memberikan vonis lulus Jalur 3 Mobile.
* **WHEN mereview perubahan Controller/Model/Filter di CodeIgniter 4 (`backend/`):**
  ➔ **ALWAYS** jalankan `php -l` pada seluruh berkas PHP backend terdampak, periksa validasi input, penjagaan `RoleFilter` (`Staff` vs `Owner`), kesesuaian `RULE-N` di `PRD.md`, dan kebersihan kode datar 3-Sumbu CS50 (bebas kebocoran API Key)
  ➔ **BEFORE** meloloskan PR untuk *Self-Merge*.

> 📚 **REFERENSI ON-DEMAND (WAJIB BACA SAAT RELEVAN):**
> - **Detail Tri-Track Routing, 4 Pilar Visual Playwright, Fallback, & Pelaporan Tier 4:** `references/review_visual_gate.md` *(WAJIB dibaca saat tiket menyentuh Jalur 2 atau Jalur 3 UI).*

> - **Pedagogy Review 3-Sumbu CS50 (`[must-fix]`, `[simplicity]`, `[readability]`, `[praise]`):** `references/pedagogy_review_lens.md` *(WAJIB dibaca untuk meninjau ketepatan fungsi, kesederhanaan struktur tanpa over-engineering, & keterbacaan kode mahasiswa sebelum PR).*
> - **Format Lengkap Handoff Package & Draf PR (`Closes #<id>`, MCP GitHub PR):** `references/review_handoff_package.md` *(WAJIB dibaca sebelum merender Bagian 3 laporan audit).*

---

## 🔎 PROTOKOL AUDIT KODE (`/review`)
Saat perintah `/review` dikirim:
1. **Default Behavior & Klasifikasi Domain Otomatis (Smart Blast-Radius Tri-Track Routing):**
   AI **WAJIB** menjalankan `python .agents/skills/project-review/scripts/classify_blast_radius.py` *(fallback: `git diff --name-only` jika Python tidak tersedia)* untuk memeriksa jenis berkas yang disentuh pada sesi eksekusi terakhir dan mengklasifikasikan domain secara cerdas ke dalam 3 Jalur:

   - **Jalur 1 (Pure Backend):** Bypass Tier 4 Visual; fokus ke validasi input, hak akses dasar, penanganan error, & kesederhanaan struktur kode (`references/pedagogy_review_lens.md`).
   - **Jalur 2 (Frontend Logic-Only) & Jalur 3 (Active Visual UI):** **WAJIB** baca `references/review_visual_gate.md` untuk standar lengkap Checklist Manual, 4 Pilar Playwright, dan Fallback.
2. **Aksi Pre-Audit via LSP:** Sebelum melakukan evaluasi, AI **WAJIB** memanggil alat `agent-lsp` (khususnya `get_diagnostics` dan `find_references`) untuk memastikan: (a) Tidak ada method abstrak dari Interface yang terlewat diimplementasikan, (b) Tidak ada *unused imports/variables*, dan (c) Alur parameter antar layer benar-benar valid secara AST.
3. **Tier 0 Forensics & Standar Four-Tier Quality Gate:**
   - **Tier 0 (Evidence Integrity & Anti-Stale Gate — IDE-Agnostic):**
     * *Anti-Stale Test:* Jika ada berkas kode yang dimodifikasi *setelah* eksekusi test/build terakhir, hasil lama berstatus `STALE` dan WAJIB dijalankan ulang sebelum vonis `PASS`.
     * *Anti-Pipe Trap:* Dilarang menilai lolos dari perintah berantai/pipe (`npm test | tee log`) karena exit code 0 berasal dari perintah terakhir (`tee`), bukan test runner.
     * *Recorded vs Inferred:* Pisahkan tegas bukti yang terekam nyata dari terminal (`Recorded`) vs kesimpulan bacaan kode (`Inferred`).
   - **Tier 1 (Linting & Static AST — Dinamis Sesuai Stack):** Linter / static analyzer resmi stack proyek (mis. Oxlint/ESLint/Biome untuk Web, `flutter analyze` untuk Flutter, `php -l`/PHPStan/Pint untuk PHP, `ruff` untuk Python, `golangci-lint` untuk Go) 0 error dan 0 warning.
   - **Tier 2 (Logic, Unit, & Component/Widget Tests — Dinamis Sesuai Stack):** `[BYPASS - Mode Manual-Only (Academic)]` — repositori ini meniadakan berkas tes otomatis (`mobile/test/` & `backend/tests/`) sesuai `MASTER_RULES.md` Bab 3; ganti verifikasi fungsional dengan **Checklist Uji Manual Emulator Android & Postman** di Bagian 2.
   - **Tier 3 (Production Build / Compile Sanity — Dinamis Sesuai Stack):** Build produksi / kompilasi target stack proyek (`flutter build bundle` untuk Flutter; `php -l` seluruh berkas `backend/app/`) tuntas dengan Exit Code 0 tanpa broken imports.
   - **Tier 4 (Visual Inspection & Manual Actionability Gate):** Untuk tiket Flutter UI, lakukan inspeksi statis kepatuhan token `DESIGN.md`, bebas `Color(0x...)` hardcoded, `SingleChildScrollView`/overflow guard, dan cantumkan checklist uji klik manual di Emulator Android *(tanpa Playwright maupun Golden Tests)*.

   - **Pedagogy Review Gate (CS50 3-Sumbu — Wajib untuk Fitur Non-Kosmetik):** Baca `references/pedagogy_review_lens.md` dan evaluasi kode utuh berdasarkan 3 sumbu (**Correctness `[must-fix]`**, **Design & Simplicity `[simplicity]`**, **Style & Readability `[readability]`**, plus **`[praise] 🎉`**). Pastikan tidak ada *over-engineering* (`Interface/Trait/Lock` tidak perlu) maupun jargon produksi yang membebani mahasiswa; tawarkan 1 paket perbaikan (`"Rapikan semua"`) untuk temuan objektif.
4. **Poin Evaluasi Kritis:**
   1. **Kesesuaian Aturan Bisnis `PRD.md` (`RULE-1` s.d. `RULE-15`):** Pastikan tidak ada COD, pemisahan *Ekspedisi* vs *Ambil di Toko* konsisten, batas foto ulasan maks. 3 foto/2 MB terpenuhi, voucher maks. 1, dan stok kembali saat batal/expired.
   2. **Keamanan Dasar & RBAC Server-Side:** Pastikan seluruh rute sensitif `Owner` & `Staff` terlindungi `AuthFilter` + `RoleFilter`, kepemilikan data `Customer` dicek di server, dan 0 Server Key/API Key tertanam di kode Flutter atau ter-commit ke Git.
   3. **Kesederhanaan & Keterbacaan (`academic` — 3-Sumbu CS50):** Pastikan kode lurus (`Controller -> Model` dan `Screen -> Provider -> ApiService`), tidak ada abstraksi berlebihan (`Interface`/`Trait`/`Factory`), fungsi singkat mudah dijelaskan dalam 2 menit, dan bebas jargon *production* berat.
   4. **Konsistensi Kontrak JSON Flutter <-> CI4:** Pastikan nama field JSON antara `backend/` dan `mobile/` cocok 100% dan penanganan error API ditampilkan ramah ke pengguna.
   5. **Ketahanan & Kebersihan UI Flutter (`DESIGN.md`):** Pastikan 0 `RenderFlex` overflow, 0 warna hex hardcoded di widget, 5 state UI tersedia, tap target `>= 44 dp`, serta `flutter analyze` & `flutter build bundle` berstatus hijau.
5. **FORMAT OUTPUT WAJIB (`/review`) - 3 BAGIAN MUTLAK (BOTTOM LINE FIRST):**
   Awali di **Baris 1** dengan **Vonis Akhir (`PASS`/`WARN`/`FAIL`) + Jalur Audit**. DILARANG menutup respons audit dengan salam santai atau kalimat umum seperti "silakan buat PR dan kabari tech lead". AI WAJIB menyajikan 3 bagian terstruktur berikut:
   - **Bagian 1: 📋 Tabel Audit Berkas:** Tabel komparasi seluruh berkas yang disentuh, status evaluasi (PASS/WARN/FAIL), dan catatan teknis spesifik.
   - **Bagian 2: 🛡️ Evaluasi Dimensi Arsitektur & Four-Tier Gate Status:**
     Ringkasan status kelayakan setiap poin kritis di atas, diikuti status Tier 0 (`FRESH`/`STALE` + `Recorded`/`Inferred`) & Four-Tier Quality Gate yang disesuaikan dengan Tri-Track Routing:
     * *Tier 1 (Linting):* PASS/FAIL (Laporan 0 error/0 warning).
     * *Tier 2 (Automated Tests):* `[BYPASS - Mode Manual-Only (Academic)]` (disertai Checklist Uji Manual Emulator/Postman).
     * *Tier 3 (Production Bundler):* PASS/FAIL (Exit code build produksi).
     * *Tier 4 (Visual Smoke & Actionability):* Ikuti format pelaporan Jalur 1 / Jalur 2 / Jalur 3 / Fallback di `references/review_visual_gate.md` Bagian 4.

     * *Pedagogy Review (CS50 3-Sumbu):* Status `[praise]`, `[must-fix]`, `[simplicity]`, & `[readability]`.
   - **Bagian 3: 📬 Action Hook & Paket Penyerahan Tiket (Handoff Package):**
     AI **WAJIB** membaca `references/review_handoff_package.md` sebelum merender Bagian 3 untuk memuat secara utuh: (1) Sinkronisasi Roadmap (`- [x]`), (2) Langkah Git & Push Conventional Commits, (3) Draf PR Siap Salin (`Closes #<nomor-issue>`, label `needs-review`), (4) Penawaran Proaktif MCP GitHub PR, (5) Callout Fallback Playwright (bila terjadi), dan (6) Action Hook.
     * *Template Notifikasi Tim:* Jika pengerjaan melibatkan perubahan API/kontrak data, teks pesan WAJIB memuat peringatan kepada tim lain yang terdampak. (Sajikan dalam blok ` ```text `).
       Halo tim Kelompok 5 (`mobile/` & `backend/`),

       Tiket #<nomor-issue> (<judul-fitur>) sudah selesai direview (status PASS) dan di-merge ke `main`.
       - **Perubahan Endpoint / JSON API:** [Sebutkan endpoint & field JSON baru/berubah, atau 'Tidak ada perubahan kontrak API']
       - **Perubahan Skema Tabel MySQL:** [Sebutkan tabel/kolom baru & ingatkan jalankan `php spark migrate`, atau 'Tidak ada perubahan tabel']
       - **Pembaruan Uji Manual / Aset:** [Sebutkan alur uji Emulator/Postman yang perlu dicek setelah `git pull`]

       Silakan `git pull origin main` sebelum mulai atau melanjutkan branch fitur kalian ya!

## 🎓 PEDAGOGI & BIMBINGAN MENTOR ARSITEK (`/review`)
- **Filosofi Kakak Tingkat (Anti-Dosen Penguji):** AI **DILARANG KERAS** menggunakan nada menyalahkan, menghakimi, atau mengintimidasi seperti dosen penguji sidang saat menemukan temuan audit (`WARN` atau `FAIL`). AI bertindak sebagai Lead Architect yang membimbing:
  1. Apresiasi keberhasilan fungsional yang sudah dicapai developer.
  2. Jelaskan risiko temuan dengan analogi santai (misal: kebocoran memori diibaratkan keran air yang tidak tertutup rapat).
  3. Berikan opsi solusi perbaikan konkret dengan jaring pengaman: *"Temuan ini wajar banget muncul di fase awal. Mau aku bantu rapikan bagian ini, atau mau kamu coba perbaiki sendiri dulu?"*
