# [TECH SPEC] [FEAT] Issue #7: Mobile Flutter Auth Flows, Persistensi Token, & Mode Admin Adaptif (`E1-S2b`)
- **Target GitHub Issue:** #7 (`https://github.com/nkeman200-netizen/toko-bunga-ach/issues/7`)
- **Branch Terkait:** `feature/issue-7-mobile-auth-admin-shell`
- **Traceability (`PRD.md`):** `[Covers: FR-2, FR-3, FR-4, RULE-10, RULE-11, RULE-15, DEC-6]`
- **Prasasti Epik:** `docs/epics/e1-s2-autentikasi-dan-mode-role.md` (Fase 2 penutup Epik `E1-S2`)
- **Arsip Permanen:** `docs/specs/issue-07-feat-mobile-auth-admin-shell.md`

---

## 1. Tujuan & Konsensus Arsitektur Terkunci
Menghubungkan aplikasi mobile Flutter (`mobile/`) ke REST API Autentikasi Backend CI4 (`Issue #5`, PR `#6`) dengan alur datar **`Screen -> AuthProvider -> ApiService -> UserModel`** (`academic tier`) berdasarkan konsensus `/design-review #7`:

1. **Konfigurasi API & Pengujian Offline (`ApiConfig` & `ApiService`):**
   - `ApiConfig.baseUrl` menggunakan `String.fromEnvironment('API_BASE_URL')` dengan fallback otomatis `http://10.0.2.2:8080` (Android) / `http://127.0.0.1:8080` (desktop/non-Android).
   - `ApiService` menerima `http.Client?` opsional agar seluruh tes `flutter_test` berjalan offline dengan `MockClient` (`package:http/testing.dart`).
   - Seluruh error HTTP (`>= 400`) memicu `ApiException(statusCode, message, fieldErrors)` dengan pemetaan `errors` map dari CI4 (`BaseApiController`).
2. **Persistensi Token & Sinkronisasi `SplashScreen`:**
   - Token disimpan di perangkat memakai `shared_preferences` (`auth_token`) dan divalidasi ulang lewat `GET /api/auth/me` oleh `AuthProvider.restoreSession()` (timeout singkat `5` detik saat startup).
   - `TunasMekarJayaApp` menerima parameter opsional `AuthProvider? authProvider` untuk kebutuhan pengujian.
   - `SplashScreen` menjalankan paralel `Timer(widget.duration)` (`1500 ms`, dibatalkan aman di `dispose()`) dan `restoreSession()`, lalu mengarahkan langsung ke `AdminHomeScreen` (jika `staff`/`owner`) atau `MainShellScreen` (jika `customer`/`Guest`) tanpa kedipan UI salah peran.
3. **Transisi Imperatif & Pemisahan Mode Role (`Navigator.pushAndRemoveUntil`):**
   - Login/Register `customer` ➔ `pushAndRemoveUntil` ke `MainShellScreen` (tab `Akun` aktif + 4 titik *empty state* ramah via `EmptyStateView`).
   - Login `staff` (`4` modul) / `owner` (`9` modul) ➔ `pushAndRemoveUntil` ke `AdminHomeScreen`.
   - `Logout` ➔ panggil `POST /api/auth/logout`, bersihkan token `shared_preferences`, reset `NavigationProvider` ke indeks `0`, lalu `pushAndRemoveUntil` ke `MainShellScreen` (`Guest`).
4. **Penyelarasan Penpot & Baseline *Golden Tests* (`390×844`):**
   - Memperbarui font teks UI nyata pada papan Auth & Mode Admin di Penpot (`02a`–`06b`, `08a`, `09`, `10`) menjadi **`Plus Jakarta Sans`** saat `/prototype` (bila sesi Penpot tersambung).
   - Menambahkan **4 Golden PNG baru (`390×844`)**: `login_screen.png`, `register_screen.png`, `admin_staff_screen.png`, `admin_owner_screen.png`, sambil menjaga 3 Golden `E1-S1b` tetap hijau.

---

## 🎨 Kontrak Antarmuka *(Input Wajib untuk `/prototype` & *Visual Contract Gate*)*

