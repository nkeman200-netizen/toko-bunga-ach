---
epic_name: "E1-S2 Autentikasi Token DB, OTP Reset Sandi, & Pemisahan Mode Role"
created_at: "2026-12-09"
status: "IN_PROGRESS"
milestone: "Epik 1: Fondasi Aplikasi, Auth Token DB, & Kerangka Navigasi"
---

# EPIK: Autentikasi Token DB, OTP Reset Sandi, & Pemisahan Mode Role (E1-S2)

## 1. Latar Belakang & Nilai Bisnis
`E1-S2` merupakan fondasi keamanan dan personalisasi sesi pada **Tunas Mekar Jaya** yang memisahkan hak akses `Guest`, `Customer`, `Staff`, dan `Owner` secara otomatis (`FR-2`, `FR-3`, `FR-4`, `RULE-10`, `RULE-11`). Karena mencakup lapisan REST API + filter RBAC + pengiriman email OTP di sisi Backend (`CodeIgniter 4`) sekaligus 7+ layar autentikasi, persistensi token lokal, dan Mode Admin Adaptif di sisi Mobile (`Flutter`), `E1-S2` dipecah (*Split-Story*) menjadi 2 tiket atomik berurutan (`E1-S2a` dan `E1-S2b`) agar kontrak API dan filter server segera tersedia di `main` untuk memblokir dependensi Epik 2.

## 2. Konsensus Arsitektur & Invariant Inti
- **Backend (`E1-S2a` — Token DB, OTP Email SMTP, & Filter RBAC CI4):**
  - Autentikasi memakai token acak 64 hex (`bin2hex(random_bytes(32))`) pada tabel `user_tokens` dengan masa berlaku **30 hari**, diverifikasi lewat header `Authorization: Bearer <token>`.
  - Pemulihan kata sandi memakai tabel terpisah **`password_reset_otps`** (`email`, `otp_hash`, `expires_at` 10 menit, jeda kirim ulang 60 detik berdasarkan `created_at` terakhir) dan pengiriman kode OTP 6 digit nyata melalui bawaan `Services::email()` CI4 (konfigurasi SMTP di `.env`).
  - `POST /api/auth/register` menerima 3 field inti (`nama`, `email`, `password` minimal 8 karakter; `no_hp` opsional/nullable), selalu memaksa `role = 'customer'` dan `is_active = 1`.
  - Reset Kata Sandi menghapus seluruh token sesi milik user di `user_tokens`, sedangkan Ubah Kata Sandi menghapus seluruh token lain kecuali token perangkat pemanggil saat ini.
  - `AuthFilter` (`401` bila token kosong/invalid/kedaluwarsa/`is_active = 0`) dan `RoleFilter` (`403` bila role tidak berhak, mis. `Staff` mengakses rute `role:owner`) ditegakkan di `Routes.php`, dan **0 endpoint** boleh membocorkan `password_hash` maupun kode OTP mentah.
- **Mobile (`E1-S2b` — Flutter Auth Flows, Persistensi Token, & Mode Admin Adaptif):**
  - Token login disimpan di perangkat menggunakan **`shared_preferences`** dan divalidasi ulang via `GET /api/auth/me` oleh `AuthProvider` saat `SplashScreen` selesai, sehingga sesi bertahan lintas restart dan selalu mengikuti role/status aktif terbaru di server.
  - Mengarahkan otomatis `Guest`/`Customer` ke Etalase Pembeli (`MainShellScreen`), sementara `Staff` masuk ke Mode Admin (4 modul operasional, Penpot `09`) dan `Owner` masuk ke Mode Admin penuh (9 modul, Penpot `10`), serta mengembalikan pembeli pasca-login dari `GuestPromptView` ke fitur yang dituju (`FR-2`).
  - Menyelaraskan font `Plus Jakarta Sans` pada papan Auth & Mode Admin di Penpot (`02a`–`06b`, `08a`, `09`, `10`) secara bertahap sesuai keputusan Pilihan 3.

## 3. Master Checklist Pelaksanaan
- [x] **Fase 1 (`E1-S2a`):** Backend REST API Autentikasi Token DB (`user_tokens`), OTP Email SMTP (`password_reset_otps`), `AuthFilter`, `RoleFilter`, & PHPUnit Tests (Target Modul: `backend/app/Database/Migrations/`, `backend/app/Models/`, `backend/app/Filters/`, `backend/app/Controllers/Api/`, `backend/app/Config/`, `backend/tests/`) — Status: Selesai (Issue #5 — `nkeman200-netizen/toko-bunga-ach#5`)
- [ ] **Fase 2 (`E1-S2b`):** Mobile Flutter Auth Flows (`02`–`06`), `shared_preferences` + `AuthProvider`, Mode Admin Adaptif (`Staff`/`Owner`), Penyelarasan Font Penpot, & Widget/Golden Tests (Target Modul: `mobile/pubspec.yaml`, `mobile/lib/models/`, `mobile/lib/services/`, `mobile/lib/providers/`, `mobile/lib/screens/`, `mobile/test/`) — Status: Backlog

## 4. Log Perjalanan, Utang Teknis, & Keputusan Penting
- **2026-12-09:** `E1-S2` dipecah (*Split-Story*) menjadi `E1-S2a` (Backend Auth & RBAC CI4) dan `E1-S2b` (Mobile Auth Flows, `shared_preferences`, & Mode Admin Adaptif).
- **2026-12-09 (Handoff Prasyarat SMTP & Env untuk `E1-S2a`):** Pengiriman OTP nyata memakai konfigurasi `email.protocol = 'smtp'` (`SMTPHost`, `SMTPUser`, `SMTPPass`, `SMTPPort`, `SMTPCrypto`, `fromEmail`, `fromName`) di `backend/.env` lokal (jangan pernah commit kredensial SMTP asli ke Git; saat PHPUnit berjalan, pengirim email wajib di-*mock* agar tes otomatis tidak menembak server SMTP eksternal).
- **2026-12-09 (Utang Lintas Fase untuk `E1-S2b`):** Saat masuk `/prototype` untuk `E1-S2b`, lakukan penyelarasan font `Plus Jakarta Sans` pada papan `02a`–`06b`, `08a`, `09`, dan `10` di Penpot sesuai strategi bertahap per Epik.
- **2026-12-09 (Penutupan Fase 1 `E1-S2a`, Issue `#5`):** Tabel `password_reset_otps` (`UNIQUE(email)`), `AuthContext`, `BaseApiController` (amplop `{ success, message, data/errors }`), `Cors`, `AuthFilter` (`401`), `RoleFilter` (`403`), `OtpMailer` (`Services::email()`), dan `AuthController` (7 endpoint `/api/auth/*` + 2 rute cek RBAC `/api/admin/access-check/*`) selesai dan lulus PHPUnit (`19 tests, 126 assertions`) serta `php -l` (16 berkas). Untuk `E1-S2b`, Flutter tinggal mengonsumsi kontrak JSON di `docs/specs/issue-05-feat-backend-auth-token-rbac.md` dan menyiapkan SMTP asli di `backend/.env` saat demo manual reset sandi.
