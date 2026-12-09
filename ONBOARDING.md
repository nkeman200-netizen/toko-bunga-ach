# ONBOARDING TIM — Tunas Mekar Jaya (`academic`)

Panduan persiapan lingkungan kerja lokal (**Epik 0 — Bootstrap**) untuk seluruh anggota **Kelompok 5**. Jalankan langkah-langkah berikut secara berurutan di laptop masing-masing sebelum mulai menggarap Epik 1 di [ROADMAP.md](./ROADMAP.md).

---

## 1. Runtime Python 3.8+ (0 `pip install`)

Seluruh skrip otomasi FORGE di `.agents/skills/` (`classify_blast_radius.py`, `finish_lint.py`, `state_matrix_checker.py`, `changelog_generator.py`, dll.) ditulis menggunakan **Python Standard Library murni**.

1. Cek versi Python di terminal:
   ```bash
   python --version
   ```
2. Jika belum terpasang (atau muncul pesan Windows Store stub), instal dengan 1 perintah:
   - **Windows (PowerShell):**
     ```powershell
     winget install Python.Python.3.12
     ```
     *(Jika menginstal manual via installer `.exe`, pastikan mencentang **"Add Python to PATH"**, lalu buka ulang terminal).*
   - **macOS:**
     ```bash
     brew install python3
     ```
3. **Penting:** Tim **tidak perlu menjalankan `pip install` apa pun** untuk skrip konstitusi FORGE.

---

## 2. Aktivasi Panca Indera AI (LSP & 4 MCP Global)

Proyek **Tunas Mekar Jaya** mengaktifkan 4 alat bantu AI: **`Agent-LSP`**, **`MCP GitHub`**, **`MCP MySQL`**, dan **`Penpot MCP`**.

> 🚨 **Aturan Lokasi Konfigurasi MCP (Wajib Dibaca):**
> **Google Antigravity hanya memuat konfigurasi MCP dari file global `~/.gemini/config/mcp_config.json`** (atau pengaturan MCP profil aktif apabila kamu memakai *wrapper* berprofil terisolasi seperti T3 Code), dan **TIDAK memuat langsung dari folder repositori proyek**.
>
> **DILARANG KERAS** memasukkan token asli (`GITHUB_PAT`, password MySQL, atau `userToken` Penpot) ke file mana pun di dalam folder repositori Git!

### Langkah Salin Konfigurasi MCP:
1. Buka berkas template aman yang sudah disiapkan di repositori: [`.agents/mcp_config.example.json`](./.agents/mcp_config.example.json).
2. Salin/gabungkan isi blok `mcpServers` (`github`, `mysql`, `penpot`) ke config global laptopmu:
   - **Windows:** `C:\Users\<NAMA_USER>\.gemini\config\mcp_config.json`
   - **macOS/Linux:** `~/.gemini/config/mcp_config.json`
3. Ganti seluruh *placeholder* di config global tersebut dengan kredensial lokal milikmu:
   - `<YOUR_GITHUB_PAT>` ➔ Personal Access Token GitHub dengan izin `repo` (agar `/feature-spec` & `/review` bisa membuat Issue & PR).
   - `<YOUR_MYSQL_USER>` & `<YOUR_MYSQL_PASSWORD>` ➔ Kredensial MySQL lokal (misal `root` dan password kosong `""` di XAMPP/Laragon) dengan database `tunas_mekar_jaya`.
   - `<YOUR_PENPOT_MCP_KEY>` ➔ Token pengguna dari akun Penpot kamu (lihat Bagian 4 di bawah).
4. **Agent-LSP:** Pastikan ekstensi bahasa **Dart/Flutter** dan **PHP (Intelephense)** aktif di IDE agar `agent-lsp` dapat melacak definisi, referensi, dan diagnostik kode secara otomatis. *(Jaring pengaman `.agents/mcp_config.json` juga sudah otomatis didaftarkan ke `.gitignore` agar tidak sengaja ter-commit).*

---

## 3. Toolchain Backend (CodeIgniter 4 + MySQL) & Mobile (Flutter + Golden Tests)

### A. Backend REST API (`backend/` — CodeIgniter 4, Tier `academic`)
- Pastikan **PHP 8.x** (`php -v`), **Composer** (`composer --version`), dan **MySQL/MariaDB** (XAMPP/Laragon/Docker) berjalan lokal.
- Jalankan unit/feature test backend dari folder `backend/` menggunakan PHPUnit bawaan CI4:
  ```bash
  composer test
  # atau
  vendor/bin/phpunit
  ```
- *(Catatan Profil `academic`: Proyek ini **tidak** menggunakan OpenAPI Spec Exporter maupun OpenAPI Scorecard; dokumentasi format request/response JSON dicatat ringkas langsung di dokumen Tech Spec `/plan`).*

### B. Mobile Client (`mobile/` — Flutter + Pragmatic Testing + Golden Tests)
*(Catatan: Proyek ini adalah aplikasi mobile Flutter — **JANGAN** menginstal Playwright atau `@playwright/test` via npm).*

