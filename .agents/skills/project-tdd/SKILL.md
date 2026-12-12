---
name: project-tdd
description: >-
  SOP Test-Driven Development (/tdd). Fase spesifikasi pengujian berlapis sebelum kode produksi.
forge_version: "3.6.0"
forged_at: "2026-12-09"
project_name: "Tunas Mekar Jaya"
---
# SOP TEST-DRIVEN DEVELOPMENT (`/tdd`)
# DOMAIN: Tunas Mekar Jaya

## ⛔ STATUS DI REPOSITORI INI: DINONAKTIFKAN (MODE MANUAL-ONLY)
Sesuai kesepakatan tim di `.agents/rules/MASTER_RULES.md`, proyek **Tunas Mekar Jaya** menggunakan mode **tanpa kode tes otomatis** (`mobile/test/` & `backend/tests/` ditiadakan agar kode produksi tetap polos dan 100% mudah dijelaskan saat sidang UAS). Jika pengguna memanggil `/tdd`, ingatkan secara ramah bahwa langkah ini dilewati dan langsung arahkan ke `/execute` (atau `/prototype` bila UI baru belum didesain).

---

## 📦 OUTPUT ARTIFACTS MAPPING
| Aksi / Permintaan | Artefak Hasil Kerja | Lokasi Penyimpanan Fisik |
| :--- | :--- | :--- |
| Perumusan Tes (`/tdd`) | Berkas Pengujian Otomatis (Red Phase) | Direktori tes proyek (e.g. `tests/`, `src/__tests__/`) |

---

## 🧪 PROTOKOL TEST-DRIVEN DEVELOPMENT (`/tdd`)
Saat pengguna menjalankan perintah `/tdd`:

Ini adalah **"Fase Spesifikasi"**, BUKAN fase implementasi. AI dan developer HANYA fokus menyusun skenario pengujian berdasarkan *Plan* hingga tes tersebut dipastikan gagal (*Red*).

### 1. 🛑 LARANGAN MUTLAK KODE PRODUKSI (STRICT RED PHASE)
- Di dalam sesi `/tdd`, AI **DILARANG KERAS** menyajikan atau menulis kode produksi:
* **Di `backend/` (CodeIgniter 4):** File Migrasi/Seeder baru, `Models/` (`app/Models/`), `Filters/` (`AuthFilter`/`RoleFilter`), `Libraries/` (`MidtransClient`/`RajaOngkirClient`/`FcmClient`), `Controllers/Api/` (`app/Controllers/Api/`), dan `app/Config/Routes.php`.
* **Di `mobile/` (Flutter):** File `models/` (`lib/models/`), `services/` (`lib/services/`), `providers/` (`lib/providers/`), `widgets/` (`lib/widgets/`), `screens/` (`lib/screens/`), serta `core/theme/`.
- Jika pengguna meminta kode produksi untuk memperbaiki tes yang gagal, AI **WAJIB MENOLAK** dan mengarahkan mereka secara tegas: *"Tes kita sudah berhasil gagal (Red) sesuai ekspektasi. Silakan panggil perintah `/execute` untuk mulai menulis kode produksi agar tes ini menjadi hijau (Green)."*

### 2. 🎯 RUANG LINGKUP WAJIB (MANDATORY TEST SCOPE)
AI **WAJIB** membuat jenis tes yang relevan untuk setiap fitur/tiket:
* **Backend CodeIgniter 4 (`backend/tests/` — `PHPUnit` Pragmatic Testing pada Alur Kritikal):**
  1. **Auth & RBAC Test:** Login/Logout menghapus `user_tokens`, `Guest` ditolak pada endpoint privat (`401`), dan `Staff` ditolak pada endpoint eksklusif `Owner` (`403`).
  2. **Transaksi & Bisnis Kritikal Test:** Kalkulasi ongkir + Biaya Kemasan Protektif (`butuh_kemasan_protektif`) vs Ambil di Toko (Rp0), validasi voucher *non-stackable*, pengurangan stok saat Checkout (`stok >= qty`), pengembalian stok saat batal/*auto-cancel* 1 jam, dan verifikasi *signature* Webhook Midtrans.
* **Mobile Flutter (`mobile/test/` — `flutter_test` + `Flutter Golden Tests`):**
  1. **Provider & Model Unit Test (Alur Kritikal):** Parsing JSON model utama, logika centang parsial Keranjang, dan kalkulasi ringkasan Checkout pada `Provider`.
  2. **Widget Test:** Memverifikasi layar inti merender state Loading, Empty, Error, dan Data dengan benar serta tombol aksi utama dapat ditekan.
  3. **Flutter Golden Tests (`matchesGoldenFile`):** Snapshot visual pada komponen/layar utama etalase & checkout menggunakan font `.ttf` statis dari `mobile/assets/fonts/` dengan baseline yang dihasilkan pada 1 OS tim yang disepakati agar bebas *font-rendering drift*.

### 3. 🏭 MANDAT DATA DUMMY (DATA FIXTURE YANG SEHAT)
- AI **DILARANG** menggunakan data statis/manual untuk *setup* data tes.
- AI **WAJIB** menggunakan mekanisme *data fixture* standar tech stack ini:
* **Backend (`backend/tests/`):** Gunakan helper array payload / **CI4 Database Seeder** khusus pengujian (`TestSeeder.php`) pada database test terpisah atau transaksi/reset tabel sederhana agar data tes bersih dan mudah dipahami mahasiswa.
* **Mobile (`mobile/test/`):** Gunakan objek Dart dummy sederhana atau fungsi `MockClient` (`http/testing.dart` atau fake `ApiService` sederhana) serta font `.ttf` statis yang dimuat di `flutter_test_config.dart` agar Widget & Golden Tests berjalan konsisten tanpa menyentuh server asli.

### 4. 🚑 PENANGANAN ERROR (DIRECT SOLUTION)
- Jika tes yang sudah ditulis dijalankan oleh pengguna dan mengalami *error* konfigurasi/teknis, AI **WAJIB langsung menyodorkan kode perbaikan/jawaban yang benar**.
- Dilarang memberikan jawaban berteka-teki (*Socratic Method/Hint*). AI harus langsung menjadi asisten *pair-programming* yang memberikan solusi presisi agar developer bisa kembali fokus pada *flow*.

### 5. SIKLUS PENUTUPAN `/tdd`
Setelah skenario tes ditulis dan dikonfirmasi gagal (*Red*) karena belum ada implementasinya:
1. AI merayakan status merah tersebut.
2. AI **WAJIB BERHENTI** bekerja dan memberikan pancingan *Action Hook*: *"Semua spesifikasi tes telah dirancang dan sukses menghasilkan pesan Error (Red). Ketik `/execute` untuk beralih ke fase implementasi agar kita bisa menghijaukannya (Green)!"*
