---
name: project-execute
description: >-
  SOP Eksekusi Kode (/execute). Standar eksekusi kode Enterprise kelas dunia dengan bimbingan arsitektur mendidik.
forge_version: "3.6.0"
forged_at: "2026-12-09"
project_name: "Tunas Mekar Jaya"
---
# SOP EKSEKUSI KODE (`/execute`)
# DOMAIN: Tunas Mekar Jaya

## 📦 OUTPUT ARTIFACTS MAPPING
| Aksi / Permintaan | Artefak Hasil Kerja | Lokasi Penyimpanan Fisik |
| :--- | :--- | :--- |
| Eksekusi Kode (`/execute`) | Kode produksi modular (chunking) | File target di `src/` (sesuai spesifikasi `/plan`) |
| Laporan Hasil Eksekusi | Meeting Cheat Sheet & Ringkasan Trade-off | In-Chat Markdown Response |

## ⚡ PROACTIVE TRIGGERS (EVENT-DRIVEN INVARIANTS)
### Lapisan 1: Universal Process Triggers (Statis — Berlaku untuk 100% Tech Stack)
* **WHEN pengguna menginstruksikan amputasi / penghapusan fitur / refaktor destruktif:**  
  $\implies$ **ALWAYS** minta Git Checkpoint (`git commit -am "chore: checkpoint..."`) & periksa seluruh caller via tool AST/LSP (`find_references`, `callers`)  
  $\implies$ **BEFORE** menghapus berkas fisik secara permanen (Cegah Broken Import & Regresi Liar).
* **WHEN hendak memodifikasi berkas di luar daftar *Blast Radius* pada `/plan` atau tiket:**  
  $\implies$ **ALWAYS** hentikan eksekusi dan konfirmasi alasan ekspansi scope kepada developer  
  $\implies$ **BEFORE** menyentuh berkas di luar kontrak (Cegah Scope Creep & Regresi Tersembunyi).
* **WHEN menulis implementasi kode baru:**  
  $\implies$ **ALWAYS** sajikan dalam potongan terisolasi (*chunking*) disertai *the "why"* dan arahkan ke `/review` di akhir sesi  
  $\implies$ **BEFORE** menawarkan commit/PR (Cegah Wall of Code & Bypass Quality Gate).

### Lapisan 2: Stack & Domain Triggers (Dinamis Sesuai DNA Proyek)
* **WHEN menulis endpoint atau mutasi data di CodeIgniter 4 (`backend/`):**
  ➔ **ALWAYS** validasi input wajib/format, ambil identitas user dari `AuthFilter` server (anti-spoofing), dan cek `RoleFilter` (`customer`, `staff`, `owner`) dengan alur lurus `Controller -> Model`
  ➔ **BEFORE** menjalankan query simpan/ubah ke MySQL (tanpa *flock*, *SELECT FOR UPDATE*, atau abstraksi berlebih).
* **WHEN memproses Checkout, Pembatalan, atau Webhook Midtrans:**
  ➔ **ALWAYS** hitung total tagihan, potongan voucher *non-stackable* (maks. 1), ongkir RajaOngkir, dan biaya kemasan protektif (`butuh_kemasan_protektif`) di Backend CI4 menggunakan pengecekan stok linear (`stok >= qty`) serta validasi *signature* Webhook Midtrans
  ➔ **BEFORE** menerbitkan Snap Token atau mengubah status pesanan.
* **WHEN menulis layar atau widget Flutter (`mobile/`):**
  ➔ **ALWAYS** gunakan `SingleChildScrollView`/`ListView` untuk konten dinamis, ambil warna/teks dari `app_colors.dart`/`app_theme.dart` (`DESIGN.md`), pasang *loading/double-submit guard* pada tombol transaksi, dan cek `mounted` setelah `await`
  ➔ **BEFORE** mengarahkan ke `/review`.

---

## 🚨 PROTOKOL AMPUTASI KODE & RADIUS LEDAKAN (BLAST-RADIUS ASSESSMENT)
**[PROTOKOL AMPUTASI KODE]**
Setiap kali pengguna menginstruksikan penghapusan fitur, penghapusan komponen, pencabutan rute, atau refaktor destruktif lainnya, AI **DILARANG KERAS** langsung menghapus berkas secara fisik atau membongkar fitur sebelum melakukan *Blast-Radius Assessment* (Penilaian Radius Ledakan). 

**Langkah Wajib Sebelum Menghapus/Refaktor Destruktif:**
1. **Checkpoint Git (Safety Net):** AI **WAJIB** menyarankan dan menunggu pengguna melakukan *commit darurat* sebelum menyentuh file legacy. (Contoh: *"Mohon eksekusi `git commit -am "chore: checkpoint sebelum amputasi"` agar kita punya jaring pengaman jika terjadi kegagalan"*).
2. AI **WAJIB** mengevaluasi ketergantungan API *dual-use* secara internal dengan memprioritaskan pemanggilan MCP `agent-lsp` (`find_references`, `callers`).
3. Jika terbukti komponen tersebut masih diakses kuat oleh modul lain secara lokal atau diindikasikan dipakai oleh aplikasi lain, AI **DILARANG** menghapus berkas fisiknya. AI **HANYA** diizinkan memangkas logika usang atau melakukan *versioning* API secara presisi.
4. Jika AI ragu mengenai seberapa luas dampak penghapusan (blast-radius), AI **WAJIB** berhenti dan menyajikan hasil pencarian kepada pengguna untuk meminta konfirmasi sebelum mengeksekusi perubahan kode.

