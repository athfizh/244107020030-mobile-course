# Threat Model - Minggu 15

**Nama:** Athaulla Hafizh  
**NIM:** 244107020030  
**Tanggal:** 30 November 2026  
**Aplikasi:** Campus Notify (project berjalan Week 1-14)

---

## 1. Aset yang Dilindungi

| ID | Aset | Lokasi | Sensitivitas |
|:--:|---|---|---|
| A1 | Access token & refresh token | `flutter_secure_storage` | Terbatas |
| A2 | API key Gemini | `flutter_secure_storage` | Terbatas |
| A3 | Catatan pribadi mahasiswa | SQLite lokal | Konfidensial |
| A4 | Riwayat percakapan AI | Memori + cache SharedPreferences | Konfidensial |
| A5 | Konfigurasi Firebase (`apiKey` klien) | `firebase_options.dart`, `google-services.json` | Internal |
| A6 | Telemetri Analytics & Crashlytics | Firebase Console | Internal |

## 2. Aktor dan Ancaman

| Aktor | Kemampuan | Contoh ancaman |
|---|---|---|
| Penyerang dengan akses fisik | Memegang perangkat tidak terkunci, bisa mencoba `adb backup` | Menyalin data aplikasi, membaca token |
| Penyerang di jaringan publik | Menyadap lalu lintas Wi-Fi | Man-in-the-middle, membaca payload |
| Malware di perangkat ter-*root* | Membaca `/data/data` dan memori proses | Mencuri token dari file atau RAM |
| Pihak ketiga rantai pasok | Menguasai paket dependensi | Paket usang atau berbahaya |
| Pengguna sah yang menyalahgunakan | Sudah login, mengubah request | IDOR, akses objek milik pengguna lain |
| Rekan tim / publik | Melihat repository publik | Membaca secret yang ter-commit |

## 3. Jalur Serangan

| Jalur | Risiko | Kontrol yang tersedia |
|---|---|---|
| Penyimpanan lokal | Token terbaca lewat file atau backup | Secure storage, `allowBackup=false` |
| Jaringan | Payload disadap atau diubah | HTTPS wajib, cleartext ditolak, network security config |
| Log | Token atau data pribadi tercetak di logcat | `SecureLog.redact`, log nonaktif di release |
| Clipboard & screenshot | Data sensitif tersalin atau tertangkap | `FLAG_SECURE` pada layar sensitif, tanpa tombol salin token |
| Binary | Kode dibongkar untuk mengambil kunci | Obfuscation, `--split-debug-info` |
| Repositori | Secret ikut ter-commit | `.gitignore`, pemindaian manual, tidak ada secret di kode |
| API | Otorisasi hilang atau IDOR | Validasi di server (di luar kendali klien) |

## 4. Pemetaan ke OWASP Mobile Top 10 (2024)

| Kode | Risiko | Status pada aplikasi | Kontrol / catatan |
|:--:|---|---|---|
| M1 | Improper Credential Usage | **Sebagian tertangani** | Token di secure storage; API key Gemini tidak pernah di kode. Firebase client key masih tertanam (SEC-004) |
| M2 | Inadequate Supply Chain | **Terpantau** | Dependensi dikunci di `pubspec.lock`, `flutter pub outdated` dijalankan |
| M3 | Insecure Authentication/Authorization | **Di luar kendali klien** | Guard rute di klien hanya UX; otorisasi wajib di server |
| M4 | Insufficient Input/Output Validation | **Sebagian** | Validasi judul catatan di Domain; validasi server belum ada karena backend tiruan |
| M5 | Insecure Communication | **Tertangani** | HTTPS, `usesCleartextTraffic=false`, network security config eksplisit |
| M6 | Inadequate Privacy Controls | **Tertangani** | Redaksi log, event Analytics hanya `screen_name`, cache ber-TTL |
| M7 | Insufficient Binary Protections | **Tertangani sebagian** | Release memakai `--obfuscate` dan `--split-debug-info` |
| M8 | Security Misconfiguration | **Tertangani** | `allowBackup=false`, tidak ada `debuggable` di release, permission minimal |
| M9 | Insecure Data Storage | **Tertangani** | Tidak ada token di SharedPreferences, dibuktikan lewat `run-as` |
| M10 | Insufficient Cryptography | **Tertangani** | Kriptografi diserahkan ke Keystore/Keychain, tanpa implementasi sendiri |

## 5. Tingkat Risiko Awal

Skala: kemungkinan (K) dan dampak (D), masing-masing Rendah/Sedang/Tinggi. Tingkat = kombinasi keduanya.

| ID | Aset | Ancaman | Kontrol saat ini | K | D | Tingkat awal |
|:--:|---|---|---|:--:|:--:|:--:|
| T1 | A1 Token | Dibaca dari penyimpanan tidak aman | Secure storage sejak Week 6 | Rendah | Tinggi | **Sedang** |
| T2 | A1 Token | Tercetak di log saat debugging | Redaksi log baru ditambahkan Week 15 | Sedang | Tinggi | **Tinggi** |
| T3 | A2 API key | Tertanam di kode atau log | Secure storage + header, tanpa log | Rendah | Tinggi | **Sedang** |
| T4 | A3 Catatan | Tersalin lewat `adb backup` | `allowBackup=false` baru aktif Week 15 | Sedang | Tinggi | **Tinggi** |
| T5 | A5 Firebase key | Diekstrak dari APK | Client key memang publik; dibatasi aturan API | Tinggi | Rendah | **Sedang** |
| T6 | Semua | Penyadapan jaringan | HTTPS + cleartext ditolak | Rendah | Tinggi | **Sedang** |
| T7 | A4 Chat | Data pribadi terkirim ke AI | `RedactSensitive` sejak Week 10 | Sedang | Sedang | **Sedang** |
| T8 | Binary | Reverse engineering | Obfuscation aktif Week 15 | Tinggi | Rendah | **Sedang** |
| T9 | A3 Catatan | Akses objek pengguna lain | Backend tiruan, belum ada otorisasi nyata | Sedang | Tinggi | **Tinggi** |

## 6. Prioritas Penanganan

1. **T2 dan T4** (Tinggi): keduanya bisa diperbaiki di klien minggu ini. Sudah dikerjakan.
2. **T9** (Tinggi): butuh backend nyata, di luar cakupan praktikum. Dicatat sebagai risiko diterima.
3. **T1, T3, T6, T7, T8** (Sedang): kontrol sudah ada, tinggal dipertahankan dan diuji ulang.
4. **T5** (Sedang): diterima dengan justifikasi karena Firebase client key memang dirancang publik; pembatasan dilakukan lewat aturan API di console, bukan dengan menyembunyikan key.
