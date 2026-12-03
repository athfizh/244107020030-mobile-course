# Minggu 15 Secure Mobile Development

**Nama:** Athaulla Hafizh  
**NIM:** 244107020030  

---

## Tujuan

Praktikum ini meninjau keamanan aplikasi Campus Notify secara sistematis, bukan menambah fitur. Fokusnya mencakup pemetaan risiko ke OWASP Mobile Top 10 (2024), penyimpanan token dan API key yang dikelola sistem operasi, pengelolaan konfigurasi tanpa menanam secret di kode, hardening konfigurasi Android dan jaringan, serta dokumentasi temuan yang dapat dipertanggungjawabkan. Keamanan diperlakukan sebagai properti sistem: muncul sejak perancangan, tercermin pada kode dan konfigurasi, diuji secara negatif, lalu dicatat.

---

## Ruang Lingkup

Yang ditinjau: kode `lib/`, konfigurasi `android/`, dependensi `pubspec.yaml`, dan artefak `app-release.apk`. Yang **tidak** ditinjau: backend, aturan keamanan Firebase Console, dan perangkat iOS.

Seluruh pengujian dilakukan pada aplikasi dan emulator milik sendiri. Tidak ada data pribadi asli, tidak ada kredensial produksi, dan tidak ada pemindaian layanan pihak lain. Nilai contoh pada layar demonstrasi sengaja sintetis (misalnya NIK `0000000000000000`) agar screenshot tidak memuat data pribadi nyata.

---

## Fitur Utama

| Fitur | Keterangan |
|---|---|
| Threat Model | `docs/threat-model.md` memuat 6 aset, 6 aktor, 7 jalur serangan, dan 9 risiko berprioritas |
| Security Review | `docs/security-review.md` memuat 6 temuan dengan bukti, dampak, mitigasi, dan status |
| Risk Register | `docs/risk-register.md` memuat 8 risiko, termasuk 3 risiko yang diterima dengan justifikasi |
| Secure Token Store | `TokenStore` + `SecureTokenStore` di atas Keystore/Keychain, tanpa fallback ke SharedPreferences |
| Secure Log | `SecureLog.redact` menyamarkan NIK, nomor HP, email, JWT, API key, dan parameter URL bertanda tangan |
| Konfigurasi Eksplisit | `AppConfig` membaca `API_BASE_URL` dari `--dart-define`; tidak ada secret di dalamnya |
| Network Security Config | `cleartextTrafficPermitted="false"` dengan daftar domain eksplisit |
| Hardening Manifest | `allowBackup=false`, `fullBackupContent=false`, `usesCleartextTraffic=false` |
| FLAG_SECURE Terarah | Proteksi layar hanya di layar Pengaturan AI, bukan global |
| Build Release Terobfuscate | `--obfuscate --split-debug-info=build/symbols` |
| Pusat Keamanan | Halaman bukti: status storage, hasil redaksi log, inventaris konfigurasi, kontrol OWASP |

---

## Stack Teknologi
1. Bahasa Dart 3.13.2
2. Framework Flutter SDK 3.47.2
3. Package `flutter_riverpod` 2.6.1, `go_router` 14.8.1, `dio` 5.8.0, `flutter_secure_storage` 9.2.4, `sqflite` 2.4.4, `path` 1.9.1, `intl` 0.20.3, `http` 1.2.0, `shared_preferences` 2.5.5
4. Firebase `firebase_core` 5.1.0, `firebase_analytics` 13.1.0, `firebase_crashlytics` 6.1.0
5. Tools Android Studio, Git, Flutter CLI, `adb`, `aapt2`
6. Perangkat: Emulator Pixel 8, Android 17 (API 37), x86_64, 1080x2400

---

## Cara Menjalankan
```bash
cd 15-week-15-secure-mobile-development

flutter pub get

flutter analyze --fatal-infos

flutter test

flutter build apk --release --obfuscate --split-debug-info=build/symbols
```

Pemeriksaan bukti keamanan:
```bash
# 1. Token tidak boleh muncul sebagai plaintext di shared_prefs
adb shell run-as com.example.week6_auth_fcm cat shared_prefs/FlutterSecureStorage.xml

# 2. Manifest release harus menutup backup dan cleartext
aapt2 dump xmltree build/app/outputs/flutter-apk/app-release.apk --file AndroidManifest.xml

# 3. Cari string sensitif pada binary
strings libapp.so | findstr /C:"AIza" /C:"PRIVATE KEY"
```

