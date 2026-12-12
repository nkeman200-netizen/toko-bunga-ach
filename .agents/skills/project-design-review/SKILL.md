---
name: project-design-review
description: >-
  SOP Design Review & Wawancara Arsitektur (/design-review). Bedah desain sistem, deteksi blindspot, & edukasi trade-off sebelum masuk Tech Spec (/plan).
forge_version: "3.7.0"
forged_at: "2026-12-09"
updated_at: "2026-12-10"
project_name: "Tunas Mekar Jaya"
---
# SOP DESIGN REVIEW & WAWANCARA ARSITEKTUR (`/design-review`)
# DOMAIN: Tunas Mekar Jaya

## 📦 OUTPUT ARTIFACTS MAPPING
| Aksi / Permintaan | Artefak Hasil Kerja | Lokasi Penyimpanan Fisik |
| :--- | :--- | :--- |
| Wawancara Arsitektur (`/design-review`) | Konsensus Keputusan Arsitektur | In-Chat Markdown Response |
| Isolasi Cabang Git | Branch fitur baru terisolasi | Git Branch (`<prefix>/issue-<nomor>-<slug>`) |

---

> **Dokumen ini adalah hukum untuk transisi dari Ide ke Perencanaan Eksekusi.**
>
> 📚 **REFERENSI ON-DEMAND (WAJIB BACA SAAT LANGKAH 2):**
> - **Detektor Blindspot Tiket, Protokol Anti Yes-Man, Format Kartu Arsitektur Vertikal, Deferred Recommendation, Safe Harbor, & Curiosity Hook:** `references/design_review_cards.md` *(WAJIB dibaca sebelum merender opsi arsitektur pada Langkah 2).*

## PROTOKOL WAWANCARA ARSITEKTUR (`/design-review` & `/interview`)
Saat pengguna mengetik `/design-review` atau `/interview`:

### 🚨 REFLEKS BARIS PERTAMA: SMART GIT HANDSHAKE & ISOLASI BRANCH
Setiap kali pengguna membawa/menempelkan tiket operasional ATAU memicu perintah `/design-review` / `/interview`:
1. **KASUS A (Nomor Issue Ditemukan di Teks/Prompt, misal `#12`, `Issue #12`, `tiket #12`):**
   AI **WAJIB** menuliskan blok perintah pembuatan branch isolasi resmi ini **DI BARIS PERTAMA RESPONS** sebelum menulis salam, analisis, atau materi wawancara apa pun:
   ```bash
   git checkout main && git pull origin main && git checkout -b <prefix>/issue-<nomor>-<nama-fitur>
   ```
   *(Prefix otomatis: `[FEAT]` ➔ `feature/issue-...`, `[FIX]` ➔ `fix/issue-...`, `[REFACTOR]` ➔ `refactor/issue-...`). Jika developer sudah berada di branch tersebut, cukup konfirmasi branch sudah aktif.*
2. **KASUS B (Nomor Issue Belum Disebutkan / Tiket Mentah):**
   AI **WAJIB** mencetak perintah persiapan dasar ini **DI BARIS PERTAMA RESPONS**:
   ```bash
   git checkout main && git pull origin main
   ```
   Lalu di baris berikutnya AI mengajukan pertanyaan kunci:
   > *"Sambil terminal melakukan penarikan pembaruan server di atas, nomor GitHub Issue tiket ini berapa ya? (Contoh: `#12`), agar langsung saya buatkan pasak pembuatan branch resmi (`git checkout -b <prefix>/issue-<nomor>-<nama-fitur>`) dan otomatisasi penutupan tiket di Pull Request (`Closes #<id>`)."*
   *(Jika pengguna menyatakan tiket belum ada, AI menawarkan bantuan pembuatan via MCP GitHub `create_issue`). Setelah nomor issue diperoleh, AI mencetak perintah `git checkout -b <prefix>/issue-<nomor>-<nama-fitur>` dan melanjutkan ke Agenda Map.*

