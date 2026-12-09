# DEVELOPMENT ROADMAP — Tunas Mekar Jaya

> **Kompas Eksekusi & Urutan Kerja Tim (Profil: `academic`)**  
> **Sumber Kebenaran Bisnis, Aktor, Aturan (`RULE-N`), & Fitur Ditunda (`Non-Goals`):** [PRD.md](./PRD.md)  
> **Sumber Kebenaran Arsitektur Teknis:** [.agents/rules/ARCHITECTURE.md](./.agents/rules/ARCHITECTURE.md) *(dicetak pada Tahap 5)*  
> **Sumber Kebenaran Visual & Token UI:** [.agents/rules/DESIGN.md](./.agents/rules/DESIGN.md) *(dicetak pada Tahap 5)*

---

## ⚡ Epik 0: Pra-Sprint & Bootstrap Lingkungan

> ⚡ Mode Bootstrap: Item di Epik 0 tidak perlu melalui SOP `/feature-spec`–`/review`. Cukup minta AI mengeksekusinya langsung lalu commit ke `main` sebelum memulai Epik 1.

- [ ] **E0-01** `[Manual/Setup]` Eksekusi `ONBOARDING.md` (verifikasi Python 3.8+, Flutter SDK, PHP 8.x/Composer, MySQL/MariaDB, serta aktivasi MCP/LSP lokal).
- [x] **E0-02** Kalibrasi final `.agents/rules/DESIGN.md` (*Clean Botanical Modern Light Mode*, `RULE-15`) & inisialisasi kerangka awal Monorepo (`mobile/` Flutter + `backend/` CodeIgniter 4). *(Tanpa OpenAPI Spec Exporter/Scorecard — sesuai profil `academic`)*.

---

## 🧱 Epik 1: Fondasi Aplikasi, Auth Token DB, & Kerangka Navigasi *(Foundational — Memblokir Epik 2+)*

> 🛡️ Mulai Epik 1–3, setiap item WAJIB masuk lewat `/feature-spec` (tautkan `(Issue #X)`) dan hanya dicentang `- [x]` setelah lulus `/review`.