Keterangan konfigurasi:
1. `applicationId` tetap `com.example.week6_auth_fcm` agar konfigurasi Firebase yang sudah terdaftar berlaku.
2. `namespace` Android diganti menjadi `com.example.week15_secure` sehingga kode Kotlin memakai paket Week 15.
3. Versi dinaikkan ke `1.3.0+4`.
4. Folder `android/` tidak di-commit; jalankan `flutter create . --platforms=android` bila clone baru.

---

## Hasil yang Dicapai

Empat perbaikan nyata diterapkan dan diverifikasi: redaksi log (SEC-001), penutupan backup (SEC-002), konfigurasi jaringan eksplisit (SEC-003), dan proteksi layar sensitif (SEC-006). Satu temuan baru ditemukan lewat analisis binary: Firebase client key tertanam di `libapp.so` (SEC-004), dicatat sebagai risiko diterima karena key tersebut memang publik menurut desain Firebase. Satu kontrol diverifikasi aman lewat `run-as`: token benar-benar tidak muncul sebagai plaintext di SharedPreferences (SEC-005).

Build release terobfuscate menghasilkan APK 49,20 MB dengan SHA-256 `CAD72C6D1EA80EC2B1D512595B5FB37904E6C3361186E472F8BDE4469060EBD8`, dan folder symbol tersimpan untuk membaca stack trace produksi. Seluruh 81 tes lulus, `flutter analyze --fatal-infos` bersih, dan format nol perubahan.

---

## Artefak dan Versi

| Item | Nilai |
|---|---|
| Versi aplikasi | `1.3.0` |
| Build number | `4` |
| APK release | 49,20 MB |
| SHA-256 APK | `CAD72C6D1EA80EC2B1D512595B5FB37904E6C3361186E472F8BDE4469060EBD8` |
| Obfuscation | `--obfuscate --split-debug-info=build/symbols` |
| Symbol | `app.android-arm.symbols`, `app.android-arm64.symbols`, `app.android-x64.symbols` |
| Perangkat uji | Pixel 8, Android 17 (API 37) |

Artefak build tidak di-commit. Symbol juga tidak di-commit karena hanya dipakai untuk membaca stack trace produksi.

---

## Pemetaan OWASP Mobile Top 10 (2024)

| Kode | Risiko | Status | Kontrol |
|:--:|---|---|---|
| M1 | Improper Credential Usage | Sebagian tertangani | Token dan API key di secure storage; Firebase client key diterima sebagai risiko (R2) |
| M2 | Inadequate Supply Chain | Terpantau | `pubspec.lock` mengunci versi, `flutter pub outdated` dijalankan |
| M3 | Insecure Auth/Authorization | Di luar kendali klien | Guard rute hanya UX; otorisasi wajib di server (R3) |
| M4 | Input/Output Validation | Sebagian | Validasi judul catatan di Domain; validasi server belum ada |
| M5 | Insecure Communication | Tertangani | HTTPS, cleartext ditolak, network security config eksplisit |
| M6 | Inadequate Privacy Controls | Tertangani | Redaksi log, Analytics hanya `screen_name`, cache ber-TTL |
| M7 | Insufficient Binary Protections | Tertangani sebagian | Obfuscation + split debug info |
| M8 | Security Misconfiguration | Tertangani | `allowBackup=false`, tanpa `debuggable`, FLAG_SECURE terarah |
| M9 | Insecure Data Storage | Tertangani | Tidak ada token di SharedPreferences, dibuktikan `run-as` |
| M10 | Insufficient Cryptography | Tertangani | Kriptografi diserahkan ke Keystore/Keychain |

---

## Tahapan Praktikum

### Praktikum 1: Inventaris Aset dan Threat Model
<img src="screenshots/Praktikum 1 - Halaman Home Week 15.png" width="250" alt="Home Week 15"> <img src="screenshots/Praktikum 1 - Pusat Keamanan Status Storage.png" width="250" alt="Pusat Keamanan">

> **Keterangan gambar**
> - Halaman Home menambahkan pintu masuk **Pusat Keamanan** tanpa mengubah alur utama aplikasi.
> - Pusat Keamanan menampilkan status penyimpanan sebagai ada/tidak, bukan isi token. Access dan refresh token berstatus tersimpan, API key Gemini belum ada.
> - Threat model lengkap ada di [`docs/threat-model.md`](docs/threat-model.md): 6 aset, 6 aktor, 7 jalur serangan, 9 risiko.

<img src="screenshots/Praktikum 1 - Kontrol OWASP Aktif.png" width="250" alt="Kontrol OWASP">