### 1. Daftar Field Data yang Sah Tampil
- **`LoginScreen` (`02a`–`02c`):** `Email`, `Kata Sandi` *(maks. 2 input)*.
- **`RegisterScreen` (`03a`–`03b`):** `Nama Lengkap`, `Email`, `Kata Sandi` *(minimal 8 karakter, maks. 3 input sesuai `03a`; `no_hp` ditunda ke `E1-S3`)*.
- **`ForgotPasswordScreen` (`04`):** `Email`.
- **`ResetPasswordScreen` (`05a`–`05b`):** `Email` *(pra-isi dari langkah sebelumnya / dapat diedit)*, `Kode OTP (6 Digit)` *(numerik 6 digit)*, `Kata Sandi Baru` *(minimal 8 karakter)*.
- **`ChangePasswordScreen` (`06a`–`06b`):** `Kata Sandi Saat Ini`, `Kata Sandi Baru` *(minimal 8 karakter)*.
- **`MainShellScreen` Mode `Customer` (`08a` & tab `Akun`):** Banner/info akun (`nama`, `email`, inisial avatar), pintasan placeholder `Edit Profil`, `Buku Alamat`, & `Bantuan` *(menampilkan pesan informasi tahap berikutnya)*, serta *empty state* ramah pada tab `Favorit`, tab `Pesanan`, layar `Keranjang`, dan layar `Notifikasi`.
- **`AdminHomeScreen` (`09` `Staff` & `10` `Owner`):**
  - Header profil: badge peran (`Staff Operasional` / `Pemilik Toko`), inisial avatar 2 huruf, `nama`, `email`.
  - Bagian **Operasional Harian (4 Modul — tampil untuk `Staff` & `Owner`):** `Dashboard`, `Katalog & Stok`, `Pesanan Masuk`, `Ulasan Pembeli`.
  - Bagian **Manajemen Pemilik (5 Modul — EKSKLUSIF `Owner`):** `Persetujuan Batal & Refund`, `Voucher Diskon`, `Akun Karyawan`, `Pengaturan Toko`, `Laporan Penjualan`.
  - Bagian **Keamanan Akun:** `Ubah Kata Sandi`, `Keluar`.

### 2. Daftar Tombol Aksi & Handler / Endpoint Tujuan
| Layar | Tombol Aksi | Handler / Endpoint Tujuan |
| :--- | :--- | :--- |
| `GuestPromptView` / `GuestPromptScreen` | `Masuk`, `Daftar Akun` | `Navigator.push` ke `LoginScreen` / `RegisterScreen` |
| `LoginScreen` | `Masuk`, `Lupa Kata Sandi?`, `Daftar Sekarang` | `AuthProvider.login()` (`POST /api/auth/login`) ➔ `pushAndRemoveUntil`; push `ForgotPasswordScreen` / `RegisterScreen` |
| `RegisterScreen` | `Daftar`, `Masuk` | `AuthProvider.register()` (`POST /api/auth/register`) ➔ `pushAndRemoveUntil`; `LoginScreen` |
| `ForgotPasswordScreen` | `Kirim Kode OTP`, `Sudah punya kode OTP?` | `AuthProvider.forgotPassword()` (`POST /api/auth/forgot-password`) ➔ push `ResetPasswordScreen` |
| `ResetPasswordScreen` | `Kirim Ulang Kode`, `Simpan Kata Sandi Baru` | `AuthProvider.forgotPassword()` (cooldown `60` dtk); `AuthProvider.resetPassword()` (`POST /api/auth/reset-password`) ➔ kembali ke `LoginScreen` + `SnackBar` sukses |
| `ChangePasswordScreen` | `Simpan Kata Sandi` | `AuthProvider.changePassword()` (`POST /api/auth/change-password`) ➔ `Navigator.pop()` + `SnackBar` sukses |
| `MainShellScreen` (`Akun` `Customer`) & `AdminHomeScreen` | `Ubah Kata Sandi`, `Keluar`, kartu modul | Push `ChangePasswordScreen`; `AuthProvider.logout()` (`POST /api/auth/logout` ➔ reset tab `0` ➔ `pushAndRemoveUntil` `MainShellScreen` Guest); ketuk modul Epik 2–3 tampilkan `SnackBar` info tahap pengembangan |

### 3. Spesifikasi 5 State Wajib (`DESIGN.md`)
- **Default:** Palet *Editorial Botani Halus* (`canvasPrimary #FFFFFF`, CTA `#000000`, fokus/aksen `#067647`, radius `10/12`, `PlusJakartaSans`), tombol toggle lihat/sembunyi sandi minimal `48×48 dp`.
- **Loading:** Saat request `/api/auth/*` berjalan, tombol submit utama menampilkan spinner kecil & berstatus nonaktif (`onPressed: null`) untuk mencegah klik ganda.
- **Empty:** Tab `Favorit`, tab `Pesanan`, layar `Keranjang`, dan layar `Notifikasi` milik `Customer` login memakai `EmptyStateView` (ikon lingkaran `#F5F8F5`, judul jelas, subjudul ramah, dan tombol `Jelajahi Beranda`).
- **Error:** Validasi lokal & error `422` (`fieldErrors`) tampil persis di bawah field (`errorText` merah `#B42318`); error umum (`401`/`429`/jaringan offline) tampil di banner error merah atas form; error `401` pada sesi aktif otomatis menghapus token lokal.
- **Focus / Disabled:** Input aktif menyorot border `#067647` (`1.5px`); tombol `Kirim Ulang Kode` di `ResetPasswordScreen` nonaktif selama hitung mundur `60` detik (`Kirim ulang dalam 00:XX`).

