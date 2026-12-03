# Risk Register - Minggu 15

**Nama:** Athaulla Hafizh  
**NIM:** 244107020030  
**Tanggal:** 30 November 2026

---

## 1. Cara Membaca

- **Likelihood**: Rendah / Sedang / Tinggi.
- **Impact**: Rendah / Sedang / Tinggi.
- **Status**: `Ditutup` (sudah diperbaiki dan diverifikasi), `Dimitigasi` (kontrol aktif, risiko turun), `Diterima` (sadar tidak diperbaiki sekarang, dengan justifikasi).

## 2. Daftar Risiko

### R1 - Log membocorkan token atau data pribadi

| Field | Isi |
|---|---|
| Likelihood | Sedang |
| Impact | Tinggi |
| Kontrol | `SecureLog.redact` untuk NIK, nomor HP, email, JWT, API key, dan parameter URL bertanda tangan; log nonaktif pada release |
| Sisa risiko | Rendah. Pola baru yang belum tertangkap regex masih mungkin lolos |
| Keputusan | **Dimitigasi** |
| Alasan | Tidak mungkin menutup semua pola, tetapi pola paling berbahaya sudah tertangani dan ada unit test yang mengunci perilakunya |

### R2 - Firebase client key tertanam di APK

| Field | Isi |
|---|---|
| Likelihood | Tinggi (selalu ada di setiap APK Firebase) |
| Impact | Rendah |
| Kontrol | Tidak ada kontrol kode; pembatasan harus lewat Google Cloud Console (batas package name + SHA-1, batas API) dan App Check |
| Sisa risiko | Sedang |
| Keputusan | **Diterima** |
| Alasan | Firebase client key bukan rahasia server. Menyembunyikannya di kode tidak menambah keamanan karena APK dapat dibongkar. Perbaikan yang benar butuh akses console, di luar cakupan praktikum. Dicatat agar dosen menilai alasannya, bukan menganggapnya terlewat |

### R3 - Otorisasi hanya di klien

| Field | Isi |
|---|---|
| Likelihood | Sedang |
| Impact | Tinggi |
| Kontrol | Guard rute GoRouter (UX saja), validasi judul catatan di Domain |
| Sisa risiko | Tinggi |
| Keputusan | **Diterima** |
| Alasan | Backend yang dipakai adalah JSONPlaceholder dan reqres.in, keduanya bukan milik sendiri dan tidak punya otorisasi per pengguna. Menulis kontrol otorisasi di klien akan menyesatkan karena klien tidak dapat dipercaya. Perbaikan sejati butuh backend sendiri, di luar cakupan Week 15 |

### R4 - Sertifikat pinning belum diterapkan

| Field | Isi |
|---|---|
| Likelihood | Rendah |
| Impact | Sedang |
| Kontrol | HTTPS wajib, cleartext ditolak, network security config eksplisit |
| Sisa risiko | Rendah-Sedang |
| Keputusan | **Diterima** |
| Alasan | Pinning tanpa rencana rotasi justru berbahaya: bila sertifikat berganti dan pin tidak diperbarui, seluruh pengguna kehilangan akses. Domain yang dipakai (JSONPlaceholder, reqres.in, Google API) bukan milik sendiri, sehingga mem-pin CA pihak ketiga melanggar pedoman modul |

### R5 - Kriptografi buatan sendiri

| Field | Isi |
|---|---|
| Likelihood | Rendah |
| Impact | Tinggi |
| Kontrol | Tidak ada implementasi kriptografi manual; seluruh enkripsi diserahkan ke Keystore/Keychain lewat `flutter_secure_storage` |
| Sisa risiko | Rendah |
| Keputusan | **Dimitigasi** |
| Alasan | Semakin sedikit kriptografi buatan sendiri, semakin kecil peluang kesalahan implementasi |

### R6 - Dependency usang atau tidak terpelihara

| Field | Isi |
|---|---|
| Likelihood | Sedang |
| Impact | Sedang |
| Kontrol | Versi dikunci di `pubspec.lock`, `flutter pub outdated` dijalankan, `flutter analyze --fatal-infos` bersih |
| Sisa risiko | Sedang |
| Keputusan | **Dimitigasi** |
| Alasan | 21 paket dilaporkan memiliki versi lebih baru, tetapi semuanya masih kompatibel dengan constraint. Peningkatan mayor ditunda karena dapat memutus API yang dipakai; dicatat sebagai pekerjaan lanjutan |

### R7 - Permission berlebih

| Field | Isi |
|---|---|
| Likelihood | Rendah |
| Impact | Rendah |
| Kontrol | Audit `aapt2 dump badging`: hanya `INTERNET`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`, dan permission Firebase/Analytics |
| Sisa risiko | Rendah |
| Keputusan | **Dimitigasi** |
| Alasan | Permission tambahan berasal dari Firebase Analytics dan tidak dapat dilepas tanpa mematikan fitur monitoring yang diminta Week 14 |

### R8 - Screenshot layar sensitif

| Field | Isi |
|---|---|
| Likelihood | Sedang |
| Impact | Sedang |
| Kontrol | `FLAG_SECURE` aktif hanya di layar Pengaturan AI melalui `SecureScreenScope` |
| Sisa risiko | Rendah |
| Keputusan | **Dimitigasi** |
| Alasan | FLAG_SECURE global akan menghalangi dokumentasi dan aksesibilitas; membatasinya pada layar berisiko adalah kompromi yang wajar |

## 3. Matriks Ringkas

| ID | Risiko | K | D | Status |
|:--:|---|:--:|:--:|---|
| R1 | Log bocor | Sedang | Tinggi | Dimitigasi |
| R2 | Firebase key | Tinggi | Rendah | Diterima |
| R3 | Otorisasi klien | Sedang | Tinggi | Diterima |
| R4 | Tanpa pinning | Rendah | Sedang | Diterima |
| R5 | Kripto sendiri | Rendah | Tinggi | Dimitigasi |
| R6 | Dependency usang | Sedang | Sedang | Dimitigasi |
| R7 | Permission berlebih | Rendah | Rendah | Dimitigasi |
| R8 | Screenshot sensitif | Sedang | Sedang | Dimitigasi |

## 4. Keputusan Menerima Risiko

Tiga risiko diterima secara sadar: **R2**, **R3**, dan **R4**. Ketiganya punya pola yang sama: perbaikan sejati berada di luar kendali kode aplikasi (console cloud, backend milik sendiri, atau CA milik sendiri). Menerima risiko di sini bukan berarti mengabaikannya; justifikasinya ditulis agar dapat dinilai dan ditinjau ulang ketika backend nyata tersedia.

## 5. Rencana Peninjauan Ulang

| Pemicu | Tindakan |
|---|---|
| Backend nyata tersedia | Terapkan otorisasi server (R3), evaluasi pinning (R4) |
| Akses Google Cloud Console diperoleh | Batasi API key per package + SHA-1, aktifkan App Check (R2) |
| Menjelang rilis publik | Naikkan dependency mayor (R6), tinjau ulang seluruh register |
| Ada laporan insiden | Perbarui register, tambah temuan baru, rotasi kredensial bila perlu |