> **Keterangan gambar**
> - Daftar kontrol aktif dipetakan langsung ke kode OWASP M1, M5, M6, M8, M9, dan M10.
> - Hasil penyamaran log ditampilkan langsung di layar: NIK, nomor HP, email, dan JWT berubah menjadi penanda. Nilai contoh sengaja sintetis (semua nol) agar screenshot tidak memuat data pribadi nyata.
> - Inventaris konfigurasi menegaskan bahwa `--dart-define` hanya berisi konfigurasi, bukan rahasia.

### Praktikum 2: Secure Storage dan Siklus Hidup Token
<img src="screenshots/Praktikum 2 - Demo SharedPreferences Terbaca.png" width="600" alt="SharedPreferences Terbaca">

> **Keterangan gambar**
> - Demonstrasi memakai build debug milik sendiri dan `adb shell run-as`.
> - File preferensi biasa menampilkan nilai `DEMO-PLAINTEXT-TOKEN-123` apa adanya.
> - Inilah antipola yang dilarang untuk token, API key, dan data pribadi. File demo dihapus setelah bukti diambil.

<img src="screenshots/Praktikum 2 - Secure Storage Terenkripsi.png" width="600" alt="Secure Storage Terenkripsi">

> **Keterangan gambar**
> - `FlutterSecureStorage.xml` menampilkan nama kunci ber-prefix base64 dan nilai berupa ciphertext.
> - Pencarian plaintext token di seluruh `shared_prefs` tidak menemukan apa pun.
> - Pembanding ini membuktikan token benar-benar tidak berada di penyimpanan tidak aman (SEC-005).

### Praktikum 3: Hardening Build dan Verifikasi Manifest
<img src="screenshots/Praktikum 3 - Build Release Obfuscated.png" width="600" alt="Build Release Obfuscated">

> **Keterangan gambar**
> - Build release memakai `--obfuscate` dan `--split-debug-info`, menghasilkan APK 49,20 MB.
> - Folder `build/symbols` berisi tiga berkas symbol untuk membaca stack trace produksi.
> - Pencarian string pada `libapp.so` menemukan Firebase client key (SEC-004) tetapi tidak menemukan private key, password, maupun token JWT.

<img src="screenshots/Praktikum 3 - Verifikasi Manifest Release.png" width="600" alt="Verifikasi Manifest">

> **Keterangan gambar**
> - `aapt2 dump badging` menunjukkan permission hanya sebatas kebutuhan Firebase dan Analytics.
> - `aapt2 dump xmltree` membuktikan `allowBackup=false`, `usesCleartextTraffic=false`, dan `networkSecurityConfig` terpasang.
> - `android:debuggable` tidak muncul pada build release.

### Refactoring & Testing
<img src="screenshots/Refactoring - Flutter Analyze dan Test.png" width="600" alt="Analyze dan Test"> <img src="screenshots/Praktikum 3 - Hasil Flutter Test.png" width="400" alt="Hasil Test">
<br><img src="screenshots/Refactoring - Hasil Flutter Format.png" width="500" alt="Hasil Format">

> **Keterangan gambar**
> - `flutter analyze --fatal-infos` bersih tanpa satu pun isu.
> - Seluruh 81 tes lulus, termasuk 15 tes baru untuk redaksi log, siklus token, dan konfigurasi.
> - `dart format` melaporkan nol file berubah.

---

## Catatan Implementasi

| Berkas | Peran |
|---|---|
| `lib/core/secure_log.dart` | Redaksi NIK, nomor HP, email, JWT, API key, parameter URL; log nonaktif di release |
| `lib/core/app_config.dart` | Konfigurasi build (`API_BASE_URL`, timeout) tanpa rahasia |
| `lib/core/secure_screen.dart` | MethodChannel `FLAG_SECURE` untuk layar sensitif |
| `lib/features/auth/data/token_store.dart` | Kontrak `TokenStore` + implementasi `SecureTokenStore` |
| `lib/features/security/presentation/pages/security_center_page.dart` | Halaman bukti hardening |
| `android/app/src/main/res/xml/network_security_config.xml` | Cleartext ditolak, domain eksplisit |
| `android/app/src/main/AndroidManifest.xml` | `allowBackup=false`, `usesCleartextTraffic=false` |
| `android/app/src/main/kotlin/.../MainActivity.kt` | MethodChannel `secure_screen` |
| `docs/threat-model.md` | Aset, ancaman, kontrol, tingkat risiko awal |
| `docs/security-review.md` | Enam temuan dengan bukti dan status |
| `docs/risk-register.md` | Delapan risiko, termasuk yang diterima |
| `docs/ai-review.md` | Prompt, output AI, verifikasi, keputusan |

Alur penyimpanan token:

```text
Login
  -> AuthRepositoryImpl.login()
       -> POST /login (HTTPS)
       -> SecureTokenStore.save(access, refresh)
            -> FlutterSecureStorage (Keystore/Keychain)
  -> Tidak ada penulisan ke SharedPreferences
  -> Tidak ada pencetakan token ke log
```

---

## Risiko dan Keterbatasan

1. **Otorisasi hanya di klien.** Backend yang dipakai adalah layanan publik pihak ketiga, sehingga tidak ada kontrol otorisasi per pengguna. Ini risiko diterima (R3), bukan diabaikan.
2. **Firebase client key tertanam.** Ditemukan di `libapp.so` dan diterima (R2) karena key tersebut memang publik menurut desain Firebase. Pembatasan harus lewat Google Cloud Console, di luar cakupan praktikum.
3. **Sertifikat pinning belum diterapkan.** Domain yang dipakai bukan milik sendiri, dan pinning tanpa rencana rotasi berisiko memutus akses (R4).
4. **Permission tambahan dari Firebase.** `AD_ID` dan permission Analytics berasal dari dependensi, tidak dapat dilepas tanpa mematikan monitoring Week 14.
5. **Pengujian pada emulator.** Uji `run-as` dan `FLAG_SECURE` dilakukan pada emulator yang dikendalikan sendiri, bukan perangkat ter-*root* nyata.

---

## Kesesuaian Deliverable Modul

| Tuntutan jobsheet | Bukti di repository | Status |
|---|---|---|
| `README.md` menjelaskan tujuan, ruang lingkup, ringkasan hasil | Bagian Tujuan, Ruang Lingkup, Hasil yang Dicapai | Terpenuhi |
| `docs/threat-model.md` berisi aset, ancaman, kontrol, tingkat risiko awal | 6 aset, 6 aktor, 7 jalur serangan, 9 risiko berprioritas | Terpenuhi |
| `docs/security-review.md` berisi temuan, bukti, dampak, mitigasi, status | 6 temuan (SEC-001 sampai SEC-006) dengan format field modul | Terpenuhi |
| `docs/risk-register.md` berisi risiko sisa dan keputusan menerima risiko | 8 risiko (R1-R8), 3 diterima dengan justifikasi dan pemicu tinjauan ulang | Terpenuhi |
| Minimal 3 perbaikan nyata pada kode/konfigurasi | SEC-001 redaksi log, SEC-002 backup, SEC-003 network config, SEC-006 FLAG_SECURE | Terpenuhi (4) |
| Setiap perbaikan disertai bukti sebelum/sesudah dan cara verifikasi | Tabel bukti pada `security-review.md` + screenshot before/after | Terpenuhi |
| Risiko yang diterima dijelaskan alasannya | R2, R3, R4 pada `risk-register.md` bagian 4 | Terpenuhi |
| Test atau bukti verifikasi untuk perbaikan berprioritas tinggi | 8 tes `secure_log_test.dart`, 4 tes `token_store_test.dart`, 4 tes `app_config_test.dart`, bukti `aapt2` dan `run-as` | Terpenuhi |
| `screenshots/` berisi bukti yang telah disamarkan | 10 screenshot; nilai contoh sintetis, key tampil tersamar | Terpenuhi |
| Tidak menyertakan token, kredensial, atau data pribadi | Pemindaian `git grep` pada repo bersih; nilai demo sintetis | Terpenuhi |
| Dokumentasikan alternatif bila layanan/perangkat tidak tersedia | Bagian Risiko dan Keterbatasan nomor 1-5 | Terpenuhi |
| Tidak membuat bukti yang tidak benar-benar dijalankan | Semua angka berasal dari perintah yang dijalankan pada emulator dan APK nyata | Terpenuhi |

---

## AI Prompt Challenge

Prompt, potongan kode yang sudah disamarkan, output awal AI, tabel verifikasi, temuan yang tidak disebut AI, dan ringkasan keputusan dicatat lengkap di [`docs/ai-review.md`](docs/ai-review.md).

### Ringkasan Saran AI dan Keputusan