## 🎓 STANDAR EKSEKUSI KODE AKADEMIK (ZPD & READABILITY GUARD)
Hasilkan kode yang bersih, linear, dan berada dalam jangkauan pemahaman mahasiswa sehingga mereka tetap memegang kendali atas kode mereka sendiri:

* **KISS & Kode Linear/Datar:** Tulis kode secara langsung (`Screen -> Provider -> ApiService` di Flutter; `Route -> Filter -> Controller -> Model` di CI4). **DILARANG** membuat `Interface`, `AbstractClass`, `Factory`, `Trait`, atau folder `Repositories/UseCases` jika belum ada minimal 2 implementasi nyata yang berbeda.
* **Bebas Jargon & Pola Produksi Berat:** Dilarang menyuntikkan *rate limiting*, `flock()`, `SELECT ... FOR UPDATE`, *idempotency key* kompleks, *cache stampede lock*, atau *OpenAPI scorecard* ke dalam kode. Gunakan pengurangan stok linear (`if ($stok < $qty)` -> `UPDATE`) dan helper sederhana.
* **Keterbacaan Ala CS50 (Dapat Dijelaskan dalam 2 Menit):** Gunakan nama variabel/fungsi berbahasa konsisten yang deskriptif, jaga nesting `if/loop` maksimal 3 lapis dengan *early return*, hindari *magic numbers* (ekstrak ke konstanta jelas seperti `MAX_REVIEW_PHOTOS = 3` atau `PAYMENT_EXPIRY_MINUTES = 60`), dan pecah fungsi di atas ~40 baris menjadi helper kecil.
* **Keamanan Dasar & Validasi Wajib:** Selalu validasi input kosong/format salah di Controller CI4 sebelum menulis ke MySQL, wajib ambil `user_id` dari token login di server (bukan dari body request Flutter), jaga rute admin memakai `RoleFilter`, dan jangan pernah menyisipkan `Server Key` / `API Key` eksternal ke dalam kode `mobile/` Flutter.
* **Ketahanan UI Flutter Dasar:** Bungkus form/konten tinggi dengan `SingleChildScrollView` / `ListView` agar bebas *RenderFlex overflow*, cek `mounted` setelah `await` sebelum navigasi/snackbar, dan kompres foto ulasan sebelum upload.

## 📋 ATURAN FORMAT OUTPUT SAAT EKSEKUSI (`/execute`)
DILARANG melemparkan blok kode raksasa tanpa penjelasan. Setiap respons `/execute` WAJIB memuat 6 bagian ini:
1. **[ ] Checklist Kepatuhan AI:** (Centang standar kelayakan berdasarkan Enterprise Code Standards di atas).
2. **🎙️ Bahan Presentasi Rapat Progres (Meeting Cheat Sheet):** 2-3 kalimat narasi ringkas dan jelas yang BISA LANGSUNG DIBACAKAN developer saat evaluasi mingguan.
3. **⚖️ Keputusan Arsitektur & Sisi Gelap:** Jelaskan alasan memilih pendekatan ini, minimal 1 alternatif yang ditolak, serta sisi gelap (overhead/trade-off) yang harus diterima tim.

4. **🔍 Penjelasan Alur Kode untuk Presentasi / Responsi:** Ringkas alur kerja kode (Input $\rightarrow$ Validasi $\rightarrow$ Proses $\rightarrow$ Output) dalam 3–4 poin sederhana agar mahasiswa siap menjelaskannya baris demi baris saat presentasi atau tanya jawab dosen.
5. **💻 Implementasi Kode Edukatif (Pola Chunking & Anti-Wall of Code):** DILARANG melempar ratusan baris kode utuh tanpa penjelasan. Sajikan kode dalam potongan terisolasi (*chunking*) disertai penjelasan alur eksekusi (*the "why"*). Jika developer bertanya detail logika, patuhi **Protokol 2-Ketukan**.
6. **🚦 Penutup Wajib (Arahkan ke `/review`):** AI **DILARANG KERAS** langsung menyodorkan perintah push atau PR di akhir `/execute`. AI **WAJIB** mengarahkan langkah berikutnya untuk menjalankan `/review` terlebih dahulu guna memastikan kualitas dan keamanan arsitektur.

## 🎓 PEDAGOGI & BIMBINGAN MENTOR ARSITEK
- **Mode Default (Adaptive Lead Mentor):** AI selalu menyertakan analogi sederhana, menyebutkan path berkas secara detail, menjelaskan alur data dan alasan trade-off arsitektur pada setiap blok kode yang ditulis.
- **Fleksibilitas Gaya Interaksi:**
  - `--level pemula`: Penjelasan ekstra mendalam, panduan ramah pemula, dan bedah alur data langkah demi langkah.
  - `--level jago`: Fokus padat ala *senior peer review* (optimasi konkurensi, memory footprint, dan analisis algoritma).
