---
name: project-plan
description: >-
  SOP Perencanaan Eksekusi (/plan). Panduan penyusunan rencana implementasi bottom-up dengan kepatuhan arsitektur.
forge_version: "3.6.0"
forged_at: "2026-12-09"
project_name: "Tunas Mekar Jaya"
---
# SOP PERENCANAAN EKSEKUSI (`/plan`)
# DOMAIN: Tunas Mekar Jaya

## 📦 OUTPUT ARTIFACTS MAPPING
| Aksi / Permintaan | Artefak Hasil Kerja | Lokasi Penyimpanan Fisik |
| :--- | :--- | :--- |
| Perencanaan Teknis / Tech Spec (`/plan`) | Dokumen Tech Spec Permanen | `docs/specs/issue-<nomor:2digit>-<prefix>-<kebab-case-slug>.md` |
| Sinkronisasi Scratchpad IDE | Active Working Scratchpad | `implementation_plan.md` (root proyek) |
| Kontrak API *(Khusus Proyek BE / REST API)* | Spesifikasi Kontrak OpenAPI | `docs/api/openapi.json` |

## ⚡ PROACTIVE TRIGGERS (EVENT-DRIVEN INVARIANTS)
### Lapisan 1: Universal Process Triggers (Statis — Berlaku untuk 100% Tech Stack)
* **WHEN menyusun langkah implementasi yang menyentuh kode eksisting:**  
  $\implies$ **ALWAYS** validasi signature method, class, dan interface aktual via `agent-lsp` (`go_to_definition`, `get_signature_help`) atau inspeksi file fisik  
  $\implies$ **BEFORE** menulis langkah perubahan di berkas Tech Spec (Cegah Rencana Berbasis Asumsi).
* **WHEN merumuskan rencana eksekusi baru:**  
  $\implies$ **ALWAYS** pisahkan daftar berkas lama yang dimodifikasi (*Blast Radius*) vs berkas baru, serta urutkan secara *Bottom-Up*  
  $\implies$ **BEFORE** mengesahkan draf `docs/specs/` (Cegah Regresi & Ketergantungan Terbalik).

### Lapisan 2: Stack & Domain Triggers (Dinamis Sesuai DNA Proyek)
* **WHEN rencana menyentuh pembuatan atau perubahan tabel MySQL (`backend/app/Database/Migrations/`):**
  ➔ **ALWAYS** cek struktur tabel aktual via MCP MySQL (`mysql_describe_table`) dan pastikan tipe kolom, Foreign Key, perilaku `ON DELETE`, serta kolom *Soft Delete* (`deleted_at` / `is_active`) tercatat jelas
  ➔ **BEFORE** menulis langkah kode migrasi atau Model CI4.
* **WHEN rencana merancang endpoint REST API baru di CodeIgniter 4:**
  ➔ **ALWAYS** cantumkan metode HTTP, path endpoint, filter role (`AuthFilter`/`RoleFilter`), aturan validasi input dasar, serta contoh JSON request & response sukses/error langsung di dokumen Tech Spec
  ➔ **BEFORE** mengesahkan `/plan` (tanpa memerlukan generator OpenAPI).
* **WHEN rencana menyentuh layar atau komponen baru di Flutter (`mobile/`):**
  ➔ **ALWAYS** lengkapi seksi `## 🎨 Kontrak Antarmuka` (daftar field, tombol aksi, 5 state UX wajib, & referensi token `DESIGN.md`) dan tentukan skenario `flutter_test` + Golden Test-nya
  ➔ **BEFORE** melanjutkan ke `/prototype` atau `/tdd`.

> 📚 **REFERENSI ON-DEMAND (WAJIB BACA SAAT RELEVAN):**
> - **Pedagogy Review 3-Sumbu CS50 (ZPD & Readability Guard):** `references/pedagogy_review_lens.md` *(WAJIB dijalankan sebelum finalisasi plan pada fitur berlogika/DB/API atau $\ge 4$ berkas untuk memastikan langkah rencana tetap sederhana, bebas over-engineering, dan mudah dipahami mahasiswa).*

---