| Saran AI | Keputusan | Alasan Teknis |
|---|---|---|
| `FlutterSecureStorage()` polos tidak aman | **Ditolak** | Dokumentasi paket 9.2.4: plugin tetap memakai Keystore untuk membungkus kunci AES |
| Secure storage menulis plaintext tanpa `encryptedSharedPreferences` | **Ditolak** | Dibuktikan `run-as`: isi file berupa ciphertext, tidak ada plaintext |
| Base URL hardcode dan tanpa network config | **Diterima** | Benar; diperbaiki lewat `AppConfig` dan `network_security_config.xml` |
| Log mencetak data mentah | **Diterima** | Benar; diperbaiki lewat `SecureLog` |
| `allowBackup` tidak ditetapkan | **Diterima** | Benar; diperbaiki di manifest |
| Validasi email/password di klien | **Ditolak untuk scope ini** | Validasi keamanan wajib di server; server di sini tiruan (R3) |
| Ganti ke enkripsi AES manual | **Ditolak** | Bertentangan dengan M10; kriptografi buatan sendiri menambah risiko |

AI juga melewatkan tiga temuan yang ditemukan manual: Firebase key di binary (SEC-004), screenshot layar sensitif (SEC-006), dan build tanpa obfuscation. Semua dicatat di `docs/ai-review.md`.

---

## Refleksi

**1. Risiko keamanan apa yang paling berdampak pada aplikasi Anda dan mengapa?**

Risiko yang paling berdampak adalah **otorisasi yang hanya berada di klien** (R3). Aplikasi menyimpan token dengan aman dan menolak cleartext, tetapi semua keputusan "siapa boleh mengakses apa" masih bergantung pada backend tiruan yang tidak memeriksa kepemilikan objek. Penyerang yang sudah login bisa mengubah ID pada request dan membaca data pengguna lain bila backend nyata tidak memvalidasi. Ini lebih berbahaya daripada token bocor, karena kebocoran token hanya mengenai satu pengguna, sedangkan otorisasi yang hilang mengenai semua pengguna sekaligus.

**2. Kontrol mana yang gagal atau belum ada, dan bagaimana Anda memprioritaskan perbaikannya?**

Kontrol yang benar-benar gagal ada dua: log mentah (SEC-001) dan backup terbuka (SEC-002). Keduanya berprioritas tinggi karena bisa dieksploitasi tanpa perangkat ter-*root* dan tanpa membongkar APK. Saya urutkan berdasarkan kemudahan eksploitasi dikali dampak: log dan backup lebih dulu karena cukup dengan `adb`, lalu konfigurasi jaringan (SEC-003), lalu proteksi layar (SEC-006). Firebase key (SEC-004) sengaja ditunda karena perbaikannya bukan di kode.

**3. Bagian mana dari hasil AI yang Anda tolak setelah verifikasi, dan apa alasannya?**

Saya menolak dua temuan AI yang paling yakin: klaim bahwa `flutter_secure_storage` menulis plaintext tanpa opsi tambahan, dan usulan mengganti ke enkripsi AES manual. Yang pertama dibantah dengan membaca file pada perangkat lewat `run-as`; isinya ciphertext. Yang kedua ditolak karena bertentangan dengan M10 dan pedoman paket: kriptografi buatan sendiri memindahkan risiko dari library yang teruji ke kode yang belum teruji.

**4. Risiko sisa apa yang Anda terima, dan dengan justifikasi apa?**

Tiga risiko diterima: R2 (Firebase client key), R3 (otorisasi klien), dan R4 (tanpa pinning). Ketiganya punya pola sama: perbaikan sejati berada di luar kode aplikasi. R2 butuh akses Google Cloud Console untuk membatasi key per package dan SHA-1. R3 butuh backend milik sendiri. R4 butuh CA milik sendiri dan rencana rotasi; mem-pin CA pihak ketiga justru melanggar pedoman modul dan berisiko memutus akses saat sertifikat berganti. Menerima risiko di sini berarti mencatatnya eksplisit beserta pemicu peninjauan ulang, bukan melupakannya.

---

## Referensi

- [Codelab Minggu 15: Secure Mobile Development](https://jti-polinema.github.io/flutter-codelab/15-minggu-15-secure-mobile-development/index.html)
- [Slide Minggu 15: Secure Mobile Development](https://jti-polinema.github.io/flutter-codelab/00-slides/Week_15_Secure_Mobile_Development.html)
- [OWASP Mobile Top 10](https://owasp.org/www-project-mobile-top-10/)
- [OWASP MASVS](https://mas.owasp.org/MASVS/)
- [OWASP MASTG](https://mas.owasp.org/MASTG/)
- [Flutter: Security](https://docs.flutter.dev/security)
- [flutter_secure_storage package](https://pub.dev/packages/flutter_secure_storage)
- [Android: Network security configuration](https://developer.android.com/privacy-and-security/security-config)
- [UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi](https://peraturan.bpk.go.id/Details/229798/uu-no-27-tahun-2022)
- [MobSF: Mobile Security Framework](https://github.com/MobSF/Mobile-Security-Framework-MobSF)