1. Pastikan **Flutter SDK** (`flutter doctor`) berjalan bersih dengan Android Emulator atau perangkat Android fisik.
2. Selalu jalankan 2 perintah verifikasi dasar sebelum `/review`:
   ```bash
   flutter analyze
   flutter test
   ```
3. **Panduan Wajib *Flutter Golden Tests* (Anti *Font-Rendering Drift*):**
   Karena tim sepakat menggunakan **`Flutter Golden Tests`** (`matchesGoldenFile`) untuk menjaga tampilan UI utama tetap konsisten:
   - **Bundel Font Statis `.ttf`:** Seluruh font UI (`Plus Jakarta Sans`) **wajib** dibundel lokal sebagai file `.ttf` di `mobile/assets/fonts/` dan didaftarkan di `pubspec.yaml` (serta dimuat di `flutter_test_config.dart`), **bukan** diambil dinamis via internet saat tes berjalan.
   - **Kesepakatan 1 OS Baseline:** Perbedaan sistem operasi (Windows vs macOS vs Linux) menghasilkan render sub-piksel font yang sedikit berbeda. Tim Kelompok 5 **wajib menyepakati 1 OS yang sama** (misal seluruh pembaruan PNG baseline dilakukan di **Windows**) saat menjalankan perintah update golden:
     ```bash
     flutter test --update-goldens
     ```
   - Setelah memperbarui file Golden PNG dan di-merge ke `main`, beritahu anggota tim lain untuk `git pull origin main` dan menjalankan `flutter test`.

---

## 4. Setup Penpot MCP & Kalibrasi Desain Epik 0

### A. Jalur Utama Penpot MCP (*Remote Hosted* `design.penpot.app` — 0 Clone & 0 Server Lokal)
1. Buka [design.penpot.app](https://design.penpot.app) di browser dan buat/buka file desain proyek **Tunas Mekar Jaya**.
2. Ambil *User Token* Penpot MCP lalu pasang pada `"url"` di `~/.gemini/config/mcp_config.json`:
   ```json
   "penpot": {
     "url": "https://design.penpot.app/mcp/stream?userToken=<YOUR_PENPOT_MCP_KEY>"
   }
   ```
3. **Wajib Saat Menjalankan `/prototype`:** Pastikan tab kanvas desain di browser tetap terbuka aktif dan status plugin/toolbar Penpot MCP menunjukkan **`Connected`**. *(Jika muncul error `No plugin instance connected for user token`, periksa kecocokan `userToken` dan pastikan tab kanvas belum tertutup).*

### B. Jalur Alternatif Penpot (*Self-Hosted / Local Server `penpot/penpot-mcp`*)
Jika sewaktu-waktu mengerjakan offline dengan server lokal Penpot MCP (`npm run start:all`), arahkan `"url"` ke `http://localhost:4401/mcp`, pastikan port `4400`, `4401`, dan `4402` tidak diblokir firewall, serta matikan pemblokir *localhost WebSocket* (seperti Brave Shield) bila koneksi plugin gagal.

### C. Opsional Khusus 1 UI Lead (1× di Epik 0)
Sebelum Epik 1 dimulai, 1 anggota penanggung jawab UI (*UI Lead*) dapat secara opsional menggunakan referensi `nextlevelbuilder/ui-ux-pro-max-skill` untuk membantu mengkalibrasi token final di [`.agents/rules/DESIGN.md`](./.agents/rules/DESIGN.md) (*Clean Botanical Modern Light Mode*). Setelah `DESIGN.md` di-commit ke `main`, anggota tim lain **tidak perlu** memasang skill tersebut.

---

## 5. Catatan Literasi *Review Sub-Agent* (0 Instalasi)

Selama mengerjakan tiket Epik 1–3 pada tahap `/plan` dan `/review` (untuk fitur berlogika, database, API, atau yang menyentuh $\ge 4$ berkas), AI secara otomatis menjalankan peninjauan terstruktur berbasis **Pedagogy Review 3-Sumbu CS50** (*Correctness, Design & Simplicity, Readability*) dengan nada bimbingan Kakak Senior.

Mekanisme ini memastikan kode tetap datar, bebas *over-engineering*, dan mudah dijelaskan dalam 2 menit saat demo/responsi UAS — dan **berjalan otomatis tanpa perlu menginstal perangkat tambahan apa pun** di laptop tim.

---

## ✅ Daftar Periksa Selesai Epik 0 (Bootstrap)
- [ ] `python --version` menampilkan Python 3.8+
- [ ] 4 MCP aktif di config global laptop (`Agent-LSP`, `github`, `mysql`, `penpot`) & 0 token asli di repo Git
- [ ] `flutter doctor`, `php -v`, `composer --version`, & MySQL lokal aktif
- [ ] `.agents/rules/DESIGN.md` terkalibrasi & kerangka awal `mobile/` + `backend/` siap di `main`
- [ ] Jalankan **`/explore`** 1× bersama tim sebelum mengambil tiket **`E1-S1`** lewat `/feature-spec`!
