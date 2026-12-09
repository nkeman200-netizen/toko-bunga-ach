# [TECH SPEC] [FEAT] Issue #5: Backend REST API Autentikasi Token DB, OTP Email SMTP, AuthFilter, & RoleFilter (`E1-S2a`)
- **Target GitHub Issue:** #5 (`https://github.com/nkeman200-netizen/toko-bunga-ach/issues/5`)
- **Branch Terkait:** `feature/issue-5-backend-auth-token-rbac`
- **Traceability (`PRD.md`):** `[Covers: FR-2, FR-3, FR-4, RULE-10, RULE-11]`
- **Prasasti Epik:** `docs/epics/e1-s2-autentikasi-dan-mode-role.md` (Fase 1 dari 2)
- **Arsip Permanen:** `docs/specs/issue-05-feat-backend-auth-token-rbac.md`

---

## 1. Tujuan & Konsensus Arsitektur Terkunci
Membangun lapisan autentikasi, pemulihan kata sandi berbasis OTP email nyata, dan otorisasi peran (`customer`, `staff`, `owner`) pada Backend CodeIgniter 4 secara datar dan linear (`academic tier`) berdasarkan konsensus `/design-review #5`:

1. **Distribusi Sesi Antar-Filter (`AuthContext`):** `AuthFilter` memverifikasi header `Authorization: Bearer <token>`, memanggil **`AuthContext::clear()`** pada baris pertama `before()`, memvalidasi token di `user_tokens` + status `users.is_active == 1`, lalu menyimpan user aman & token aktif ke `AuthContext` agar `RoleFilter` dan `AuthController` cukup membaca dari memori tanpa query ganda maupun risiko header spoofing.
2. **Amplop JSON Tunggal (`BaseApiController`) & `Cors`:** Seluruh endpoint API mewarisi `BaseApiController` dan menggunakan amplop seragam `{ "success": bool, "message": string, "data"?: ..., "errors"?: ... }`; filter `cors` diaktifkan pada `api/*` di `Filters.php` & `Cors.php`.
3. **Tabel OTP Terpisah (`password_reset_otps`) & `OtpMailer`:** Menggunakan `UNIQUE(email)` (*1 baris OTP aktif per email*), jeda kirim ulang **60 detik**, kedaluwarsa **10 menit**, pesan netral `200` bila email belum terdaftar (anti-enumerasi), serta `OtpMailer` tipis berbasis `Services::email()` yang di-stub melalui `Services::injectMock('email', ...)` di PHPUnit.

---

## 2. Verifikasi Skema MySQL Aktual & Tabel Baru
### A. Tabel Eksisting (Diverifikasi via MCP MySQL pada `db_tmj_ac`)
- **`users`**: `id` (`int unsigned PK AI`), `nama` (`varchar(100)`), `email` (`varchar(120) UNI`), `no_hp` (`varchar(20) NULL`), `password_hash` (`varchar(255)`), `role` (`enum('customer','staff','owner') DEFAULT 'customer'`), `is_active` (`tinyint(1) DEFAULT 1`), `created_at` (`datetime NULL`), `updated_at` (`datetime NULL`).
- **`user_tokens`**: `id` (`int unsigned PK AI`), `user_id` (`int unsigned FK -> users.id ON DELETE CASCADE`), `token` (`varchar(64) UNI`), `expires_at` (`datetime NULL`), `created_at` (`datetime NULL`).

### B. Tabel Baru (`2026-12-09-000006_CreatePasswordResetOtpsTable.php`)
- **`password_reset_otps`**:
  - `id` (`INT(11) UNSIGNED PK AI`)
  - `email` (`VARCHAR(120) NOT NULL UNIQUE`) — *1 OTP aktif per email; timpa baris lama saat kirim ulang*
  - `otp_hash` (`VARCHAR(255) NOT NULL`) — *di-hash dengan `password_hash()`, dilarang simpan OTP plaintext*
  - `expires_at` (`DATETIME NOT NULL`) — *`+10 menit` sejak diterbitkan*
  - `created_at` (`DATETIME NOT NULL`) — *dasar perhitungan cooldown 60 detik*

---

## 3. Kontrak REST API & Matriks Validasi/Role

Seluruh token login dibuat dengan `bin2hex(random_bytes(32))` (`64` karakter hex) dan berlaku **30 hari** (`+30 days`). Seluruh respons JSON wajib melewati `UserModel::sanitizeUser()` agar `password_hash` dan kode OTP mentah tidak pernah keluar.