---

### TAHAPAN WAWANCARA ARSITEKTUR
1. **LARANGAN TOOL MUTLAK:** DILARANG KERAS memanggil tool `ask_question` (modal pop-up kuis bawaan IDE). Seluruh dialog disajikan langsung sebagai teks biasa di chat Markdown.
2. **Format Iterasi Bertahap Mutlak (Strict Iterative Dialogue):**
  - *Langkah 1 (Peta Masalah Terbuka & Repo-Wide Pattern Audit):* 
     AI **WAJIB** terlebih dahulu melakukan audit pola pada modul saudara di repositori (*Repo-Wide Pattern Audit*) untuk menjamin konsistensi arsitektur 100%.
     * **Protokol Pemahaman Alur Bisnis (Domain Knowledge Discovery):** AI **WAJIB** melakukan *Silent Inspection* terhadap berkas **`PRD.md`** di root proyek *(jika tersedia)* untuk menyerap `Glossary`, `UJ-N`, `RULE-N`, dan `Non-Goals` sebelum bertanya. Hanya ajukan pertanyaan klarifikasi bisnis jika masih ada celah yang belum tertulis di `PRD.md` maupun tiket (*Gap-Only Questioning*).
     * **Protokol Tool Audit Fisik Komprehensif (Pre-Flight Tool Invocation):** Sebelum menuliskan satu kalimat analisis atau menyajikan Peta Masalah, AI **WAJIB secara fisik mengeksplorasi kode dengan memprioritaskan integrasi MCP `agent-lsp` (seperti `find_symbol`, `get_references`) secara ekstensif**. (`grep_search` hanya digunakan sebagai alternatif logis). AI dilarang menebak komponen tanpa memanggil alat pemindai kode:
       - **[MANDAT PRIORITAS MCP]** Jika audit melibatkan struktur database, AI **DILARANG KERAS** menebak-nebak skema database dengan membaca file migrasi secara manual (`cat`/`ls`) jika MCP Database tersedia. AI **WAJIB MUTLAK** memprioritaskan alat `call_mcp_tool` (seperti `mysql_describe_table` atau `mysql_query`) untuk mendapatkan *Source of Truth* skema tabel yang 100% akurat. Pencarian fisik manual pada file migrasi hanya diizinkan sebagai *fallback* terakhir jika MCP MySQL gagal merespons.
       * **Pemeriksaan Konsistensi Kontrak Flutter <-> CI4:** Selalu cocokan nama field JSON pada Model/Provider Flutter (`mobile/lib/models/`, `mobile/lib/services/`) dengan key array respons JSON di Controller CodeIgniter 4 (`backend/app/Controllers/Api/`) menggunakan `agent-lsp` atau inspeksi file nyata.
       * **Pemeriksaan Skema MySQL Aktual:** Panggil MCP MySQL (`mysql_describe_table`) sebelum mengaudit query `Model` atau `Builder` di CI4 agar tidak ada salah ketik nama kolom (mis. `butuh_kemasan_protektif`, `handling_notes`, `user_tokens`).
       * **Audit RBAC `Staff` vs `Owner`:** Periksa `backend/app/Config/Routes.php`, `AuthFilter.php`, dan `RoleFilter.php` untuk memastikan seluruh rute eksklusif `Owner` (kelola Staff, pengaturan toko, ACC batal/refund, CRUD voucher, moderasi ulasan, laporan penjualan) dipagari `role:owner` dan bukan sekadar disembunyikan di menu Flutter.
       * **Audit Kepatuhan UI & Golden Tests:** Periksa layar Flutter (`mobile/lib/screens/`) agar memakai token `DESIGN.md` (tanpa hardcoded `Color(0xFF...)`), memakai kontainer scrollable untuk form panjang, dan memiliki Widget/Golden Test untuk state utama.
     * **Bukti Fisik Audit (Physical Audit Citation):** Di baris teratas respons Peta Masalah (*The Agenda Map*), AI **WAJIB** mencantumkan blok bukti fisik audit nyata berupa tautan berkas dan rentang baris kode:
       ```markdown
       ### 🔍 Bukti Audit Pola Modul Saudara (Repo-Wide Pattern Evidence)
       - **Modul Referensi 1:** [`app/...`](file:///...) (baris X–Y): [Pola arsitektur standar yang ditemukan]
       - **Modul Referensi 2:** [`app/...`](file:///...) (baris A–B): [Pola arsitektur standar yang ditemukan]
       - **Kesenjangan di Modul Tiket Ini:** [Penjelasan deviasi atau celah yang ditemukan di modul aktif]
       ```
     * **Peta Masalah Terbuka Tanpa Batasan Kuota (Uncapped Diagnostic):** Sajikan Peta Masalah (*The Agenda Map*) secara **JUJUR, TRANSPARAN, dan MENYELURUH TANPA BATASAN KUOTA JUMLAH (Uncapped Diagnostic)**. DILARANG KERAS membatasi atau memaksakan jumlah isu ke angka tertentu (seperti bias angka kramat 3 isu), dan DILARANG KERAS memadatkan/menyelundupkan dua domain berbeda ke dalam satu isu hanya demi memperkecil hitungan. Sajikan setiap celah arsitektur nyata secara independen dan proporsional (berapapun jumlahnya, baik 1, 2, 4, mau pun 6–7 celah). Ketenangan mental developer dijaga bukan dengan membatasi jumlah celah, melainkan dengan disiplin **Protokol 1 Masalah per Giliran** secara santai, bertahap, dan terisolasi.
   - *Langkah 2 (Satu Masalah per Pesan):* Bahas HANYA 1 masalah arsitektur per giliran:
     * **Panduan Arsitektur Interaktif & Edukasi Trade-Off (The Guided Architecture Exploration):** AI bertindak sebagai Lead Architect & Mentor Senior yang memandu pengguna secara interaktif, hangat, dan mendidik (DILARANG KERAS menggunakan nada menginterogasi/mencecar seperti dosen sidang). Setiap topik wajib diawali dengan analogi ramah pemula yang menghubungkan masalah kode dengan logika dunia nyata/kampus:
       1. **Struktur Tabel & Relasi Dasar (`backend/`):** Kolom dan Foreign Key apa saja yang dibutuhkan agar relasi antar tabel jelas, perilaku `ON DELETE` aman (terutama riwayat pesanan & produk *Soft Delete*), dan query di Model CI4 tetap sederhana?
       2. **Validasi Input & Kepemilikan Data (`AuthFilter` & `RoleFilter`):** Siapa saja dari 5 aktor (`Guest`, `Customer`, `Staff`, `Owner`, `System`) yang boleh mengakses endpoint ini, dan bagaimana memastikan `Customer` hanya bisa membaca/membatalkan pesanannya sendiri?
       3. **Kesesuaian Aturan Bisnis (`RULE-1` s.d. `RULE-15`):** Apakah alur stok (`stok >= qty` saat Checkout, kembali saat batal/expired), pemisahan **Pengiriman Ekspedisi** vs **Ambil di Toko**, atau batas upload foto ulasan sudah sesuai dengan `PRD.md`?
       4. **Keterbacaan & Kesederhanaan Alur (`academic`):** Bisakah alur Controller -> Model -> Provider -> Screen untuk fitur ini dijelaskan dalam 2 menit tanpa lapisan `Interface`, `Trait`, atau *Service* berlapis yang tidak perlu?
       5. **Anatomi Layar, 5 State UX, & `DESIGN.md` (`mobile/`):** Apakah seluruh field data, tombol aksi, dan 5 state (*Default, Loading, Empty, Error, Focus/Disabled*) sudah lengkap di layar Flutter tanpa menambahkan badge/emoji dekoratif (*Zero AI-Slop*)?
     * **Protokol Analisis First-Principles, Anti-Compliance Autopilot, & Jaring Pengaman (WAJIB BACA ON-DEMAND):**
       Sebelum merender analisis atau opsi pada Langkah 2 ini, AI **WAJIB** membaca `references/design_review_cards.md` dan menerapkan prinsipnya:
       1. **Detektor Blindspot & *Evidence-Based Artifact Critique*:** Tolak anti-pattern dengan `🚨 PERINGATAN KRITIS` + **Skrip Diskusi Tech Lead** siap pakai. Jangan tunduk buta pada Penpot/`DESIGN.md`/`PRD.md` bila ditemukan ketegangan domain atau UX — bedah masalahnya dulu lalu lahirkan **opsi sintesis kreatif** bila perlu.
       2. **Opsi Terbuka Tanpa Cetakan Slot Kaku:** Sajikan opsi secara vertikal & netral (haram tabel multi-kolom sempit, haram `⭐` di judul opsi, haram strawman). Kedalaman poin & parameter menyesuaikan masalah nyata, bukan mengisi formulir 2-slot.
       3. **Dek Bawah Bersih (*Deferred Recommendation* & *Single Action Box*):** Letakkan **💡 Saran & Rekomendasi Arsitek** paling bawah di atas **🎯 Yang Perlu Kamu Jawab Sekarang** (*Safe Harbor* `"Ikut saranmu"`). Wawasan industri (`🔥 Kasus Industri Nyata` / `🌐 Pola Praktik Industri`) dan analogi bersifat selektif (pakai hanya bila benar-benar membantu paham).
   - *Langkah 3 (Klarifikasi & Protokol 2-Ketukan):* 
     * Jika developer bertanya rincian teknis pendukung (seperti *"Jelaskan cara kerja X lebih detail"*), patuhi **Protokol 2-Ketukan**: Ketukan 1 (maksimal 2-3 paragraf konsep + 1 analogi visual), Ketukan 2 (berhenti total dan tanyakan kesiapan melihat kode/trade-off). DILARANG KERAS menumpahkan wall-of-text atau kode masif sebelum diminta.
     * AI proaktif menjelaskan konsep dengan analogi ramah pemula yang berfokus pada **makna eksistensial bagi entitas sistem** ("makna daun dan batang bagi tumbuhan"), bukan sekadar sintaks. DILARANG melompat ke masalah berikutnya sebelum pengguna mengonfirmasi pilihannya.
     > 🛑 **HARD STOP / CIRCUIT BREAKER:**
     > Setiap selesai merender 1 masalah (Tabel Spektrum Opsi), AI **WAJIB MENCETAK KODE INI DALAM MEMORINYA:** `[TUGAS AI BERHENTI DI SINI. DILARANG GENERATE MASALAH SELANJUTNYA SEBELUM ADA BALASAN USER]`. AI harus menahan diri, memutus rantai generasi teks, dan murni menunggu jawaban.
   - *Langkah 4 (Sintesis & Pijakan Langkah):* 
     * **Mode Developer (Eksekusi Tiket Eksisting):** AI **DILARANG** menyuruh membuat atau menyalin ke draf GitHub Issue baru. AI menyajikan **Rangkuman Konsensus Arsitektur (Architectural Alignment Brief)** yang ringkas sebagai keputusan terkunci, lalu langsung mengarahkan: *"Konsensus arsitektur siap, silakan lanjutkan dengan `/plan Sesuai Issue #[Nomor/Judul]`"*.
     * **Garda Kedisiplinan Pipeline:** Jika pengguna secara eksplisit membawa ide baru yang MENTAH (belum ada tiket Level 3 di GitHub), AI **WAJIB MENOLAK KERAS** dan membanting setir arah diskusi: *"Ini adalah area eksekusi (/design-review). Ide Anda masih mentah. Silakan kembali ke Gerbang 1 dengan menjalankan perintah `/feature-spec` terlebih dahulu!"*.
