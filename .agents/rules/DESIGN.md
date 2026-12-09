---
trigger: model_decision
description: "Load whenever designing UI layouts, styling CSS/Tailwind/Flutter themes, selecting color tokens, typography, spacing, running /prototype, auditing visual UI quality, or recording Design Decision Records (DDR) for Tunas Mekar Jaya."
---
<!-- forge_meta: version="3.6.0" forged_at="2026-12-09" project="Tunas Mekar Jaya" -->
# DESIGN CONSTITUTION: Tunas Mekar Jaya

> 🎨 **KONSTITUSI VISUAL TUNGGAL PROYEK (KHUSUS FRONTEND / FULLSTACK)**
> Dokumen ini adalah kembaran `.agents/rules/ARCHITECTURE.md` khusus ranah visual & interaksi. Seluruh perancangan di `/prototype`, penulisan komponen di `/execute`, dan verifikasi di `/review` **WAJIB** tunduk pada 7 pilar di dokumen ini agar seluruh halaman aplikasi memiliki satu jiwa visual yang utuh (*Zero Frankenstein UI & Zero AI Slop*).

---

## 1. Creative North Star & Brand Tone
- **Arah Rasa & Karakter Visual Awal:** Clean Botanical Modern (Light-Only, Strict Zero AI-Slop): 80% kanvas putih/off-white bersih dan tegas setia pada logo & Design System UTS + 20% aksen hijau botani fungsional, tipografi rapi dengan angka tabular pada harga/stok/timer, serta melarang badge, emoji, atau catatan kaki dekoratif tanpa fungsi transaksi atau informasi biologis nyata.

## 2. Named Design Rules (Hukum Visual Bernama)
- **The Clean Botanical Frame Rule:** Pertahankan 80% area kanvas berwarna putih/off-white bersih (`Light-Only`); warna hijau botani hanya sebagai penuntun mata (CTA utama, indikator tab aktif, status sukses) dan DILARANG memenuhi latar panel besar secara berlebihan.
- **The Contrast Floor Rule:** Seluruh teks harga, spesifikasi daun/pot, dan tombol aksi wajib memenuhi rasio kontras WCAG AA (`>= 4.5:1` teks normal, `>= 3:1` teks besar).
- **The Tabular Data Rule:** Seluruh angka harga (`Rp`), jumlah stok, *countdown timer* 1 jam, dan ringkasan ongkir wajib memakai `FontFeature.tabularFigures()` agar kolom angka tidak bergoyang saat kuantitas berubah.
- **The Zero AI-Slop Rule (`RULE-15`):** Dilarang menambahkan badge promo palsu, emoji dekoratif di label tombol/kartu, atau catatan kaki hiasan yang tidak membawa fungsi transaksi atau informasi biologis nyata.

## 3. Color Tokens & Peran Semantik (Mode Tunggal: `Light-Only` — *Editorial Botani Halus*)
* **Mode Tema:** Dikunci tunggal **`ThemeMode.light`** (tanpa Dark Mode pada v1 sesuai `PRD.md`).
* **Canvas & Surface:** `canvasPrimary` (Putih bersih `#FFFFFF`), `surfaceSoft` / *botanical tint* (`#F5F8F5` untuk kartu info, ikon container lembut, & ringkasan biaya), `surfaceWarmPaper` (`#FAFAF8` untuk permukaan sekunder hangat & banner info), `borderSubtle` (`#E5E5E5`).
* **Ink (Teks):** `inkPrimary` (`#20242A`), `inkMuted` (`#666666`).
* **Brand & State:** `brandPrimary` (`#000000` — hitam editorial untuk tombol CTA utama & indikator tab aktif agar warna hijau daun foto tanaman menjadi pusat visual), `brandSecondary` (`#067647` — hijau botani gelap untuk tautan sekunder, ikon penekanan, & aksen organik), `brandSoft` (`#E8F5E9`), `stateSuccess` (`#067647`), `stateWarning` (`#B54708`), `stateDanger` (`#B42318`).

## 4. Typography Hierarchy & Scale
* **Pasangan Font (Bundled Statis `.ttf` di `mobile/assets/fonts/` untuk anti-drift Golden Tests):** Heading menggunakan `Plus Jakarta Sans` (SemiBold/Bold), Body & label menggunakan `Plus Jakarta Sans` (Regular/Medium), dan angka harga/timer menggunakan `tabularFigures`.
* **Skala Minimum:** Judul Layar `20sp` (`1.3`), Judul Produk/Bagian `16sp` (`1.35`), Teks Body `14sp` (`1.5`), Label/Meta Biologis minimum `12sp` (`1.4`, dilarang di bawah `12sp` untuk teks informatif).

