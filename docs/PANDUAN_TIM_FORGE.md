# PANDUAN PENGERJAAN TIM KELOMPOK 5 (ALUR FORGE)

**Proyek:** Tunas Mekar Jaya (`mobile/` Flutter + `backend/` CodeIgniter 4 REST API + MySQL)  
**Tim:** Sofyan Yunus Rohman *(Lead)*, Nabila Islami Cinta Widianti, Muhammad Fatih Abdul Aziz  
**Prinsip Utama:** Semua anggota paham dan mampu menjelaskan kodenya sendiri dalam 2 menit saat demo/sidang UAS.

---

## 1. Pembagian Jobdesk & Prioritas Scope

Pondasi **Epik 1 (`E1-S1` & `E1-S2`)** dikerjakan lebih dulu sebagai pijakan bersama. Setelah **PR #8 (`E1-S2b`)** di-merge ke `main`, pengerjaan dilanjutkan secara paralel per jalur *end-to-end* (Backend CI4 + Mobile Flutter) agar setiap anggota menguasai alur utuh fiturnya sendiri:

### A. Sofyan *(Lead — Jalur Transaksi Inti, Ongkir, & Payment Gateway | Tingkat: Sulit)*
- **`E2-S2`** *(Riskiest Path #1)*: Integrasi **RajaOngkir Komerce API V2** tingkat Kecamatan + cache wilayah di MySQL, Pengaturan Toko `Owner` (*origin* & tarif Biaya Kemasan Protektif), serta CRUD Buku Alamat `Customer`.
- **`E2-S4`**: Keranjang Belanja (*Checkbox* parsial + `Beli Sekarang`) & Checkout 1 Layar terpadu (**Pengiriman Ekspedisi** vs **Ambil di Toko Rp0**).
- **`E2-S5`** *(Riskiest Path #2)*: Pembuatan pesanan `Belum Bayar` + pengurangan stok linear (`stok >= qty`), Snap Token **Midtrans Sandbox**, tampilan Snap di Flutter, dan layar status bayar (+ pemulihan *Ubah Metode*).
- **`E2-S6`**: Endpoint **Webhook Midtrans** (verifikasi *signature*) & **Auto-Cancel 1 Jam** untuk mengembalikan stok otomatis.
- **`E3-S1`** *(Epik 3 — Kandidat De-Scoping #1)*: Integrasi **FCM Push Notification** + Kotak Masuk Notifikasi. *(Jika waktu mepet, cukup pertahankan Kotak Masuk Notifikasi in-app di DB tanpa FCM).*

### B. Nabila *(Anggota 2 — Jalur Katalog Admin, Etalase Pembeli, & Ulasan | Tingkat: Menengah)*
- **`E2-S1`**: Dashboard Operasional Admin (`Staff`/`Owner`: pesanan harian & stok menipis) + CRUD Kategori & Katalog Tanaman (unggah foto kamera/galeri, spesifikasi biologis, & *Soft Delete*/Arsip).
- **`E2-S3`** *(mulai setelah `E2-S1` siap)*: Beranda dinamis, Eksplorasi/Pencarian Terpadu (riwayat pencarian, kata kunci populer, bar Urutkan, & *Bottom Sheet* Filter), Detail Produk, dan Favorit (*Wishlist*).
- **`E3-S2`** *(Epik 3 — Scope Disunat)*: Ulasan & Testimoni **Rating Bintang + Teks** untuk pesanan `Selesai` **(tanpa fitur unggah/kompresi 3 foto, sesuai kesepakatan penyederhanaan scope tim)**, agregasi rata-rata rating produk, dan tombol **Sembunyikan (Moderasi)** khusus `Owner`.

### C. Fatih *(Anggota 3 — Jalur Profil, Pesanan, & Manajemen Owner | Tingkat: Menengah)*
- **`E1-S3`** *(bisa langsung dikerjakan paralel lebih awal)*: Profil Biodata `Customer` & Halaman Bantuan (daftar FAQ + tombol *deep link* WhatsApp Toko).
- **`E2-S7`**: Siklus Pemenuhan & Pembatalan — layar `Pesanan Saya` bertab status + `Beli Lagi`, kelola Pesanan Masuk & input resi (`Staff`/`Owner`), batal instan (`Belum Bayar`), serta Persetujuan Batal & update status Refund (`Owner`).
- **`E3-S4`** *(Epik 3)*: CRUD Akun Karyawan (`Staff`) & **Laporan Ringkas Penjualan** (omzet & jumlah transaksi per periode) khusus `Owner`.

### D. Tugas Fleksibel & Penutup Bersama
- **`E3-S3`** *(Voucher Diskon `Owner` + Rekomendasi Pelengkap — Kandidat De-Scoping #2)*: Dikerjakan bersama oleh siapa yang paling cepat selesai di Epik 3, atau ditunda jika waktu mepet.
- **`E3-S5`** *(Uji End-to-End & `/ship`)*: Dikerjakan bertiga bersama menjelang demo UAS.

> **Catatan Penyempitan Scope:** Fitur upload/kompresi 3 foto di `E3-S2` sudah **resmi dipangkas** (cukup bintang + teks). Jika deadline makin mepet di akhir, urutan pemangkasan berikutnya adalah `E3-S1` (hilangkan FCM, sisakan Inbox DB) lalu `E3-S3` (tunda voucher). Jalur Core Epik 1–2 serta `E3-S4` dipertahankan utuh untuk demo.

---

## 2. Fase 0 — Setup Pertama Kali di Laptop (Setelah Clone)

Jalankan langkah ini **1 kali saja** saat baru pertama kali meng-clone proyek (panduan alat & MCP lengkap ada di [ONBOARDING.md](../ONBOARDING.md)):

1. **Clone Repositori:**
   ```bash
   git clone https://github.com/nkeman200-netizen/toko-bunga-ach.git
   cd toko-bunga-ach
   ```
2. **Aktifkan 4 MCP & LSP (Wajib sebelum pakai AI Agent):**
   - Salin template [`.agents/mcp_config.example.json`](../.agents/mcp_config.example.json) ke config global laptopmu (`C:\Users\<USER>\.gemini\config\mcp_config.json` di Windows atau `~/.gemini/config/mcp_config.json` di macOS/Linux, atau pengaturan MCP profil T3 Code jika memakai profil terpisah).
   - Isi PAT GitHub pribadi, user/password MySQL lokal (database `tunas_mekar_jaya`), dan userToken Penpot.
   - **DILARANG** menaruh token asli di dalam file mana pun di folder repositori!
3. **Siapkan Backend CodeIgniter 4 & MySQL (`backend/`):**
   - Buat database MySQL lokal bernama `tunas_mekar_jaya`.
   - Jalankan perintah berikut di folder `backend/`:
     ```powershell
     cd backend
     composer install
     copy .env.example .env
     ```
   - Buka `backend/.env`, aktifkan dan sesuaikan `CI_ENVIRONMENT = development` serta `database.default.*` (`localhost`, `tunas_mekar_jaya`, user/password MySQL lokal).
   - Migrasi & isi data awal, lalu uji PHPUnit:
     ```powershell
     php spark migrate
     php spark db:seed InitialDataSeeder
     composer test
     php spark serve --port 8080
     ```
4. **Siapkan Mobile Flutter (`mobile/`):**
   ```powershell
   cd mobile
   flutter pub get
   flutter analyze
   flutter test
   ```
5. **Pengenalan Codebase 1× di Awal (`/explore`):**
   - Buka chat AI di folder proyek, ketik **`/explore`** supaya AI memandu kalian memahami struktur 4 lapisan proyek (`PRD.md`, `ROADMAP.md`, `ARCHITECTURE.md`, `DESIGN.md`, `backend/`, `mobile/`).

---

## 3. Alur Pengerjaan 1 Tiket dengan Slash Command FORGE

Setiap item di `ROADMAP.md` (mis. `E1-S3`, `E2-S1`, `E2-S2`) **wajib** melewati gerbang berurutan berikut agar kode rapi, teruji, dan tidak bertabrakan:

```text
git pull main ─▶ /feature-spec ─▶ git checkout -b ─▶ /design-review ─▶ /plan
                                                                        │
Lapor WA ◀─ PR & Merge ◀─ /review ◀─ /execute ◀─ /tdd ◀─ (/prototype) ◄─┘
```

### Langkah 1 — Pastikan `main` Terbaru *(Sebelum Mulai Tiket Baru)*
```bash
git checkout main
git pull origin main
```
*(Bila ada migrasi/package baru dari PR teman sebelumnya, jalankan `php spark migrate`, `composer install`, atau `flutter pub get` terlebih dahulu).*

### Langkah 2 — `/feature-spec` *(Gerbang Hulu: Definisi Fitur & Buat GitHub Issue)*
- **Perintah di chat AI:** `"/feature-spec saya mau kerjakan <Kode Item, mis. E2-S1>"`
- **Yang terjadi:** AI membaca `ROADMAP.md` & `PRD.md`, berdiskusi menentukan ruang lingkup tiket, lalu meminta izinmu untuk membuat **1 GitHub Issue** (`Issue #X`) dan menautkannya di `ROADMAP.md`.
- **Aturan Keras:** Di tahap ini **DILARANG** membuat branch Git baru dan **DILARANG** meminta AI langsung menulis kode!

### Langkah 3 — Buat Branch Kerja + `/design-review` *(Pintu Masuk Gerbang Hilir)*
- **Buat branch isolasi** sesuai nomor Issue yang baru terbit:
  ```bash
  git checkout -b feature/issue-<nomor>-<nama-singkat>
  # Contoh: feature/issue-9-dapur-katalog-admin
  ```
- **Perintah di chat AI:** `"/design-review untuk Issue #<nomor>"`
- **Yang terjadi:** AI mengecek desain skema MySQL (pakai MCP MySQL), potensi celah RBAC/hak akses, serta *edge case*, lalu memberi beberapa opsi rancangan. Pilih opsi yang paling kamu pahami (atau jawab `"Ikut saranmu"` jika setuju).

### Langkah 4 — `/plan` *(Menyusun Tech Spec di `docs/specs/`)*
- **Perintah di chat AI:** `"/plan"`
- **Yang terjadi:** AI menulis rencana teknis rinci (daftar file, kontrak JSON API, dan langkah pengerjaan) di `docs/specs/issue-XX-...md`.
- **Tugasmu:** Baca rencana file dan alurnya sampai kamu mengerti, lalu balas `"ACC"` jika sudah siap lanjut.

### Langkah 5 — `/prototype` *(Khusus Jika Membuat/Mengubah Layar UI Baru)*
- **Kapan dipakai:** Jika tiketmu membuat halaman Flutter baru atau mengubah layout UI. *(Jika tiket hanya menyentuh backend/logika tanpa ubah UI, lewati langkah ini).*
- **Persiapan wajib:** Buka file proyek di [design.penpot.app](https://design.penpot.app), aktifkan plugin Penpot MCP sampai berstatus **`Connected`**, baru ketik **`/prototype`**.

### Langkah 6 — `/tdd` *(Menulis Tes Sebelum Kode Produksi)*
- **Perintah di chat AI:** `"/tdd"`
- **Yang terjadi:** AI menulis pengujian otomatis lebih dulu (`backend/tests/` untuk PHPUnit dan `mobile/test/` untuk Flutter Widget/Golden Tests) yang kondisinya masih gagal (*Red Phase*) karena kodenya belum dibuat.

### Langkah 7 — `/execute` *(Menulis Kode Sampai Tes Hijau)*
- **Perintah di chat AI:** `"/execute"`
- **Yang terjadi:** AI mengimplementasikan kode Backend CI4 dan/atau Mobile Flutter mengikuti Tech Spec `/plan` sampai seluruh test lolos (*Green Phase*).
- **Tips Memahami Kode:** Jika ada fungsi yang terasa membingungkan, **berhenti sejenak dan tanya AI** (*"Jelaskan alur fungsi X dengan bahasa sederhana"*). Ingat: kamu harus bisa menjelaskannya ke dosen!

### Langkah 8 — `/review` *(Audit 4-Tier Sebelum Buat Pull Request)*
- **Perintah di chat AI:** `"/review"`
- **Yang terjadi:** AI mengaudit kelulusan 4 lapis:
  1. **Tier 1:** Linter & statis (`php -l`, `flutter analyze` → 0 error/warning) & tidak ada `print()`/`debugPrint()`/token bocor.
  2. **Tier 2:** Semua tes (`composer test` / `flutter test` + Golden PNG) lulus 100%.
  3. **Tier 3:** Build sanity (`flutter build bundle` jika ubah mobile) sukses.
  4. **Tier 4:** Khusus UI Flutter, mengecek langsung hasil PNG Golden / UI sesuai `DESIGN.md`.
- AI juga menandai `[x]` di `ROADMAP.md` dan dokumen epik, lalu **meminta izinmu** untuk commit, push, dan membuka PR di GitHub.

### Langkah 9 — Push, Buat PR, & Squash-Merge ke `main`
- Setelah kamu balas `"ACC buat PR"`, AI melakukan `git add`, `git commit`, `git push`, dan membuka Pull Request (`Closes #X`) ke `main`.
- Cek di GitHub: jika status hijau dan tidak ada konflik, lakukan **Squash and Merge** (lapor dulu di grup WA!).
- **PENTING:** **JANGAN menghapus branch** setelah di-merge! Biarkan branch tetap tersimpan di GitHub sebagai arsip pembelajaran & bukti progres kelompok.
- **Tetap di branch tiket** sampai kamu siap memulai tiket baru berikutnya (baru kembali ke `git checkout main && git pull origin main`).

---

## 4. Aturan Main Kolaborasi Tim (Anti-Bentrok & Anti-Buntu Sidang)

1. **Haram Commit Langsung ke `main`:** Semua perubahan wajib lewat branch `feature/issue-XX-...` dan Pull Request.
2. **Jangan Pindah Branch di Tengah Jalan:** Dari `/design-review` sampai `/review` + PR selesai, tetap di branch yang sama.
3. **Kesepakatan Baseline Golden Test (1 OS — Windows):** Jika Nabila atau Fatih memakai non-Windows, jangan jalankan `flutter test --update-goldens` sembarangan karena perbedaan render font antar OS bisa membuat test gagal di laptop lain. Minta Sofyan (atau generate di Windows) untuk baseline `.png` Golden.
4. **Cek `git status` Sebelum Commit:** Pastikan file `.env`, kredensial SMTP/Midtrans/RajaOngkir asli, atau config MCP pribadi tidak ikut ter-commit.
5. **Aturan 2 Menit Sebelum Merge:** Sebelum menekan *Merge PR*, pastikan pembuat PR benar-benar sudah membaca kodenya dan bisa menceritakan alur datanya secara lisan (`Screen → Provider → ApiService → Controller → Model → MySQL`).

---

## 5. SOP Laporan ke Grup WhatsApp Kelompok 5

Agar Nabila, Fatih, dan Sofyan tidak saling menimpa file, bingung kapan harus `git pull`, atau diam-diam *stuck* terlalu lama, **wajib kirim laporan ke grup WA** pada **4 momen** berikut menggunakan format di bawah.

### Momen 1 — Saat Baru Mulai Tiket *(Setelah `/feature-spec` & Buat Branch)*
> **Tujuan:** Semua tahu siapa pegang Issue mana dan tabel/folder mana yang sedang disentuh.

```text
[MULAI TIKET]
Nama: <Sofyan / Nabila / Fatih>
Tiket: <Kode Epik, mis: E2-S1> (Issue #<Nomor>)
Branch: feature/issue-<nomor>-<nama>
Fokus Area: <contoh: tabel products & categories, CRUD Admin + layar Katalog Admin>
Target Selesai: <misal: Besok malam>
```

### Momen 2 — Saat Terkena *Blocker* / Error Lebih dari 45 Menit
> **Tujuan:** Masalah cepat dibantu bareng, bukan dipendam sampai mepet deadline.

```text
[BLOCKER / BUTUH BANTUAN]
Nama: <Sofyan / Nabila / Fatih>
Tiket: <E2-XX> (Issue #<Nomor>)
Tahap Forge: </design-review / /tdd / /execute / /review>
Kendala: <jelaskan error atau kebingungannya secara singkat>
Yang Sudah Dicoba: <misal: sudah cek .env dan jalankan flutter analyze>
Butuh Apa: <misal: cek bareng / butuh tabel X dari teman / error MySQL>
```

### Momen 3 — Saat Pull Request Sudah Dibuat *(Setelah `/review` PASS)*
> **Tujuan:** Tim tahu PR siap dicek dan fitur hampir masuk ke `main`.

```text
[PR SIAP MERGE]
Nama: <Sofyan / Nabila / Fatih>
Tiket: <E2-XX> (Closes #<Nomor>)
Link PR: <tempel link PR GitHub>
Ringkasan: <1-2 kalimat fitur yang selesai>
Status Audit /review: PASS (composer test / flutter analyze / flutter test hijau)
Catatan Khusus: <misal: ada migrasi baru X / belum ada UI baru / aman langsung merge>
```

### Momen 4 — WAJIB: Sesaat Setelah PR Di-Merge ke `main`!
> **Tujuan:** Agar laptop anggota lain langsung sinkron dan tidak kaget ada tabel/file baru yang hilang.

```text
[MERGED KE MAIN — WAJIB SYNC]
Tiket: <E2-XX> (PR #<NomorPR>) sudah masuk ke `main`!
Action Wajib di Laptop Kalian (saat mau mulai tiket baru):
- [ ] git checkout main && git pull origin main
- [ ] Backend: <Ya/Tidak> jalankan `composer install`
- [ ] Backend: <Ya/Tidak> jalankan `php spark migrate`
- [ ] Backend: <Ya/Tidak> update `.env` (cek info key di bawah, JANGAN kirim password ke repo)
- [ ] Mobile: <Ya/Tidak> jalankan `flutter pub get`
Catatan Singkat: <misal: Endpoint GET /api/products sudah siap dipakai Nabila untuk E2-S3!>
```

### Rekap Harian Singkat *(Setiap Pukul 21.00 WIB / Minimal 2 Hari Sekali)*
Cukup 3 baris singkat agar ritme menuju demo UAS terpantau:
```text
[REKAP HARIAN — <Tanggal>]
- Done: <apa yang beres hari ini>
- Doing: <lagi di tahap /plan atau /execute apa>
- Blocker: <Ada (sebutkan) / Aman>
```
