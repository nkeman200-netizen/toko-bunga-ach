# [TECH SPEC] [FEAT] Issue #1: Skema Database Inti MySQL, Model Dasar CI4, & Seeder Awal (E1-S1a)
- **Target GitHub Issue:** [#1](https://github.com/nkeman200-netizen/toko-bunga-ach/issues/1)
- **Branch Terkait:** `feature/issue-1-skema-db-inti-seeder`
- **Traceability (`PRD.md`):** `[Covers: RULE-1, RULE-4, RULE-11, RULE-12, DEC-6, DEC-7, DEC-19]` *(Pondasi data untuk `FR-1`, `FR-3`, `FR-10`, `FR-22`, `FR-25`)*
- **Arsip Permanen:** `docs/specs/issue-01-feat-skema-db-inti-seeder.md`
- **Prasasti Epik Terkait:** `docs/epics/e1-s1-fondasi-aplikasi.md` *(Fase 1 dari 2)*

---

## 1. Ringkasan Konsensus Arsitektur & Konteks Audit
Berdasarkan sesi `/design-review` untuk **Issue `#1`**, empat keputusan arsitektur berikut telah disahkan:
1. **Driver Uji & Tipe Kolom MySQL:** Grup `$tests` pada [`backend/app/Config/Database.php`](backend/app/Config/Database.php) diarahkan ke **`MySQLi`** (`db_tmj_ac_test`, bersih dari database lama `tunas_mekar_jaya_test`) agar 100% identik dengan database utama `db_tmj_ac`, termasuk penggunaan kolom `ENUM('customer','staff','owner')` asli MySQL pada `users.role`.
2. **Konvensi Model & Relasi 5 Tabel:** Seluruh 5 Model CI4 (`UserModel`, `UserTokenModel`, `CategoryModel`, `ProductModel`, `StoreSettingModel`) menggunakan **`$returnType = 'array'`** dan `$useTimestamps = true`. Relasi FK menggunakan `ON DELETE CASCADE` untuk `user_tokens.user_id -> users.id` dan `ON DELETE RESTRICT` untuk `products.category_id -> categories.id`, serta `$useSoftDeletes = true` (`deleted_at`) pada `ProductModel` (`RULE-12`).
3. **Proteksi Data Sensitif (`UserModel`):** Memisahkan metode aman publik (`findSafeById(int $id)`, `sanitizeUser(array $user)`) yang membuang `password_hash`, dari metode internal autentikasi (`findByEmail(string $email)`), agar kode datar dan mudah dijelaskan dalam 2 menit tanpa callback `$afterFind` yang tersembunyi.
4. **Strategi Seeder Anti-Duplikat (`InitialDataSeeder`):** Menggunakan pola ***Skip if Exists*** (cek `email`, `slug`, atau `id = 1` sebelum `insert`) agar aman dijalankan ulang tanpa menimpa data uji lokal tim.

### Sisi Gelap & Biaya Teknis yang Diterima
- **Ketergantungan Layanan MySQL Lokal saat `composer test`:** Memindahkan grup `$tests` dari `SQLite3 :memory:` ke `MySQLi` (`db_tmj_ac_test`) membuat `PHPUnit` menjamin perilaku FK & `ENUM` 100% identik produksi, tetapi mewajibkan server MySQL lokal menyala dengan database `db_tmj_ac_test` tersedia di tiap laptop anggota Kelompok 5 (konfigurasi default dapat di-override lewat `backend/.env` dengan prefix `database.tests.*`).
- **Tanggung Jawab Konsistensi Tipe FK CI4:** Karena `Forge::addField('id')` bawaan CI4 menghasilkan `INT(9)` tanpa `unsigned`, seluruh migrasi pada proyek ini **wajib** mendefinisikan primary key `id` secara eksplisit sebagai `INT(11) UNSIGNED AUTO_INCREMENT` agar cocok 100% dengan kolom Foreign Key (`INT(11) UNSIGNED`) dan terhindar dari MySQL `errno 150`.

---

## 2. Spesifikasi Skema Database Inti (5 Tabel MySQL — `db_tmj_ac` & `db_tmj_ac_test`)

*(Catatan: Menggunakan format timestamp CI4 `Config\Migrations::$timestampFormat = 'Y-m-d-His_'` dan tipe key seragam `INT(11) UNSIGNED`.)*

### Tabel 1: `users` (`2026-12-09-000001_CreateUsersTable.php`)
- `id`: `INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY`
- `nama`: `VARCHAR(100) NOT NULL`
- `email`: `VARCHAR(120) NOT NULL` (**`UNIQUE`**)
- `no_hp`: `VARCHAR(20) NULL`
- `password_hash`: `VARCHAR(255) NOT NULL` *(wajib hasil `password_hash()`, 0 plaintext)*
- `role`: `ENUM('customer', 'staff', 'owner') NOT NULL DEFAULT 'customer'` (`RULE-11`)
- `is_active`: `TINYINT(1) NOT NULL DEFAULT 1`
- `created_at`: `DATETIME NULL`
- `updated_at`: `DATETIME NULL`

### Tabel 2: `user_tokens` (`2026-12-09-000002_CreateUserTokensTable.php`)
- `id`: `INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY`
- `user_id`: `INT(11) UNSIGNED NOT NULL` (**FK** $\rightarrow$ `users.id`, `ON UPDATE CASCADE`, **`ON DELETE CASCADE`**)
- `token`: `VARCHAR(64) NOT NULL` (**`UNIQUE`** — siap menampung `bin2hex(random_bytes(32))` di `E1-S2`)
- `expires_at`: `DATETIME NULL`
- `created_at`: `DATETIME NULL`

### Tabel 3: `categories` (`2026-12-09-000003_CreateCategoriesTable.php`)
- `id`: `INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY`
- `nama`: `VARCHAR(100) NOT NULL`
- `slug`: `VARCHAR(120) NOT NULL` (**`UNIQUE`**)
- `deskripsi`: `TEXT NULL`
- `is_active`: `TINYINT(1) NOT NULL DEFAULT 1`
- `created_at`: `DATETIME NULL`
- `updated_at`: `DATETIME NULL`

### Tabel 4: `products` (`2026-12-09-000004_CreateProductsTable.php`)
- `id`: `INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY`
- `category_id`: `INT(11) UNSIGNED NOT NULL` (**FK** $\rightarrow$ `categories.id`, `ON UPDATE CASCADE`, **`ON DELETE RESTRICT`**)
- `nama`: `VARCHAR(150) NOT NULL`
- `slug`: `VARCHAR(170) NOT NULL` (**`UNIQUE`**)
- `deskripsi`: `TEXT NULL`
- `harga`: `INT(11) UNSIGNED NOT NULL DEFAULT 0`
- `stok`: `INT(11) UNSIGNED NOT NULL DEFAULT 0`
- `berat_gram`: `INT(11) UNSIGNED NOT NULL DEFAULT 500` *(wajib `> 0` untuk kalkulasi ongkir RajaOngkir di `E2-S2`/`E2-S4`)*
- `ukuran_pot`: `VARCHAR(50) NULL` *(spesifikasi biologis)*
- `kondisi_daun`: `VARCHAR(100) NULL` *(spesifikasi biologis)*
- `media_tanam`: `VARCHAR(100) NULL` *(spesifikasi biologis)*
- `tips_perawatan`: `TEXT NULL` *(spesifikasi biologis)*
- `butuh_kemasan_protektif`: `TINYINT(1) NOT NULL DEFAULT 1` (`RULE-4`, `DEC-19`: `1` untuk tanaman hidup, `0` untuk pot/pupuk)
- `foto_utama`: `VARCHAR(255) NULL`
- `is_active`: `TINYINT(1) NOT NULL DEFAULT 1`
- `created_at`: `DATETIME NULL`
- `updated_at`: `DATETIME NULL`
- `deleted_at`: `DATETIME NULL` *(kolom Soft Delete `RULE-12`, diindeks `[deleted_at, id]`)*

### Tabel 5: `store_settings` (`2026-12-09-000005_CreateStoreSettingsTable.php`)
- `id`: `INT(11) UNSIGNED AUTO_INCREMENT PRIMARY KEY` *(single-row `id = 1` sesuai `RULE-1`)*
- `nama_toko`: `VARCHAR(120) NOT NULL`
- `alamat_toko`: `TEXT NULL`
- `no_whatsapp`: `VARCHAR(25) NOT NULL` *(tautan halaman Bantuan `FR-7` / `RULE-9`)*
- `origin_city_id`: `INT(11) UNSIGNED NULL` *(diisi `Owner` pada `E2-S2`)*
- `origin_subdistrict_id`: `INT(11) UNSIGNED NULL` *(diisi `Owner` pada `E2-S2`)*
- `origin_label`: `VARCHAR(150) NULL`
- `biaya_kemasan_protektif`: `INT(11) UNSIGNED NOT NULL DEFAULT 5000` (`RULE-4`, `DEC-19`)
- `updated_at`: `DATETIME NULL`

*(Catatan: Pada `down()` di seluruh migrasi, `dropTable(..., true)` disusun aman ketika `migrate:rollback` berjalan secara terbalik dari `store_settings` $\rightarrow$ `products` $\rightarrow$ `categories` $\rightarrow$ `user_tokens` $\rightarrow$ `users`.)*

---

## 3. Peta Berkas Terdampak (*Blast Radius*)

### Berkas Eksisting yang Dimodifikasi
1. `backend/app/Config/Database.php` — Mengarahkan array `$tests` ke driver `MySQLi` (`db_tmj_ac_test`, `DBPrefix => ''`, `charset => 'utf8mb4'`) agar 100% kompatibel dengan `ENUM` & Foreign Key MySQL.
2. `backend/env` *(pemulihan template)* — Memulihkan berkas template `backend/env` ke working tree Git jika terhapus saat developer menyalinnya ke `backend/.env`, supaya anggota tim lain tetap mendapat template aman (sementara `backend/.env` lokal tetap ter-ignore `.gitignore`).

### Berkas Baru yang Dibuat
1. **5 Migrasi (`backend/app/Database/Migrations/`):**
   - `2026-12-09-000001_CreateUsersTable.php`
   - `2026-12-09-000002_CreateUserTokensTable.php`
   - `2026-12-09-000003_CreateCategoriesTable.php`
   - `2026-12-09-000004_CreateProductsTable.php`
   - `2026-12-09-000005_CreateStoreSettingsTable.php`
2. **5 Model CI4 (`backend/app/Models/`):**
   - `UserModel.php` *(dengan `findSafeById(int $id)`, `sanitizeUser(array $user)`, `findByEmail(string $email)`, `$returnType = 'array'`, validasi `role` `in_list[customer,staff,owner]`)*
   - `UserTokenModel.php` *(`$returnType = 'array'`, `$useTimestamps = false` dengan `$createdField = 'created_at'` atau pengisian `created_at` eksplisit karena tidak ada kolom `updated_at`)*
   - `CategoryModel.php` *(`$returnType = 'array'`, `$useTimestamps = true`)*
   - `ProductModel.php` *(`$returnType = 'array'`, `$useTimestamps = true`, `$useSoftDeletes = true`, validasi `berat_gram > 0`, `harga >= 0`, `stok >= 0`)*
   - `StoreSettingModel.php` *(`$returnType = 'array'`, `$useTimestamps = false` / hanya `updated_at`, plus helper sederhana `getSettings()`)*
3. **1 Seeder (`backend/app/Database/Seeds/`):**
   - `InitialDataSeeder.php` *(pola Skip if Exists untuk 3 akun uji ter-hash, 4 kategori, 6 produk campuran protektif & non-tanaman, serta 1 baris `store_settings`)*
4. **1 Suite Tes Otomatis (`backend/tests/database/`):**
   - `CoreSchemaAndSeederTest.php`

### Area yang Dilarang Disentuh (*Scope OUT*)
- Seluruh folder `mobile/` dan `.agents/rules/DESIGN.md` *(Fase 2: `E1-S1b`)*.
- `backend/app/Controllers/Api/`, `backend/app/Filters/`, `backend/app/Config/Routes.php` *(Epik `E1-S2`+)*.
- Database lama `tunas_mekar_jaya` dan `tunas_mekar_jaya_test` di MySQL lokal.

---

## 4. Rencana Eksekusi *Bottom-Up* (Langkah Demi Langkah)

### Langkah 0 — Kesiapan Lingkungan & Template Git (`Pre-Execute`)
- Pastikan database kosong **`db_tmj_ac`** dan **`db_tmj_ac_test`** sudah dibuat di MySQL lokal (`CREATE DATABASE IF NOT EXISTS ...`) dan `backend/.env` terkonfigurasi ke `db_tmj_ac`.
- Pulihkan file template `backend/env` ke working tree jika status Git-nya `D backend/env`.

### Langkah 1 — Konfigurasi Grup Test MySQLi (`Database.php`)
- Perbarui `$tests` di [`backend/app/Config/Database.php`](backend/app/Config/Database.php) dari `SQLite3 :memory:` menjadi `MySQLi` mengarah ke `db_tmj_ac_test` (`127.0.0.1`, port `3306`, `DBPrefix => ''`, `utf8mb4`).
- Pastikan seluruh suite bawaan (`composer test` — `HealthTest`, `ExampleDatabaseTest`, `ExampleSessionTest`) tetap hijau di atas `db_tmj_ac_test`.

### Langkah 2 — Pembuatan 5 Migrasi Inti (`backend/app/Database/Migrations/`)
- Buat kelima kelas turunan `CodeIgniter\Database\Migration` secara berurutan sesuai spesifikasi Bagian 2.
- Validasi `Forge::addForeignKey($field, $table, $refField, 'CASCADE', 'CASCADE'|'RESTRICT')` sesuai signature aktual CI4.
- Jalankan `php spark migrate` pada `db_tmj_ac` dan uji `php spark migrate:rollback` lalu `php spark migrate` kembali untuk memastikan naik-turun bersih tanpa error Foreign Key.

### Langkah 3 — Pembuatan 5 Model CI4 Datar (`backend/app/Models/`)
- Implementasikan `UserModel`, `UserTokenModel`, `CategoryModel`, `ProductModel`, dan `StoreSettingModel` mewarisi `CodeIgniter\Model` dengan `$returnType = 'array'`.
- Pada `UserModel`:
  - `sanitizeUser(array $user): array` menghapus key `'password_hash'`.
  - `findSafeById(int $id): ?array` memanggil `$this->find($id)` lalu mengembalikan `sanitizeUser(...)` atau `null`.
  - `findByEmail(string $email): ?array` untuk kebutuhan autentikasi di `E1-S2`.
- Pada `ProductModel`: aktifkan `$useSoftDeletes = true` (`deleted_at`) serta aturan validasi `berat_gram` (`greater_than[0]`), `harga` (`greater_than_equal_to[0]`), dan `stok` (`greater_than_equal_to[0]`).

### Langkah 4 — Pembuatan Seeder Awal Anti-Duplikat (`InitialDataSeeder.php`)
- Implementasikan metode modular kecil yang mudah dibaca di `InitialDataSeeder`:
  1. `seedUsers()`: 3 akun uji (`owner@tunasmekarjaya.test`, `staff@tunasmekarjaya.test`, `rina@tunasmekarjaya.test`) dengan `password_hash(..., PASSWORD_DEFAULT)` — cek `email` sebelum insert (*Skip if Exists*).
  2. `seedCategories()`: 4 kategori (*Tanaman Hias Daun*, *Bunga Potong*, *Bibit Tanaman*, *Media Tanam & Pot*) — cek `slug` sebelum insert.
  3. `seedProducts()`: 6 produk contoh — 4 tanaman hidup bertanda `butuh_kemasan_protektif = 1` (mis. *Monstera Deliciosa*, *Calathea Orbifolia*, *Buket Mawar Merah Segar*, *Bibit Melati Putih*) dan 2 produk pelengkap bertanda `butuh_kemasan_protektif = 0` (mis. *Pot Terakota Polos 20 cm*, *Media Tanam Sekam Bakar 2 kg*), seluruhnya memiliki `berat_gram > 0` dan spesifikasi biologis — cek `slug` sebelum insert.
  4. `seedStoreSettings()`: 1 baris default `id = 1` (`Tunas Mekar Jaya`, nomor WhatsApp contoh, `biaya_kemasan_protektif = 5000`) — cek `id = 1` sebelum insert.

### Langkah 5 — Automated Tests (`PHPUnit`) & Verifikasi Akhir
- Tulis `backend/tests/database/CoreSchemaAndSeederTest.php` menggunakan `CIUnitTestCase` + `DatabaseTestTrait`:
  1. `testAllFiveCoreTablesExistWithExpectedColumns()`: Memastikan tabel `users`, `user_tokens`, `categories`, `products`, `store_settings` dan kolom kunci (`butuh_kemasan_protektif`, `deleted_at`, `role`) ada.
  2. `testSeederPopulatesBaselineAndIsIdempotent()`: Menjalankan `InitialDataSeeder` **2 kali berturut-turut** dan memverifikasi jumlah baris tetap sama (3 user, 4 kategori, 6 produk, 1 store_settings).
  3. `testSeederPasswordsAreHashedAndUserModelSanitizesOutput()`: Memastikan `password_hash` di DB bukan teks polos, valid terhadap `password_verify()`, serta `UserModel::findSafeById()` tidak mengembalikan key `password_hash`.
  4. `testUniqueConstraintsRejectDuplicatesAndForeignKeysEnforced()`: Memastikan duplikasi `users.email`, `user_tokens.token`, dan `products.slug` ditolak, serta penghapusan kategori yang masih punya produk ditolak (`ON DELETE RESTRICT`).
  5. `testProductModelSoftDeleteLeavesRowInDatabase()`: Memastikan `$productModel->delete($id)` menyembunyikan produk dari `find()` normal sambil mempertahankan baris di DB (`deleted_at` terisi).
- Jalankan `php -l` pada seluruh berkas PHP baru/ubah, jalankan `composer test` (`PHPUnit`), dan jalankan `php spark migrate` + `php spark db:seed InitialDataSeeder` pada `db_tmj_ac`.