- [x] **E1-S1** *(Blocking Prerequisite)* **[Covers: FR-1, RULE-1, RULE-15]** — Skema database inti MySQL + seeder awal (akun `Owner`, `Staff`, `Customer` serta kategori & produk contoh), Splash Screen otomatis 1–2 detik, serta kerangka navigasi 4 tab bawah (`Beranda | Favorit | Pesanan | Akun`) dan App Bar Keranjang/Notifikasi. — *(Prasasti: [`docs/epics/e1-s1-fondasi-aplikasi.md`](./docs/epics/e1-s1-fondasi-aplikasi.md))*
  - [x] **E1-S1a** Skema database inti MySQL (5 tabel fondasi), 5 Model CI4 dasar, & seeder awal (`Owner`, `Staff`, `Customer`, kategori, & produk contoh) (Issue #1)
  - [x] **E1-S1b** Penyelarasan token desain Penpot (`DESIGN.md` + DDR), logo resmi, Splash Screen 1–2 detik, serta kerangka navigasi 4 tab bawah + App Bar Keranjang/Notifikasi (Issue #3)
- [ ] **E1-S2** *(Depends: E1-S1)* **[Covers: FR-2, FR-3, FR-4, RULE-10, RULE-11]** — Autentikasi Token Acak DB (`user_tokens`), Registrasi/Login/Reset & Ubah Kata Sandi/Logout, batas akses `Guest`, serta pemisahan otomatis Etalase Pembeli vs Mode Admin Adaptif (`Staff`/`Owner`) yang dijaga `AuthFilter` dan `RoleFilter` CI4. — *(Prasasti: [`docs/epics/e1-s2-autentikasi-dan-mode-role.md`](./docs/epics/e1-s2-autentikasi-dan-mode-role.md))*
  - [x] **E1-S2a** Backend REST API Autentikasi Token DB (`user_tokens`), OTP Email SMTP (`password_reset_otps`), `AuthFilter`, `RoleFilter`, & PHPUnit Tests (Issue #5)
  - [ ] **E1-S2b** Mobile Flutter Auth Flows (`02`–`06`), `shared_preferences` + `AuthProvider`, Mode Admin Adaptif (`Staff`/`Owner`), Penyelarasan Font Penpot, & Widget/Golden Tests *(Backlog)*
- [ ] **E1-S3** `[P]` *(Depends: E1-S2)* **[Covers: FR-5, FR-7, RULE-9]** — Profil Biodata `Customer` & Halaman Bantuan (daftar FAQ + tombol *deep link* WhatsApp Toko).
- **🏁 Checkpoint Demo Epik 1:** Tim dapat mendemokan login 3 peran (`Customer`, `Staff`, `Owner`) yang otomatis membuka tampilan masing-masing, `Guest` dapat masuk ke cangkang Beranda tanpa hambatan, Logout langsung menghapus token di DB, serta halaman Profil & Bantuan (FAQ + WA) berfungsi penuh.

---

## 🛠️ Epik 2: Dapur Admin, Etalase Belanja, & Transaksi Inti *(Riskiest Path First)*

- [ ] **E2-S1** `[P]` *(Depends: E1-S2)* **[Covers: FR-22, RULE-12]** — Dapur Admin (`Staff`/`Owner`): Dashboard Operasional (pesanan harian & stok menipis) + CRUD Kategori & Katalog Tanaman (unggah foto kamera/galeri, spesifikasi biologis, penanda `butuh_kemasan_protektif`, & Arsip/*Soft Delete*).
- [ ] **E2-S2** `[P]` *(Depends: E1-S2)* **[Covers: FR-6, FR-14, FR-25, RULE-4]** — *Riskiest Path #1 (API Wilayah & Ongkir):* Integrasi RajaOngkir Komerce API V2 tingkat Kecamatan + *cache* wilayah di MySQL CI4, Buku Alamat `Customer` (+ *handling notes*), serta Pengaturan Toko (*origin* ongkir & tarif Biaya Kemasan Protektif) oleh `Owner`.
- [ ] **E2-S3** `[P]` *(Depends: E2-S1)* **[Covers: FR-8, FR-9, FR-10, FR-11, RULE-10]** — Etalase Pembeli: Beranda, Eksplorasi/Pencarian Terpadu (riwayat pencarian, kata kunci populer, bar Urutkan, & *Bottom Sheet* Filter Lanjutan), Detail Produk (spesifikasi biologis & tips perawatan), serta Favorit (*Wishlist*).
- [ ] **E2-S4** *(Depends: E2-S2, E2-S3)* **[Covers: FR-12, FR-13, FR-14, FR-15, RULE-4, RULE-5]** — Keranjang Belanja (*Checkbox* Parsial) + tombol `Beli Sekarang`, serta Checkout 1 Layar Terpadu untuk **Pengiriman Ekspedisi** (ongkir *real-time* + Biaya Kemasan Protektif) dan **Ambil di Toko** (ongkir & kemasan Rp0).
- [ ] **E2-S5** *(Depends: E2-S4)* **[Covers: FR-16, FR-17, RULE-2, RULE-3, RULE-5]** — *Riskiest Path #2 (Payment Gateway):* Pembuatan pesanan `Belum Bayar` + pengurangan stok linear (`stok >= qty`), penerbitan Snap Token **Midtrans Sandbox**, tampilan Midtrans Snap di Flutter, serta layar status Menunggu/Berhasil/Gagal (+ pemulihan *Ubah Metode*).
- [ ] **E2-S6** *(Depends: E2-S5)* **[Covers: FR-18, RULE-6]** — Otomasi Pembayaran Backend: Endpoint **Webhook Midtrans** (validasi *signature* standar) & mekanisme **Auto-Cancel 1 Jam** untuk membatalkan pesanan kedaluwarsa/ditolak dan mengembalikan stok otomatis.
- [ ] **E2-S7** *(Depends: E2-S6)* **[Covers: FR-19, FR-20, FR-21, FR-23, FR-24, RULE-7, RULE-8, RULE-11]** — Siklus Pemenuhan & Pembatalan/Refund: `Pesanan Saya` bertab status + `Beli Lagi`, kelola pesanan masuk & input resi (`Staff`/`Owner`), pembatalan instan (`Belum Bayar`), serta pengajuan batal & pembaruan status Refund (`Menunggu Refund -> Refund Selesai`) oleh `Owner`.
- **🏁 Checkpoint Demo Epik 2:** Seluruh alur *end-to-end* Tunas Mekar Jaya berjalan nyata — dari `Staff` menambahkan tanaman, `Customer` checkout (Ekspedisi RajaOngkir maupun Ambil di Toko) dan melunasi via Midtrans Sandbox, Webhook mengubah status otomatis, hingga `Staff` menginput resi atau `Owner` memproses batal/refund.

---

## 🚀 Epik 3: Pengayaan Etalase, Modul Eksklusif `Owner`, & Rilis UAS (`/ship`)

- [ ] **E3-S1** `[P]` *(Depends: E2-S7)* **[Covers: FR-26]** — Integrasi **Firebase Cloud Messaging (FCM)** (simpan *device token*, kirim push notifikasi saat status bayar/kirim/batal berubah) + halaman **Kotak Masuk Notifikasi**.
- [ ] **E3-S2** `[P]` *(Depends: E2-S7)* **[Covers: FR-27, RULE-13]** — Ulasan & Testimoni Berfoto (maks. 3 foto, maks. 2 MB/foto dengan kompresi otomatis Flutter untuk pesanan `Selesai`), agregasi rata-rata rating produk, serta tombol **Sembunyikan (Moderasi)** khusus `Owner`.
- [ ] **E3-S3** `[P]` *(Depends: E2-S5)* **[Covers: FR-28, FR-8, RULE-14]** — CRUD **Kode Voucher Diskon** (`Owner`), input maks. 1 kode voucher (*non-stackable*) di Checkout dengan verifikasi Backend sebelum Snap Midtrans, serta blok **Rekomendasi Produk Pelengkap** (pupuk/pot) di Beranda & Detail Produk.
- [ ] **E3-S4** `[P]` *(Depends: E2-S7)* **[Covers: FR-25, RULE-11]** — Modul Manajemen `Owner`: CRUD akun karyawan (`Staff`) & **Laporan Ringkas Penjualan** (omzet & jumlah transaksi per periode).
- [ ] **E3-S5** *(Depends: E3-S1, E3-S2, E3-S3, E3-S4)* **[Covers: All MVP FR]** — Uji alur *end-to-end* lintas peran (`Guest`, `Customer`, `Staff`, `Owner`), poles minor antarmuka *Light Mode*, dan pembungkusan rilis demo UAS melalui `/ship`.
- **🏁 Checkpoint Demo Epik 3:** Seluruh 28 kebutuhan fungsional pada [PRD.md](./PRD.md) lengkap, stabil, mudah dijelaskan dalam 2 menit, dan siap dipresentasikan pada demo UAS.

---

## 🤝 Execution Order & Parallel Team Strategy

1. **Fase Blocking — Kerja Bersama (Epik 0 & Epik 1):**  
   Seluruh anggota **Kelompok 5** (3 orang) menuntaskan **Epik 0** lalu menyelesaikan **`E1-S1` & `E1-S2`** lebih dahulu agar tabel MySQL inti, autentikasi token DB (`user_tokens`), `RoleFilter`, dan navigasi dasar Flutter stabil di `main`.
2. **Fase Paralel Gelombang 1 (Awal Epik 2 — setelah `E1-S2` hijau):**  
   - **Anggota A:** `E1-S3` (Profil & FAQ/WA) lanjut `E2-S2` (Integrasi RajaOngkir V2 + Buku Alamat + Pengaturan *Origin*).
   - **Anggota B:** `E2-S1` (Dapur Admin Katalog & *Soft Delete*).
   - **Anggota C:** Begitu `E2-S1` selesai, kerjakan `E2-S3` (Etalase Beranda, Eksplorasi/Filter/Sortir, Detail Produk, Favorit).
3. **Fase Integrasi Transaksi (Pertengahan–Akhir Epik 2):**  
   Setelah `E2-S2` & `E2-S3` bergabung, tuntaskan berurutan `E2-S4` (Keranjang & Checkout 1 Layar) ➔ `E2-S5` (Midtrans Snap Sandbox) ➔ `E2-S6` (Webhook & Auto-Cancel 1 Jam) ➔ `E2-S7` (Pesanan Saya, Input Resi, & Batal/Refund).
4. **Fase Paralel Gelombang 2 (Epik 3 — setelah `E2-S7` hijau):**  
   Keempat modul pengayaan (`E3-S1` FCM, `E3-S2` Ulasan Berfoto, `E3-S3` Voucher & Rekomendasi, `E3-S4` Kelola Staff & Laporan `Owner`) bersifat independen sehingga 3 anggota tim dapat mengerjakannya serempak di branch terpisah sebelum berkumpul di **`E3-S5` (`/ship`)**.
