---
epic_name: "E1-S1 Fondasi Aplikasi, Skema DB Inti, & Kerangka Navigasi"
created_at: "2026-12-09"
status: "COMPLETED"
milestone: "Epik 1: Fondasi Aplikasi, Auth Token DB, & Kerangka Navigasi"
---

# EPIK: Fondasi Aplikasi, Skema DB Inti, & Kerangka Navigasi (E1-S1)

## 1. Latar Belakang & Nilai Bisnis
`E1-S1` merupakan *Blocking Prerequisite* seluruh Epik 1–3 pada aplikasi **Tunas Mekar Jaya**. Story induk di `ROADMAP.md` menggabungkan fondasi database MySQL + seeder awal di sisi Backend (`CodeIgniter 4`) serta tampilan *Splash Screen* otomatis 1–2 detik dan kerangka navigasi 4 tab bawah di sisi Mobile (`Flutter`). Agar kontrak skema database segera tersedia di `main` tanpa tersandera urusan tata letak UI maupun *Golden Tests*, `E1-S1` dipecah (*Split-Story*) menjadi 2 tiket atomik berurutan (`E1-S1a` dan `E1-S1b`).

## 2. Konsensus Arsitektur & Invariant Inti
- **Backend (`E1-S1a` — Skema Inti Bertahap `academic`):** Menggunakan pendekatan *incremental migrations* pada database bersih `db_tmj_ac` (terpisah dari skema lama) untuk 5 tabel fondasi (`users`, `user_tokens`, `categories`, `products`, `store_settings`) beserta 5 Model CI4 datar (`UserModel`, `UserTokenModel`, `CategoryModel`, `ProductModel`, `StoreSettingModel`) dan seeder aman dijalankan ulang.
  - Password akun seeder (`Owner`, `Staff`, `Customer`) wajib ter-hash dengan `password_hash()`.
  - `users.email`, `user_tokens.token`, `categories.slug`, dan `products.slug` wajib `UNIQUE`; `store_settings` bersifat *single-row* (`RULE-1`).
  - `products` wajib menyertakan kolom biologis (`ukuran_pot`, `kondisi_daun`, `media_tanam`, `tips_perawatan`, `berat_gram > 0`), penanda `butuh_kemasan_protektif` (`RULE-4`), serta `deleted_at` (*Soft Delete*, `RULE-12`).
- **Mobile (`E1-S1b` — Penyelarasan Penpot & Shell 4 Tab):** Mengacu penuh pada papan Penpot (`toko bunga` ➔ `v2 — Customer App`: `01 — Splash`, `07a–07e`) serta aset `logo_tunas_mekar_jaya.png`. Pada fase ini dilakukan penyelarasan token `.agents/rules/DESIGN.md` & `app_colors.dart` ke palet Penpot (`brand-primary: #000000`, `brand-secondary: #19499F`, `ink-primary: #20242A`, `ink-secondary: #666666`, `border-subtle: #E5E5E5`, `surface-warm-paper: #FAFAF8`, `surface-botanical-tint: #F5F8F5`) disertai pencatatan entri `[DDR]` dan pembuatan *Flutter Golden Tests*.

## 3. Master Checklist Pelaksanaan
- [x] **Fase 1 (`E1-S1a`):** Skema Database Inti MySQL (5 Tabel Fondasi), 5 Model CI4 Dasar, & Seeder Awal (Target Modul: `backend/app/Database/Migrations/`, `backend/app/Models/`, `backend/app/Database/Seeds/`, `backend/tests/database/`) — Status: Selesai (Issue #1 — `nkeman200-netizen/toko-bunga-ach#1`)
- [x] **Fase 2 (`E1-S1b`):** Penyelarasan Token Penpot (`DESIGN.md` + DDR), Logo `logo_tunas_mekar_jaya.png`, Splash Screen 1,5 detik, Shell 4 Tab + App Bar Keranjang/Notifikasi, & Golden Tests (Target Modul: `.agents/rules/DESIGN.md`, `mobile/lib/`, `mobile/assets/images/`, `mobile/test/`) — Status: Selesai (Issue #3 — `nkeman200-netizen/toko-bunga-ach#3`)

## 4. Log Perjalanan, Utang Teknis, & Keputusan Penting
- **2026-12-09:** `E1-S1` dipecah (*Split-Story*) menjadi `E1-S1a` (Backend DB & Seeder — Issue #1 di `nkeman200-netizen/toko-bunga-ach`) dan `E1-S1b` (Mobile Shell & Penyelarasan Token Penpot).
- **2026-12-09 (Audit `E0-01` / Handoff Prasyarat Eksekusi `E1-S1a`):** Sebelum `/execute` di `E1-S1a`, developer wajib menyalin/mengubah nama `backend/env` menjadi `backend/.env` dan membuat database `db_tmj_ac` di MySQL lokal (`CREATE DATABASE db_tmj_ac;`) agar terpisah bersih dari database lama `tunas_mekar_jaya`.
- **2026-12-09 (Penutupan Epik `E1-S1` — Fase 2 `E1-S1b` Selesai, Issue `#3`):** Token warna *Editorial Botani Halus* (`#000000` + `#067647`) disahkan via `[DDR-2026-12-09]` di `.agents/rules/DESIGN.md`, token & 2 papan Penpot (`07f` Keranjang & `07g` Notifikasi) tersinkronisasi, `SplashScreen` 1,5 detik berlogo resmi + `MainShellScreen` (`IndexedStack` 4 tab) + `GuestPromptView` reusable terimplementasi dan lulus `flutter analyze` (0 isu), `flutter test` (`7/7`, termasuk 3 Golden PNG `390×844` ber-ikon Material tajam), serta `flutter build bundle`. Seluruh 2 fase `E1-S1` tuntas (`COMPLETED`); siap berlanjut ke `E1-S2` (Autentikasi Token DB & Pemisahan Mode Admin).