### 4. *Visual Scope Lock*
- **Dilarang ditambah sepihak:** Tombol login Google/SSO, opsi `Dark Mode`, form input `no_hp` di Register (`03a`), badge promo/emoji AI-Slop, atau isi halaman penuh modul Epik 2–3 (*Katalog CRUD, Voucher, Laporan Penjualan*) di dalam `AdminHomeScreen`.

### 5. Prototype Manifest (`✅ VISUAL CONTRACT: PASS`)
- **File Penpot:** `toko bunga` (Pages: `v2 — Customer App` & `v2 — Mode Admin`).
- **Daftar Papan Terverifikasi (`14` papan):** `02a`, `02b`, `02c`, `03a`, `03b`, `04`, `05a`, `05b`, `06a`, `06b`, `08a`, `08d`, `09`, `10`.
- **Play Flows & Cakupan Wiring:** `1. Customer App (Full Flow)`, `2. Shortcut: Keranjang, Checkout & Snap`, `Mode Admin (Staff vs Owner)` (`83` interaksi terpasang, `0` dead-end dalam page yang sama, `Ikon Keranjang` pada `08d` menuju `B3-01a`).
- **Penyesuaian Visual Terakhir:** Seluruh `192` teks UI nyata memakai `Plus Jakarta Sans`, pesan error `06b` diselaraskan ke `"Kata sandi saat ini tidak cocok."`, dan jarak tautan ajakan (`"Belum punya akun? Daftar Sekarang"` & `"Sudah punya akun? Masuk"`) dirapatkan ke `4–6 px` mengikuti revisi manual di kanvas.
- **Pengecualian Non-Kontrak (`[PROTOTYPE-ONLY]`):** `26` kotak simulasi demo (`[PROTOTYPE-ONLY] Simulasi Flow Demo`) di Penpot dilarang diimplementasikan ke Flutter.

---

## 2. Kontrak JSON Backend (`Issue #5`) <-> Model Flutter
- **Respons Sukses Login / Register (`200` / `201`):**
  `{ "success": true, "message": "...", "data": { "token": "...", "expires_at": "...", "user": { "id": 1, "nama": "...", "email": "...", "no_hp": null, "role": "customer|staff|owner", "is_active": 1 } } }`
- **Respons Sukses `/api/auth/me` (`200`):**
  `{ "success": true, "message": "...", "data": { "user": { ... } } }`
- **Respons Error (`401` / `403` / `422` / `429`):**
  `{ "success": false, "message": "...", "errors": { "email": "..." } }`

---

## 3. Peta Berkas Terdampak (*Blast Radius*) & Urutan *Bottom-Up*

### A. Berkas Eksisting yang Dimodifikasi
1. `mobile/pubspec.yaml` — Tambahkan `shared_preferences` pada `dependencies`.
2. `mobile/lib/main.dart` — Terima `AuthProvider? authProvider` opsional, gunakan `MultiProvider` (`NavigationProvider` + `AuthProvider`).
3. `mobile/lib/screens/splash_screen.dart` — Jalankan paralel `Timer(widget.duration)` + `AuthProvider.restoreSession()`, arahkan ke `AdminHomeScreen` bila admin atau `MainShellScreen` bila `Customer`/`Guest`.
4. `mobile/lib/screens/main_shell_screen.dart` — Dengarkan `AuthProvider`: `Guest` tampilkan `GuestPromptView` (tombol masuk/daftar mendorong `LoginScreen`/`RegisterScreen`); `Customer` tampilkan `EmptyStateView` pada `Favorit`/`Pesanan` + tab `Akun` terautentikasi + rute push `Keranjang`/`Notifikasi` ramah.
5. `mobile/lib/screens/guest_prompt_screen.dart` — Dengarkan `AuthProvider`: bila masih `Guest`, arahkan tombol `Masuk`/`Daftar Akun` ke `LoginScreen`/`RegisterScreen`; bila sudah `Customer`, tampilkan `EmptyStateView` ramah.
6. `mobile/test/widget_test.dart` & `mobile/test/shell_navigation_test.dart` — Bungkus `wrapWithApp` dengan `MultiProvider` (`NavigationProvider` + `AuthProvider`), perbarui ekspektasi tombol `Masuk` ke `LoginScreen`, serta verifikasi 3 Golden `E1-S1b` tetap hijau.
7. Penpot (`toko bunga` ➔ `v2 — Customer App` & `v2 — Mode Admin`) — Perbarui font teks UI nyata papan `02a`–`06b`, `08a`, `09`, `10` menjadi `Plus Jakarta Sans` saat `/prototype` (bila terhubung).