### 3.1 `POST /api/auth/register` *(Publik)*
- **Validasi:** `nama` (`required|min_length[2]|max_length[100]`), `email` (`required|valid_email|max_length[120]|is_unique[users.email]`), `password` (`required|min_length[8]|max_length[72]`), `no_hp` (`permit_empty|max_length[20]`).
- **Aturan Anti-Spoofing:** Server memaksa `role = 'customer'` dan `is_active = 1` (mengabaikan nilai `role`/`is_active` dari payload).
- **Request:** `{ "nama": "Sari Kusuma", "email": "sari@contoh.id", "password": "password123" }`
- **Response `201`:**
  ```json
  {
    "success": true,
    "message": "Pendaftaran berhasil.",
    "data": {
      "token": "<64-hex-token>",
      "expires_at": "2027-01-08 23:00:00",
      "user": { "id": 4, "nama": "Sari Kusuma", "email": "sari@contoh.id", "no_hp": null, "role": "customer", "is_active": 1 }
    }
  }
  ```
- **Response `422`:**
  ```json
  {
    "success": false,
    "message": "Periksa kembali data pendaftaran yang kamu isi.",
    "errors": { "email": "Email sudah terdaftar." }
  }
  ```

### 3.2 `POST /api/auth/login` *(Publik)*
- **Validasi:** `email` (`required|valid_email`), `password` (`required|string`).
- **Aturan Keamanan:** Jika email tidak ditemukan atau `password_verify` gagal ➔ `401` (`"Email atau kata sandi tidak sesuai."`). Jika `is_active != 1` ➔ `403` (`"Akun Anda sedang dinonaktifkan. Hubungi pemilik toko."`).
- **Request:** `{ "email": "owner@tunasmekarjaya.test", "password": "password123" }`
- **Response `200`:** `{ "success": true, "message": "Berhasil masuk.", "data": { "token": "<64-hex-token>", "expires_at": "...", "user": { "id": 1, "nama": "...", "email": "...", "role": "owner", "is_active": 1 } } }`
- **Response `401`:** `{ "success": false, "message": "Email atau kata sandi tidak sesuai.", "errors": {} }`

### 3.3 `GET /api/auth/me` *(Filter: `auth`)*
- **Response `200`:** `{ "success": true, "message": "Data pengguna aktif.", "data": { "user": { ... } } }`
- **Response `401`:** `{ "success": false, "message": "Sesi tidak valid atau telah berakhir. Silakan masuk kembali.", "errors": {} }`

### 3.4 `POST /api/auth/logout` *(Filter: `auth`)*
- **Perilaku:** Menghapus baris `token` pemanggil saat ini dari `user_tokens`.
- **Response `200`:** `{ "success": true, "message": "Berhasil keluar dari sesi.", "data": null }`

### 3.5 `POST /api/auth/forgot-password` *(Publik)*
- **Validasi:** `email` (`required|valid_email`).
- **Perilaku:** Jika email tidak ada di `users` atau `is_active != 1` ➔ langsung kembalikan `200` pesan netral (tanpa kirim email / simpan OTP). Jika ada, cek baris di `password_reset_otps`: bila `created_at` `< 60 detik` lalu ➔ `429` (`"Tunggu sebentar sebelum mengirim ulang kode OTP."`). Jika lolos, generate 6 digit (`random_int(0, 999999)` zero-padded), simpan hash OTP + `expires_at` (`+10 menit`), kirim via `OtpMailer`, dan kembalikan `200`.
- **Response `200`:** `{ "success": true, "message": "Jika email terdaftar, kode OTP 6 digit telah dikirim.", "data": null }`

### 3.6 `POST /api/auth/reset-password` *(Publik)*
- **Validasi:** `email` (`required|valid_email`), `otp` (`required|exact_length[6]|numeric`), `password` (`required|min_length[8]|max_length[72]`).
- **Perilaku:** Cek OTP di `password_reset_otps` untuk `email`; bila tidak ada, kedaluwarsa (`expires_at < now`), atau `password_verify($otp, $row['otp_hash'])` gagal ➔ `422` (`"Kode OTP tidak valid atau sudah kedaluwarsa."`). Jika cocok: update `users.password_hash`, hapus baris OTP, dan hapus **seluruh** baris `user_tokens` milik `user_id` tersebut.
- **Response `200`:** `{ "success": true, "message": "Kata sandi berhasil diatur ulang. Silakan masuk kembali.", "data": null }`

### 3.7 `POST /api/auth/change-password` *(Filter: `auth`)*
- **Validasi:** `current_password` (`required|string`), `new_password` (`required|min_length[8]|max_length[72]`).
- **Perilaku:** Verifikasi `current_password` dengan `password_hash` user aktif (`422` jika salah). Update `password_hash`, lalu hapus **seluruh token lain** di `user_tokens` milik `user_id` kecuali token pemanggil saat ini (`token != AuthContext::token()`).
- **Response `200`:** `{ "success": true, "message": "Kata sandi diperbarui. Sesi di perangkat lain telah dikeluarkan.", "data": null }`

### 3.8 Rute Verifikasi RBAC Awal (`RULE-11`)
- **`GET /api/admin/access-check/operational`** *(Filter: `auth`, `role:staff,owner`)* $\rightarrow$ `200` untuk `staff` & `owner`; `403` untuk `customer`; `401` untuk `Guest`.
- **`GET /api/admin/access-check/owner`** *(Filter: `auth`, `role:owner`)* $\rightarrow$ `200` untuk `owner`; `403` untuk `staff` & `customer`; `401` untuk `Guest`.