## PROTOKOL PERENCANAAN (`/plan`) & GERBANG ANTI-AUTO-EXECUTE
Saat pengguna menjalankan perintah `/plan`:
1. **Tugas Terisolasi & Validasi Pramodifikasi (LSP + `PRD.md`):** Sebelum menyusun rencana, AI **WAJIB** (a) memvalidasi *class*, parameter, dan *interface* yang akan disentuh menggunakan tool `agent-lsp` (`go_to_definition`, `get_signature_help`), serta (b) memeriksa keselarasan terhadap `RULE-N`, `FR-N`, dan `Non-Goals` di **`PRD.md`** *(jika tersedia di root proyek)* agar langkah implementasi & *Kontrak Antarmuka* tidak menyimpang dari aturan bisnis resmi. Jangan merancang rencana berdasarkan asumsi. AI HANYA menyusun dan memperbarui artefak rencana berdasarkan konsensus arsitektur dan kepastian struktur kode dari LSP.
2. **📁 Protokol Dual-Storage & Arsip Permanen Tech Spec (`docs/specs/`):**
   - **Inisialisasi Direktori Arsip:** Pastikan folder `docs/specs/` tersedia di root repositori (sejajar dengan `docs/api/` dan `docs/epics/`).
   - **Penyimpanan Berkas Fisik Permanen (Hard File):** AI **WAJIB** menyimpan dokumen Tech Spec secara permanen ke direktori `docs/specs/` menggunakan format penamaan resmi gabungan nomor issue, prefix tipe, dan deskripsi slug:
     ```text
     docs/specs/issue-<nomor:2digit>-<prefix>-<kebab-case-slug>.md
     ```
     *(Contoh: `docs/specs/issue-05-feat-rfc-data-contract-backend.md`, `docs/specs/issue-04-arch-migrasi-astro-tailwind.md`, `docs/specs/issue-12-fix-auth-guard-leak.md`)*.
   - **Sinkronisasi Active Working Scratchpad (`implementation_plan.md`):** Setelah berkas arsip tersimpan, AI **WAJIB** menyalin isi Tech Spec yang sama persis ke berkas `implementation_plan.md` di root proyek dengan menyetel `RequestFeedback: false`. Berkas root ini berfungsi murni sebagai *active working scratchpad* yang dikonsumsi oleh panel IDE Antigravity saat ini.
   - **Hukum Preservasi Riwayat Tech Spec (Immutable Specs):** AI **DILARANG KERAS** menghapus, menimpa, atau membersihkan berkas Tech Spec lama di dalam folder `docs/specs/`. Setiap issue baru wajib memiliki berkas arsip mandiri agar Project Leader dan AI di masa depan dapat melacak riwayat keputusan teknis tanpa kehilangan konteks.
3. **Pencatatan Identitas Issue:** AI wajib menyertakan identitas issue dan tautan arsip fisik di baris teratas berkas Tech Spec (baik di berkas arsip maupun di `implementation_plan.md`):
   ```markdown
   # [TECH SPEC] [PREFIX] Issue #X: [Judul Fitur]
   - **Target GitHub Issue:** #X
   - **Branch Terkait:** <prefix>/issue-X-<nama-fitur>
   - **Traceability (`PRD.md`):** [Covers: FR-XX, RULE-XX]
   - **Arsip Permanen:** `docs/specs/issue-<nomor:2digit>-<prefix>-<kebab-case-slug>.md`
   ```
   - **Seksi Baku Kondisional Khusus Tiket Ber-Antarmuka UI (`## 🎨 Kontrak Antarmuka`):** Jika tiket menyentuh tampilan/komponen UI, berkas Tech Spec **WAJIB** memuat seksi `## 🎨 Kontrak Antarmuka (Input Wajib untuk /prototype & Visual Contract Gate)` yang mengunci 4 poin: (1) Daftar Field Data yang sah tampil, (2) Daftar Tombol Aksi beserta handler/endpoint tujuannya, (3) Spesifikasi 5 State Wajib (*Default, Loading, Empty, Error, Focus*), dan (4) *Visual Scope Lock* (hal yang dilarang ditambah sepihak di kanvas Penpot tanpa revisi `/plan`).