## 5. Elevation, Depth, & Shapes (Disiplin Border-Radius)
* **Permukaan Datar Utama:** Kartu produk & daftar pesanan menggunakan border tipis `1px` (`borderSubtle`) dengan radius sedang `12px` (hindari `shadow` tebal berlebihan di setiap kartu).
* **Elemen Interaktif & Bottom Sheet:** Tombol & input form memakai radius `10px`; chip filter/status memakai radius `8px`; *Bottom Sheet* (pilih alamat, pilih kurir, filter lanjutan) memakai radius atas `20px` dengan elevasi ringan hanya pada elemen mengambang.

## 6. Component Anatomy & 5 Mandatory States
* **Tap Target Minimum:** Seluruh tombol, ikon App Bar (Keranjang/Notifikasi), dan tombol `+`/`-` kuantitas wajib berukuran minimal `44x44 dp` (`48x48 dp` disarankan Material).
* **5 State Wajib di Setiap Layar/Form:** (1) **Default** (data tampil lengkap), (2) **Loading** (indikator muat yang jelas + tombol submit nonaktif cegah klik ganda), (3) **Empty** (ilustrasi/ikon sederhana + kalimat jelas + tombol aksi pulang/jelajah), (4) **Error** (pesan ramah dalam Bahasa Indonesia + tombol *Coba Lagi*), dan (5) **Focus/Disabled** (outline fokus input jelas + tombol Checkout/Bayar nonaktif bila syarat belum terpenuhi).

## 7. Do's & Don'ts + Lokasi Fisik Token
* **Do's:** Selalu pisahkan tampilan metode *Pengiriman Ekspedisi* vs *Ambil di Toko*; tampilkan rincian Biaya Kemasan Protektif & ongkir secara terpisah di Checkout; kompres foto ulasan/produk sebelum unggah.
* **Don'ts:** Dilarang hardcode warna `Color(0xFF...)` di file layar; dilarang menampilkan opsi COD; dilarang menyalakan tombol `Dark Mode`; dilarang membungkus form panjang tanpa `SingleChildScrollView`.
* **Single Source of Truth Token Visual:** `mobile/lib/core/theme/app_colors.dart` dan `mobile/lib/core/theme/app_theme.dart` (serta file font `.ttf` statis di `mobile/assets/fonts/`).

---

## 8. Protokol Perubahan Desain (Design Decision Records / DDR)
Dokumen ini dikalibrasi tuntas pada **Epik 0 (Pra-Sprint Bootstrap)**. Jika di tengah pengembangan tim menyepakati perubahan besar pada palet warna, pasangan font, atau anatomi komponen inti, AI dan UI Lead **WAJIB** mencatatnya sebagai entri DDR di bawah ini (dilarang mengubah gaya visual secara sepihak di satu halaman saja!):

```markdown
### [DDR-YYYY-MM-DD]: <Judul Perubahan Visual>
- **Status:** [Disahkan / Digantikan]
- **Alasan Perubahan:** <Mengapa penyesuaian visual ini dibutuhkan?>
- **Keputusan Token / Aturan Baru:** <Rincian perubahan palet/font/radius>
- **Komponen Terdampak:** <Daftar berkas/halaman yang diselaraskan>
```

<!-- DDR_LOG_START -->
### [DDR-2026-12-09]: Penyelarasan Palet *Editorial Botani Halus* & Konsistensi Font `PlusJakartaSans`
- **Status:** Disahkan
- **Alasan Perubahan:** Pada sesi `/design-review #3` (`E1-S1b`), dilakukan rekonsiliasi terhadap file Penpot `toko bunga` (`v2 — Customer App`) dan logo garis hitam-putih `logo_tunas_mekar_jaya.png`. CTA hitam (`#000000`) dipilih untuk menjaga efek galeri agar warna hijau daun di foto produk tidak bertabrakan dengan warna UI, sementara aksen biru korporat Penpot (`#19499F`) diganti ke hijau botani gelap (`#067647`) agar seluruh antarmuka satu suhu warna alam florikultura.
- **Keputusan Token / Aturan Baru:** `brandPrimary = #000000`, `brandSecondary = #067647`, `inkPrimary = #20242A`, `inkMuted = #666666`, `borderSubtle = #E5E5E5`, `surfaceSoft = #F5F8F5`, `surfaceWarmPaper = #FAFAF8`, `stateSuccess = #067647`, `stateWarning = #B54708`, `stateDanger = #B42318`. Tipografi tetap mengunci bundel `.ttf` statis `PlusJakartaSans` (karakter lebih hangat/butik & anti-*font-drift* Golden Tests).
- **Komponen Terdampak:** `.agents/rules/DESIGN.md`, `mobile/lib/core/theme/app_colors.dart`, `mobile/lib/core/theme/app_theme.dart`, token Penpot `DESIGN.md` (`color.brand-secondary`), serta seluruh layar Epik 1–3.
<!-- Catatan: Entri DDR baru ditambahkan tepat di bawah baris ini dan dilindungi otomatis saat /forge-update. -->
<!-- DDR_LOG_END -->
