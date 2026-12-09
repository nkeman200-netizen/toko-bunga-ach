---
trigger: model_decision
description: "Load whenever designing features, modifying core/database/auth/API/state architecture, checking system actors or third-party integrations, or recording Architecture Decision Records (ADR) for Tunas Mekar Jaya."
---
<!-- forge_meta: version="3.6.0" forged_at="2026-12-09" project="Tunas Mekar Jaya" -->
# ARCHITECTURE BLUEPRINT: Tunas Mekar Jaya

> Dokumen ini memetakan rancangan makro sistem. Seluruh tiket dan fitur yang digarap melalui `/feature-spec` wajib berkiblat pada fondasi arsitektur di dokumen ini.

## 1. Peta Aktor & Peran (Role-Based Access)
1. Guest: Pengunjung belum login; bebas melihat Beranda, Eksplorasi/Filter/Urutkan, Detail Produk, dan Ulasan; diarahkan login saat transaksi/favorit/keranjang.
2. Customer: Pembeli terdaftar; mengelola profil, buku alamat wilayah (+ handling notes), favorit, keranjang parsial, checkout, bayar online, pelacakan pesanan, pembatalan, beli lagi, dan ulasan berfoto pada pesanan Selesai.
3. Staff: Karyawan operasional toko di Mode Admin Flutter; mengelola kategori, katalog & stok (Soft Delete/arsip), memproses pesanan masuk, input nomor resi, dan melihat daftar ulasan.
4. Owner: Pemilik toko (Super Admin) di Mode Admin Flutter; seluruh akses Staff ditambah kelola akun Staff, pengaturan toko (origin ongkir & tarif kemasan protektif), persetujuan pembatalan & update status Refund, CRUD Voucher Diskon, moderasi sembunyikan ulasan, serta Laporan Ringkas Penjualan.
5. System: Backend CI4 otomatis; mengurangi/mengembalikan stok secara linear, memproses Webhook Midtrans (validasi signature), menjalankan auto-cancel pesanan kedaluwarsa 1 jam, menghitung rata-rata rating/kuota voucher, dan memicu notifikasi FCM.

## 2. Desain Sistem & Infrastruktur
- **Pendekatan Arsitektur:** Monorepo linear dan datar (academic tier) yang memisahkan folder mobile/ (Flutter) dan backend/ (CodeIgniter 4 REST API + MySQL). Alur di Flutter berjalan langsung dari Screen -> Provider -> ApiService -> JSON Model tanpa lapisan UseCase/BLoC berlapis. Alur di CI4 berjalan datar dari Routes -> AuthFilter/RoleFilter -> Controller -> Model/Helper tanpa Interface/Trait/Service-Repository berlapis maupun mekanisme konkurensi berat (tanpa flock(), SELECT FOR UPDATE, rate limit, atau OpenAPI scorecard) agar 100% kode mudah dibaca dan dijelaskan dalam 2 menit.
- **Pola Komunikasi (FE/BE):** Aplikasi Flutter berkomunikasi dengan Backend CodeIgniter 4 melalui REST API JSON murni dengan header Authorization: Bearer <token>. Mode Admin (Staff & Owner) tertanam adaptif di aplikasi Flutter yang sama dan muncul sesuai nilai kolom users.role yang dikirim API saat login, sementara integrasi pihak ketiga (Midtrans Server Key, RajaOngkir API Key, FCM Server Key) diisolasi penuh di backend/app/Libraries/ agar rahasia aman dari aplikasi mobile.

## 3. Lapisan Keamanan & Autentikasi
Autentikasi memakai Token Acak di Database (tabel user_tokens menggunakan bin2hex(random_bytes(32)) bawaan PHP) tanpa library auth berat; Logout langsung menghapus baris token di MySQL sehingga sesi langsung mati. Hak akses 3 peran (customer, staff, owner) disimpan pada kolom users.role dan ditegakkan di server oleh AuthFilter serta RoleFilter (mis. filter role:owner dan role:staff,owner pada Routes.php), disertai validasi kepemilikan data (user_id === loggedInUserId) pada setiap endpoint Customer.