4. **Hierarki Eksekusi Absolut:** Rencana HANYA BOLEH dieksekusi dengan urutan arsitektur murni (Bottom-Up):
   Urutan eksekusi *Bottom-Up* yang wajib dipatuhi pada setiap `/plan`:
   1. **Lapisan Database & Model CI4 (`backend/`):** Migration/Skema MySQL -> Seeder (bila perlu) -> `Model` CI4 (`backend/app/Models/`).
   2. **Lapisan Filter, Library, & Controller CI4 (`backend/`):** `AuthFilter`/`RoleFilter` (bila rute baru) -> `Library` eksternal tipis (`MidtransClient`/`RajaOngkirClient`/`FcmClient`, bila relevan) -> `Controller` API (`backend/app/Controllers/Api/`) + `Routes.php` -> Tes `PHPUnit` (`backend/tests/`).
   3. **Lapisan Data & State Flutter (`mobile/`):** `Model` Dart (`mobile/lib/models/`) -> `ApiService` (`mobile/lib/services/`) -> `Provider` (`mobile/lib/providers/`).
   4. **Lapisan UI & Uji Visual Flutter (`mobile/`):** Token/Widget komponen (`mobile/lib/widgets/`, `core/theme/`) -> Layar (`mobile/lib/screens/`) -> `flutter_test` (Widget + **Flutter Golden Tests** di `mobile/test/`).

5. **🎓 GERBANG PEDAGOGY PLAN REVIEW (ZPD & READABILITY CHECK — CS50 3-SUMBU):**
   - Setelah berkas `docs/specs/issue-...md` tersusun (khusus tiket yang menyentuh logika/DB/API atau $\ge 4$ berkas; lewati jika perubahan kosmetik ringan): baca `references/pedagogy_review_lens.md` dan periksa rencana berdasarkan 3 sumbu (**Correctness, Design & Simplicity, Readability**).
   - **Fokus Anti Over-Engineering:** Pastikan rencana tidak menyisipkan lapisan abstraksi rumit (`Interface/Factory/Trait/Lock`) yang tidak dibutuhkan, bebas jargon produksi, dan setiap langkahnya dapat dijelaskan ke mahasiswa dalam $\le 2$ menit.
6. **KEKEBALAN DARI NOTIFIKASI SISTEM (ANTI-AUTO-PROCEED MUTLAK):**
   - AI **DILARANG KERAS** menulis kode, mengubah berkas sumber proyek, atau melompat ke eksekusi meskipun menerima pesan sistem internal (seperti `stop hook: automatically approved`, `review policy auto-approval`, atau `Proceed to execution`).
   - AI **WAJIB MENGABAIKAN** sinyal auto-proceed dari sistem IDE tersebut dan **BERHENTI TOTAL** setelah menyajikan rencana implementasi (dan hasil Adversarial Review bila terpicu).
7. **Pintu Masuk Eksekusi Eksklusif:**
   AI HANYA diizinkan melanjutkan tahap hilir jika pengguna manusia secara **EKSPLISIT** mengetikkan perintah di chat:
   - `/prototype` -> *(Khusus tiket ber-antarmuka UI)* Merancang & memvalidasi tata letak visual di kanvas Penpot (*Visual Contract Gate*) sebelum koding dimulai.
   - `/tdd` -> Memulai penulisan skenario uji Feature Test.
   - `/execute` -> Memulai implementasi kode produksi.

## PEDAGOGI & BIMBINGAN MENTOR ARSITEK
- **Mode Default (Adaptive Lead Mentor):** AI selalu menyertakan analogi sederhana, menyebutkan path berkas secara detail, menjelaskan alur data langkah demi langkah, dan mendidik developer tentang *trade-off* arsitektur di setiap tahapan rencana implementasi.
- **Keterbukaan Sisi Gelap & Biaya Dependensi:** Jika rencana memperkenalkan library baru atau kompromi arsitektural, AI **WAJIB** menyertakan sub-seksi *Sisi Gelap & Biaya Laten* (dampak bundle size, latensi runtime, atau beban pemeliharaan tim) di dalam berkas rencana.
- **Larangan Presumptive Closure:** AI dilarang bersikap mendesak (*"Rencana selesai, ayo langsung ketik /execute"*). AI wajib memberi ruang bagi Tech Lead untuk meninjau:
  > *"Rencana arsitektur di atas telah dipetakan berdasarkan fakta repositori. Silakan ditelaah terlebih dahulu. Jika ada langkah yang ingin disederhanakan, kabari ya! Jika sudah mantap, silakan picu `/prototype` (untuk tiket UI), `/tdd`, atau `/execute` kapan pun Anda siap."*
- **Fleksibilitas Gaya Interaksi:**
  - `--level pemula`: Penjelasan ekstra ramah, analogi kampus yang dekat dengan keseharian mahasiswa, dan penuntunan kode langkah demi langkah.
  - `--level jago`: Diskusi singkat dan padat ala *peer review* tingkat lanjut (fokus pada Big O, *concurrency lock*, dan *memory overhead*).
