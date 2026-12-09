# [TECH SPEC] [FEAT] Issue #3: Penyelarasan Token Penpot, Splash Screen, & Shell Navigasi 4 Tab Flutter (E1-S1b)
- **Target GitHub Issue:** [#3](https://github.com/nkeman200-netizen/toko-bunga-ach/issues/3)
- **Branch Terkait:** `feature/issue-3-splash-shell-4-tab-penpot`
- **Traceability (`PRD.md`):** `[Covers: FR-1, RULE-1, RULE-10, RULE-15, DEC-9, DEC-10]`
- **Arsip Permanen:** `docs/specs/issue-03-feat-splash-shell-4-tab-penpot.md`
- **Prasasti Epik Terkait:** `docs/epics/e1-s1-fondasi-aplikasi.md` *(Fase 2 penutup dari 2)*

---

## 1. Ringkasan Konsensus Arsitektur & Konteks Audit
Berdasarkan sesi `/design-review #3`, empat keputusan arsitektur & desain visual berikut telah disahkan:
1. **Shell Navigasi & Reusability:** `MainShellScreen` memakai **`IndexedStack`** (4 tab: `Beranda | Favorit | Pesanan | Akun` yang dikelola `NavigationProvider` `ChangeNotifier`) agar posisi gulir `Beranda` tidak ter-reset saat pindah tab, serta **1 widget reusable `GuestPromptView`** untuk seluruh 5 titik privat (`Favorit`, `Pesanan`, `Akun`, serta halaman push `Keranjang` & `Notifikasi`).
2. **Keamanan Timer `SplashScreen`:** Menggunakan `Timer` (`dart:async`) dengan `_timer?.cancel()` pada `dispose()`, pengecekan `if (!mounted) return;` sebelum `Navigator.pushReplacement`, serta parameter konstruktor opsional (`duration` default `1500 ms`, `autoNavigate` default `true`) agar 100% bebas error `Timer still pending` pada `flutter_test` & Golden Tests.
3. **Arah Visual *Editorial Botani Halus* (`[DDR-2026-12-09]`):**
   - `brandPrimary: #000000` (CTA utama & indikator tab aktif — efek galeri agar warna hijau daun di foto produk menjadi bintang utama & harmonis dengan `logo_tunas_mekar_jaya.png`).
   - `brandSecondary: #067647` (hijau botani gelap — menggantikan biru korporat `#19499F` pada Penpot untuk tautan sekunder, fokus aksi, & identitas botani di layar tanpa foto).
   - Netral Penpot: `canvasPrimary: #FFFFFF`, `surfaceSoft: #F5F8F5`, `surfaceWarmPaper: #FAFAF8`, `borderSubtle: #E5E5E5`, `inkPrimary: #20242A`, `inkMuted: #666666`, `stateSuccess: #067647`, `stateWarning: #B54708`, `stateDanger: #B42318`.
   - Tipografi mempertahankan 4 file `.ttf` statis **`PlusJakartaSans`** (`mobile/assets/fonts/`) agar karakter visual tetap hangat/butik dan *Golden Tests* bebas *font-rendering drift*.
4. **Viewport & Golden Tests:** Standar viewport uji **`390×844`** (lebih ketat `12 px` dari papan Penpot `402×874` untuk menangkap *overflow* teks sejak dini), menggantikan `BootstrapPlaceholderScreen` & `bootstrap_light_theme.png` dengan **3 Golden produksi** (`splash_screen.png`, `beranda_guest.png`, `guest_prompt.png`).

### Sisi Gelap & Biaya Teknis yang Diterima
- **Selisih Nama Font & Warna Aksen dengan Penpot Lama:** Karena `brandSecondary` direvisi dari biru `#19499F` menjadi hijau botani `#067647` dan font tetap `PlusJakartaSans`, tim wajib mencatat entri `[DDR-2026-12-09]` di `.agents/rules/DESIGN.md` serta menyelaraskan token Penpot saat `/prototype` agar tidak ada dua versi kebenaran.
- **Disiplin Ruang Horizontal di `390 dp`:** Huruf `PlusJakartaSans` sedikit lebih lebar dibanding `Inter`; kartu preview, label tab bawah, dan tombol di `390×844` wajib memakai `maxLines` + `TextOverflow.ellipsis` dan `SingleChildScrollView`/`ListView` agar nol `RenderFlex overflow`.

---

## 🎨 Kontrak Antarmuka (Input Wajib untuk `/prototype` & *Visual Contract Gate*)

### 1. Daftar Field Data yang Sah Tampil
- **`SplashScreen` (`01 — Splash`):**
  - Gambar logo resmi `assets/images/logo_tunas_mekar_jaya.png`
  - Judul toko: `"Tunas Mekar Jaya"`
  - Subjudul resmi: `"Katalog & Pemesanan Tanaman Hias Praktis, Segar, dan Terpercaya"`
- **`MainShellScreen` (`07a`):**
  - App Bar kiri: Judul dinamis sesuai tab aktif (`"Beranda"`, `"Favorit"`, `"Pesanan"`, `"Akun"`)
  - App Bar kanan: Ikon **Keranjang** (`Icons.shopping_cart_outlined`, tooltip `"Keranjang"`) dan ikon **Notifikasi** (`Icons.notifications_none_outlined`, tooltip `"Notifikasi"`)
  - Navigasi bawah (4 tab): `Beranda`, `Favorit`, `Pesanan`, `Akun`
- **`BerandaGuestScreen` (`07a` & `07b`):**
  - Banner offline kondisional (`isOffline == true`): teks `"Tidak ada koneksi internet"` + tombol `"Coba Lagi"`
  - Kolom pencarian (read-only/tappable preview): placeholder `"Cari tanaman hias, pot, atau media tanam..."`
  - Judul seksi: `"Katalog Pilihan"`
  - 2 Kartu preview statis (menunggu API `E2-S3`):
    1. `"Monstera Deliciosa"` | meta `"Pot 20 cm • Media sekam"` | harga `"Rp 145.000"` (`AppTheme.tabular`)
    2. `"Pot Terakota Polos"` | meta `"Diameter 20 cm • Stok 12"` | harga `"Rp 35.000"` (`AppTheme.tabular`)
- **`GuestPromptView` (`07c`–`07g` — dipakai di tab `Favorit`, `Pesanan`, `Akun`, serta halaman push `Keranjang` & `Notifikasi`):**
  - Ikon lingkaran lembut (`surfaceSoft` `#F5F8F5` + ikon `#067647`)
  - Judul & deskripsi spesifik per konteks:
    - **Favorit (`07c`):** `"Simpan Tanaman Favoritmu"` — `"Masuk untuk menyimpan daftar tanaman incaranmu di sini."`
    - **Pesanan (`07d`):** `"Pantau Pesananmu di Sini"` — `"Masuk untuk melihat status pembayaran, pengiriman, dan riwayat belanja."`
    - **Akun (`07e`):** `"Masuk ke Tunas Mekar Jaya"` — `"Masuk atau buat akun untuk mulai memesan tanaman hias."`
    - **Keranjang (`07f`):** `"Keranjang Belanja"` — `"Masuk untuk menambahkan tanaman ke keranjang dan mulai checkout."`
    - **Notifikasi (`07g`):** `"Kotak Masuk Notifikasi"` — `"Masuk untuk menerima kabar pembayaran, pengiriman, dan status pesananmu."`
  - 2 Tombol aksi: `"Masuk"` (primary `#000000`) & `"Daftar Akun"` (outlined `#000000` / `#20242A`)

### 2. Daftar Tombol Aksi & Handler Tujuannya
- **Transisi Otomatis `SplashScreen`:** Setelah `1500 ms`, memanggil `Navigator.of(context).pushReplacement(...)` menuju `MainShellScreen`.
- **4 Tab Bawah (`Beranda | Favorit | Pesanan | Akun`):** Memanggil `NavigationProvider.setIndex(index)` untuk berpindah slot `IndexedStack`.
- **Ikon Keranjang (App Bar):** Memanggil `Navigator.of(context).push(...)` ke `GuestPromptScreen` bertajuk `"Keranjang"` (`07f`).
- **Ikon Notifikasi (App Bar):** Memanggil `Navigator.of(context).push(...)` ke `GuestPromptScreen` bertajuk `"Notifikasi"` (`07g`).
- **Tombol `"Masuk"` / `"Daftar Akun"` di `GuestPromptView`:** Menampilkan `SnackBar` sopan (`"Fitur masuk dan daftar akun akan aktif pada tahap autentikasi (E1-S2)."`), siap diganti navigasi langsung ke `LoginScreen`/`RegisterScreen` pada `E1-S2`.
- **Kolom Pencarian & Kartu Preview di `BerandaGuestScreen`:** Menampilkan `SnackBar` sopan (`"Pencarian dan detail katalog dinamis akan aktif pada tahap Etalase (E2-S3)."`).
- **Tombol `"Coba Lagi"` pada Banner Offline (`07b`):** Memicu callback `onRetry` (default menampilkan `SnackBar` `"Memeriksa koneksi..."` atau menonaktifkan banner saat diuji).

### 3. Spesifikasi 5 State Wajib (`DESIGN.md`)
1. **Default:** `BerandaGuestScreen` (`07a`) menampilkan kolom cari + 2 kartu preview lengkap dalam `ListView`; `MainShellScreen` menampilkan tab aktif tegas (`#000000`).
2. **Loading:** `SplashScreen` (`01 — Splash`) merender logo resmi + nama + subjudul stabil di tengah layar selama `1,5 detik` tanpa blokir tombol.
3. **Empty (*Guest Prompt*):** 5 titik privat (`Favorit`, `Pesanan`, `Akun`, `Keranjang`, `Notifikasi`) merender `GuestPromptView` bersih, jelas, dan punya aksi keluar yang ramah.
4. **Error / Offline:** `BerandaGuestScreen(isOffline: true)` merender banner peringatan lembut (`surfaceWarmPaper` / border `stateWarning`) bertuliskan `"Tidak ada koneksi internet"` dengan tombol `"Coba Lagi"` berwarna `brandSecondary` (`#067647`).
5. **Focus / Disabled:** Input pencarian & tombol memiliki border/tap target minimal `48×48 dp` sesuai `AppTheme` (tanpa elemen terpotong pada `390×844`).

### 4. *Visual Scope Lock* (Larangan Penambahan Sepihak)
- **DILARANG** menampilkan blok biru `[PROTOTYPE-ONLY] Simulasi Flow Demo` milik kanvas Penpot ke dalam aplikasi Flutter.
- **DILARANG** menambahkan tombol Dark Mode, badge promo palsu, emoji dekoratif di label tombol/tab, maupun form input email/password fungsional (milik `E1-S2`).
- **DILARANG** menuliskan warna `Color(0xFF...)` secara langsung di dalam `screens/` atau `widgets/`.

### 5. Prototype Manifest (`✅ VISUAL CONTRACT: PASS`)
- **File & Page Penpot:** `toko bunga` (`3db45ae8-1dfd-81ce-8009-0723454480b9`) ➔ Page `v2 — Customer App`
- **Token Diselaraskan:** `color.brand-secondary` & local color `brand-secondary` ➔ `#067647` (*Editorial Botani Halus*)
- **Daftar Papan Acuan (`8` Board):** `01 — Splash (Loading)`, `07a — Etalase: Beranda (Guest)`, `07b — Etalase: Beranda (Banner Offline)`, `07c — Etalase: Favorit (Guest Prompt)`, `07d — Etalase: Pesanan (Guest Prompt)`, `07e — Etalase: Akun (Guest Prompt)`, `07f — Etalase: Keranjang (Guest Prompt)` (`f0a27750-c1b2-8002-8009-11f63b6013f7`), & `07g — Etalase: Notifikasi (Guest Prompt)` (`f0a27750-c1b2-8002-8009-11f63b981cb7`).
- **Cakupan Interaksi (*Click Wiring*):** `14` kabel klik ikon Keranjang & Notifikasi pada `07a`–`07g` tersambung ke `07f` & `07g`, tombol `Masuk`/`Daftar Akun` terhubung dari template `07c`, `0 missing`.
- **Pengecualian `[PROTOTYPE-ONLY]`:** Blok `[PROTOTYPE-ONLY] Simulasi Flow Demo` pada papan `01`, `07a`, `07b`, `07e` dikecualikan secara eksplisit dari implementasi Flutter.

---

## 2. Peta Berkas Terdampak (*Blast Radius*)

### Berkas Eksisting yang Dimodifikasi
1. `.agents/rules/DESIGN.md` — Memperbarui Bagian 3 (Color Tokens) ke palet *Editorial Botani Halus* (`#000000`, `#067647`, `#20242A`, `#666666`, `#E5E5E5`, `#F5F8F5`, `#FAFAF8`) dan mencatat `[DDR-2026-12-09]`.
2. `ROADMAP.md` & `docs/epics/e1-s1-fondasi-aplikasi.md` — Menautkan `(Issue #3)` pada sub-tiket `E1-S1b` (kotak centang tetap `- [ ]` sampai lulus `/review`).
3. `mobile/lib/core/theme/app_colors.dart` — Sinkronisasi 12 token warna (*Editorial Botani Halus*).
4. `mobile/lib/core/theme/app_theme.dart` — Penyelarasan `ColorScheme`, `BottomNavigationBarThemeData`, `AppBarTheme`, & tombol (`#000000` / `#067647`) tetap memakai `PlusJakartaSans` + `ThemeMode.light`.
5. `mobile/lib/main.dart` — Mendaftarkan `ChangeNotifierProvider<NavigationProvider>`, mengarahkan `home` ke `SplashScreen`, dan menghapus `BootstrapPlaceholderScreen`.
6. `mobile/test/widget_test.dart` — Diperbarui agar menguji alur nyata `TunasMekarJayaApp` (`ThemeMode.light`, `SplashScreen` ➔ `MainShellScreen`) menggantikan `BootstrapPlaceholderScreen`.

### Berkas Baru yang Dibuat
1. **Aset Logo:** `mobile/assets/images/logo_tunas_mekar_jaya.png` *(disalin dari lampiran resmi user `logo_tunas_mekar_jaya.png`)*.
2. **Provider:** `mobile/lib/providers/navigation_provider.dart`
3. **Widget Reusable:** `mobile/lib/widgets/guest_prompt_view.dart`
4. **Layar (`mobile/lib/screens/`):**
   - `splash_screen.dart`
   - `beranda_guest_screen.dart`
   - `guest_prompt_screen.dart`
   - `main_shell_screen.dart`
5. **Automated Tests & Goldens (`mobile/test/`):**
   - `mobile/test/shell_navigation_test.dart`
   - `mobile/test/goldens/splash_screen.png`
   - `mobile/test/goldens/beranda_guest.png`
   - `mobile/test/goldens/guest_prompt.png`
   *(Menghapus `mobile/test/goldens/bootstrap_light_theme.png` yang usang).*
6. **Kanvas Penpot (saat `/prototype` bila plugin aktif):**
   - Menyelaraskan token `color.brand-secondary` (`#067647`) serta menambahkan papan `07f — Etalase: Keranjang (Guest Prompt)` & `07g — Etalase: Notifikasi (Guest Prompt)` pada halaman `v2 — Customer App`.

### Area yang Dilarang Disentuh (*Scope OUT*)
- Seluruh folder `backend/` *(tuntas di `E1-S1a` Issue `#1`)*.
- `mobile/lib/services/` & `mobile/lib/models/` *(mulai dipakai di `E1-S2` & `E2-S3`)*.

---

## 3. Rencana Eksekusi *Bottom-Up* (Langkah Demi Langkah)

### Langkah 0 — Persiapan Branch & Penautan Issue `#3`
- Pastikan bekerja pada branch isolasi `feature/issue-3-splash-shell-4-tab-penpot` yang berangkat dari `main` terbaru (pasca-merge PR `#2`).
- Tautkan `(Issue #3)` pada `E1-S1b` di `ROADMAP.md` & `docs/epics/e1-s1-fondasi-aplikasi.md`.

### Langkah 1 — Prototipe Penpot (`/prototype` — *Kondisional Jika Tab Penpot Tersambung*)
- Jika plugin Penpot MCP tersambung di browser, perbarui token `color.brand-secondary` menjadi `#067647` dan tambahkan papan `07f — Etalase: Keranjang (Guest Prompt)` & `07g — Etalase: Notifikasi (Guest Prompt)` di `v2 — Customer App`.

### Langkah 2 — Konstitusi Desain, Token Tema, & Aset Logo
- Perbarui `.agents/rules/DESIGN.md` (palet *Editorial Botani Halus* + entri `[DDR-2026-12-09]`).
- Salin berkas logo resmi user ke `mobile/assets/images/logo_tunas_mekar_jaya.png`.
- Perbarui `mobile/lib/core/theme/app_colors.dart` & `mobile/lib/core/theme/app_theme.dart` (tambahkan `surfaceWarmPaper`, `brandSecondary: #067647`, `brandPrimary: #000000`, serta tema `BottomNavigationBarThemeData` yang bersih).

### Langkah 3 — State Navigasi & Komponen *Guest Prompt*
- Buat `mobile/lib/providers/navigation_provider.dart` (`ChangeNotifier` sederhana: `int _currentIndex = 0`, `setIndex(int index)` dengan guard batas `0..3`).
- Buat `mobile/lib/widgets/guest_prompt_view.dart` (reusable untuk 5 titik *Guest Prompt*: ikon dalam wadah `surfaceSoft`, judul, deskripsi, tombol utama `"Masuk"`, tombol outlined `"Daftar Akun"`, tap target `>= 48 dp`).

### Langkah 4 — 4 Layar Inti & Integrasi `main.dart`
- Buat `mobile/lib/screens/splash_screen.dart` (`StatefulWidget`, `Timer`, `cancel()` di `dispose()`, cek `mounted`, render `Image.asset('assets/images/logo_tunas_mekar_jaya.png')`, judul, subjudul).
- Buat `mobile/lib/screens/beranda_guest_screen.dart` (banner Offline `07b`, kolom cari, 2 kartu preview *Katalog Pilihan* `07a` dengan `AppTheme.tabular()`).
- Buat `mobile/lib/screens/guest_prompt_screen.dart` (`Scaffold` + `AppBar` untuk rute push Keranjang `07f` & Notifikasi `07g`).
- Buat `mobile/lib/screens/main_shell_screen.dart` (`AppBar` dinamis + tombol Keranjang & Notifikasi + `IndexedStack` 4 slot + `BottomNavigationBar` 4 tab).
- Perbarui `mobile/lib/main.dart` memakai `ChangeNotifierProvider<NavigationProvider>` dan `home: const SplashScreen()`.

### Langkah 5 — Widget Tests, 3 *Flutter Golden Tests*, & Verifikasi
- Tulis/perbarui `mobile/test/widget_test.dart` dan `mobile/test/shell_navigation_test.dart` mencakup:
  1. Verifikasi `ThemeMode.light` & transisi otomatis `SplashScreen` (1,5 detik) ➔ `MainShellScreen` tanpa pending timer.
  2. Verifikasi perpindahan 4 tab (`Beranda | Favorit | Pesanan | Akun`) via `IndexedStack` & `NavigationProvider`.
  3. Verifikasi klik ikon Keranjang & Notifikasi di App Bar membuka `GuestPromptScreen`, serta klik `"Masuk"`/`"Daftar Akun"` memunculkan `SnackBar` sopan.
  4. Verifikasi banner Offline (`07b`) & tombol `"Coba Lagi"` pada `BerandaGuestScreen`.
  5. Generasi & verifikasi **3 Golden Tests (`390×844`)**: `splash_screen.png`, `beranda_guest.png`, dan `guest_prompt.png` (hapus `bootstrap_light_theme.png`).
- Jalankan `flutter analyze` (`No issues found!`) dan `flutter test` (`All tests passed!`).