## 4. Penanganan Celah Bisnis & Edge Cases
Seluruh 15 RULE dan 22 DEC pada PRD.md terkunci: single-store tanpa multi-vendor atau kasir POS walk-in; COD kurir ekspedisi dihapus demi keselamatan tanaman hidup; Checkout 1 layar memisahkan Pengiriman Ekspedisi (RajaOngkir Komerce V2 tingkat Kecamatan + cache wilayah MySQL + biaya kemasan per item butuh_kemasan_protektif) vs Ambil di Toko (ongkir & kemasan Rp0); stok berkurang saat Checkout (pengecekan linear stok >= qty) dan kembali saat batal/expired; countdown bayar seragam 1 jam + Webhook Midtrans; refund dicatat eksplisit (Menunggu Refund -> Refund Selesai) tanpa dompet internal; voucher non-stackable maks. 1 per Checkout; ulasan maks. 3 foto / 2 MB + kompresi Flutter.

*(Catatan Sumber Kebenaran Bisnis: Rincian lengkap aturan bisnis `RULE-N`, kamus istilah `Glossary`, `User Journeys (UJ-N)`, batas `Non-Goals`, dan log revisi bisnis `BDR` hidup di berkas **`PRD.md`** di root proyek—dokumen ini fokus pada arsitektur teknis & ADR.)*

## 5. Integrasi Eksternal & Layanan Pihak Ketiga
1. Midtrans Snap Sandbox: Pembuatan Snap Token (expiry 1 jam), tampilan bayar di Flutter, & endpoint Webhook untuk pembaruan status otomatis.
2. RajaOngkir Komerce API V2 (Free Tier ~100 hit/hari): Data wilayah Provinsi-Kota-Kecamatan di-cache di tabel MySQL CI4 agar kuota fokus ke cek ongkir Checkout; origin diatur Owner.
3. Firebase Cloud Messaging (FCM): Menyimpan device token per user di MySQL dan mengirim notifikasi push saat status pembayaran/pengiriman/pembatalan berubah.
4. WhatsApp Toko (Deep Link): Kanal tindak lanjut keluhan pasca-terima dan FAQ dari halaman Bantuan tanpa sistem tiket lokal.

## 6. Protokol Perubahan Arsitektur (Architecture Decision Records / ADR)
Dokumen ini bukan artefak statis mati. Jika dalam perjalanan pengembangan terjadi perubahan arsitektur fundamental (misal penggantian library/framework, perubahan pola state management, migrasi autentikasi, atau penambahan integrasi infrastruktur baru), tim dan AI **WAJIB** mencatatnya dalam bentuk ADR di bagian bawah dokumen ini.

AI dan Developer **DILARANG KERAS** merombak arsitektur sistem secara diam-diam tanpa mencatat riwayat keputusan ADR!

### Format Entri ADR:
Setiap keputusan arsitektur baru dicatat secara berurutan kronologis menggunakan format baku:

```markdown
### [ADR-YYYY-MM-DD]: <Judul Keputusan Singkat>
- **Status:** [Disahkan / Digantikan]
- **Konteks & Masalah:** <Mengapa perubahan ini diperlukan?>
- **Pilihan yang Dipertimbangkan:** <Daftar opsi yang dievaluasi beserta trade-off-nya>
- **Keputusan:** <Solusi yang dipilih dan disahkan oleh Tech Lead>
- **Konsekuensi & Dampak:** <Dampak positif, harga teknis/trade-off, dan area berkas yang terdampak>
```

<!-- ADR_LOG_START -->
<!-- Catatan: Entri ADR baru ditambahkan tepat di bawah baris ini oleh tim saat evolusi sistem berlangsung. -->
<!-- ADR_LOG_END -->