---

## 4. Peta Berkas Terdampak (*Blast Radius*) & Urutan *Bottom-Up*

### A. Berkas Eksisting yang Dimodifikasi
1. `backend/app/Models/UserTokenModel.php` — Tambah helper bersih: `findActiveToken(string $token)`, `deleteByToken(string $token)`, `deleteAllForUser(int $userId)`, `deleteOtherTokensForUser(int $userId, string $currentToken)`.
2. `backend/app/Config/Cors.php` — Isi konfigurasi `$default` (`allowedOrigins: ['*']`, `allowedHeaders: ['Content-Type', 'Authorization']`, `allowedMethods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS']`).
3. `backend/app/Config/Filters.php` — Daftarkan alias `'auth' => AuthFilter::class`, `'role' => RoleFilter::class`, dan aktifkan `'cors' => ['before' => ['api/*']]`.
4. `backend/app/Config/Routes.php` — Daftarkan grup `/api/auth/*` dan `/api/admin/access-check/*` beserta filter `'auth'` & `'role:...'`.
5. `backend/env` — Tambahkan komentar contoh variabel `email.*` SMTP (tanpa kredensial asli).

### B. Berkas Baru yang Dibuat (Urutan Implementasi *Bottom-Up*)
1. **Lapisan Database & Model:**
   - `backend/app/Database/Migrations/2026-12-09-000006_CreatePasswordResetOtpsTable.php`
   - `backend/app/Models/PasswordResetOtpModel.php`
2. **Lapisan Context, Library Tipis, & Filter:**
   - `backend/app/Libraries/AuthContext.php`
   - `backend/app/Libraries/OtpMailer.php`
   - `backend/app/Filters/AuthFilter.php`
   - `backend/app/Filters/RoleFilter.php`
3. **Lapisan Controller API:**
   - `backend/app/Controllers/Api/BaseApiController.php`
   - `backend/app/Controllers/Api/AuthController.php`
   - `backend/app/Controllers/Api/AdminAccessCheckController.php`
4. **Lapisan Pengujian (`PHPUnit`):**
   - `backend/tests/_support/MockEmail.php` *(stub `CodeIgniter\Email\Email` ringan untuk `Services::injectMock`)*
   - `backend/tests/feature/AuthApiTest.php`
   - `backend/tests/feature/RoleFilterTest.php`

---

## 5. Sisi Gelap & Biaya Laten (*Trade-Offs*)
- **`AuthContext` Statis di Memori:** Memangkas query DB menjadi 1× per request, namun mengharuskan pembersihan `AuthContext::clear()` di awal `AuthFilter::before()` serta `tearDown()` tes agar state tes berantai tidak saling bocor.
- **`password_reset_otps` `UNIQUE(email)`:** Menjaga tabel tetap ringkas dan mencegah OTP lama terpakai setelah OTP baru terbit, dengan konsekuensi hanya 1 jejak permintaan OTP terakhir per email yang tersimpan.
- **Ketergantungan Layanan SMTP Eksternal:** Pada lingkungan lokal/demo nyata, `forgot-password` bergantung pada konfigurasi SMTP di `backend/.env`; jika SMTP tidak diisi atau jaringan memblokir port SMTP, pengiriman email nyata gagal (diatasi dengan `MockEmail` di PHPUnit dan pencatatan error server yang rapi tanpa membocorkan status email ke pemanggil).

---

## 6. 🎓 Pedagogy Plan Review (3-Sumbu CS50): 🟢 SIAP LANJUT
- **`[praise]` 🎉 Struktur Datar & Konsisten dengan `E1-S1a`:** Seluruh alur berjalan linear `Routes -> AuthFilter/RoleFilter -> Controller -> Model` tanpa `Interface`/`Trait`/`Factory` berlapis dan memakai kembali `UserModel::sanitizeUser()`.
- **Sumbu 1 — *Correctness*:** Menangani input kosong/`422`, akun nonaktif `403`, token kedaluwarsa/`401`, anti-spoofing `role = 'customer'`, anti-enumerasi `forgot-password`, dan pembersihan token saat reset/ubah sandi.
- **Sumbu 2 — *Design & Simplicity*:** `BaseApiController` dan `AuthContext` menghilangkan duplikasi format JSON dan query DB berulang dengan abstraksi minimal (1 lapis saja).
- **Sumbu 3 — *Style & Readability*:** Tiap endpoint di `AuthController` pendek ($\le 40$ baris per metode dengan helper kecil & konstanta `TOKEN_TTL_DAYS = 30`, `OTP_TTL_MINUTES = 10`, `OTP_COOLDOWN_SECONDS = 60`), sehingga mudah dijelaskan dalam $\le 2$ menit.