### B. Berkas Baru yang Dibuat (Urutan Implementasi *Bottom-Up*)
1. **Lapisan Konfigurasi, Model, Service, & Provider:**
   - `mobile/lib/core/config/api_config.dart`
   - `mobile/lib/models/user_model.dart`
   - `mobile/lib/services/api_service.dart` *(termasuk `ApiException`)*
   - `mobile/lib/providers/auth_provider.dart`
2. **Lapisan Widget & Layar Autentikasi:**
   - `mobile/lib/widgets/empty_state_view.dart`
   - `mobile/lib/widgets/auth_error_banner.dart` *(komponen kecil banner error merah agar tidak duplikat di 5 layar form)*
   - `mobile/lib/screens/login_screen.dart`
   - `mobile/lib/screens/register_screen.dart`
   - `mobile/lib/screens/forgot_password_screen.dart`
   - `mobile/lib/screens/reset_password_screen.dart`
   - `mobile/lib/screens/change_password_screen.dart`
   - `mobile/lib/screens/admin_home_screen.dart`
3. **Lapisan Pengujian (`flutter_test` & Golden Tests `390×844`):**
   - `mobile/test/auth_provider_test.dart`
   - `mobile/test/auth_screens_test.dart`
   - `mobile/test/admin_home_test.dart`
   - `mobile/test/goldens/login_screen.png`, `register_screen.png`, `admin_staff_screen.png`, `admin_owner_screen.png`

---

## 4. Sisi Gelap & Biaya Laten (*Trade-Offs*)
- **Dependensi `shared_preferences`:** Ringan dan aman di `flutter_test` Windows (`setMockInitialValues`), namun token tersimpan di sandbox teks biasa (bukan enkripsi Keystore) — dimitigasi dengan validasi aktif ke server `GET /api/auth/me` setiap startup.
- **Konfigurasi `--dart-define=API_BASE_URL`:** Mencegah konflik IP lokal di Git antar anggota tim, tetapi saat demo di HP fisik Android pengembang wajib menambahkan `--dart-define=API_BASE_URL=http://<IP-Laptop>:8080` dan menjalankan `php spark serve --host 0.0.0.0 --port 8080`.
- **Imperatif `pushAndRemoveUntil` tanpa Redirect:** Kode navigasi sangat lurus dan bebas bug tumpukan layar, namun `Customer` yang login dari layar `Keranjang` kembali ke `Beranda` terlebih dahulu setelah masuk.

---

## 5. 🎓 Pedagogy Plan Review (3-Sumbu CS50): 🟢 SIAP LANJUT
- **`[praise]` 🎉 Alur Lurus & Konsisten:** Lapisan `Screen -> AuthProvider -> ApiService -> UserModel` tetap datar tanpa `Repository`/`UseCase` berlapis, dan ekstraksi `EmptyStateView` + `AuthErrorBanner` menjaga kode 6 layar baru bebas *copy-paste* tata letak.
- **Sumbu 1 — *Correctness*:** Menjamin `Staff` tidak pernah melihat 5 menu eksklusif `Owner`, `Timer` di `SplashScreen` & `ResetPasswordScreen` dibatalkan di `dispose()`, `mounted` dicek setelah setiap `await`, dan token dibersihkan pada `401`/Logout.
- **Sumbu 2 — *Design & Simplicity*:** Mempertahankan `GuestPromptView` untuk `E1-S1b` agar 3 Golden lama tetap bersih, dan memisahkan `EmptyStateView` baru untuk `Customer`.
- **Sumbu 3 — *Style & Readability*:** Setiap file layar & metode `AuthProvider` terstruktur jelas ($\le 40$ baris per fungsi bantu) sehingga mudah dijelaskan mahasiswa dalam $\le 2$ menit; pastikan saat menulis tes untuk `TunasMekarJayaApp` di `widget_test.dart`, `SharedPreferences.setMockInitialValues({})` dipanggil lebih dulu agar tes tidak tergantung plugin platform asli.
