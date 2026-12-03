# Security Review - Minggu 15

**Nama:** Athaulla Hafizh  
**NIM:** 244107020030  
**Tanggal:** 30 November 2026  
**Build yang ditinjau:** `1.3.0+4`, APK release terobfuscate  
**SHA-256 APK:** `CAD72C6D1EA80EC2B1D512595B5FB37904E6C3361186E472F8BDE4469060EBD8`

---

## 1. Ruang Lingkup

Yang ditinjau: kode `lib/`, konfigurasi `android/`, dependensi `pubspec.yaml`, dan artefak `app-release.apk`. Yang **tidak** ditinjau: backend, Firebase Console security rules, dan perangkat iOS.

Batas etika: seluruh pengujian dilakukan pada aplikasi dan emulator milik sendiri. Tidak ada data pribadi asli, tidak ada kredensial produksi, dan tidak ada pemindaian layanan pihak lain.

## 2. Metode

| Langkah | Alat | Hasil |
|---|---|---|
| Inventaris | `grep` aset, endpoint, permission | Lihat `threat-model.md` |
| Review statis | `flutter analyze --fatal-infos`, `grep` pola sensitif | Bersih setelah perbaikan |
| Review konfigurasi | Baca `AndroidManifest.xml`, `network_security_config.xml` | Diperbaiki (SEC-002, SEC-003) |
| Uji dinamis | `adb shell run-as`, `screencap` | Dibuktikan (SEC-001, SEC-005) |
| Analisis binary | `flutter build apk --release --obfuscate`, `strings libapp.so` | Ditemukan SEC-004 |
| Uji regresi | `flutter test` (81 tes) | Lulus |

## 3. Daftar Temuan

### SEC-001 - Log berpotensi memuat token dan data pribadi

| Field | Isi |
|---|---|
| **Temuan** | Sebelum Week 15, beberapa bagian kode memakai `debugPrint`/`developer.log` tanpa penyaringan. Nilai yang lewat bisa memuat token, email, atau URL bertanda tangan. |
| **Bukti** | `lib/core/frame_timing_recorder.dart` memakai `debugPrint` langsung. `monitoring.dart` memakai `developer.log` dengan `error` mentah. |
| **Dampak** | Token atau data pribadi terbaca pada `adb logcat`, screenshot debug, atau laporan bug. |
| **Kemungkinan** | Sedang. |
| **Severity** | Tinggi. |
| **Mitigasi** | Menambahkan `lib/core/secure_log.dart` dengan `SecureLog.redact` (NIK, nomor HP, email, JWT, API key, parameter URL bertanda tangan). Seluruh log dialihkan ke `SecureLog`, dan log dinonaktifkan pada release. |
| **Verifikasi** | 8 unit test pada `test/secure_log_test.dart`; halaman Pusat Keamanan menampilkan hasil redaksi langsung dengan nilai contoh sintetis (NIK `0000000000000000`, email `demo@example.com`). |
| **Status** | **Diperbaiki.** |

### SEC-002 - Backup aplikasi terbuka

| Field | Isi |
|---|---|
| **Temuan** | `AndroidManifest.xml` tidak menetapkan `android:allowBackup`, sehingga data aplikasi dapat disalin lewat `adb backup` pada perangkat yang mengizinkannya. |
| **Bukti** | Manifest sebelum perbaikan hanya berisi `label`, `name`, dan `icon`. |
| **Dampak** | SQLite catatan dan preferensi bisa tersalin keluar perangkat. |
| **Kemungkinan** | Sedang. |
| **Severity** | Tinggi. |
| **Mitigasi** | `android:allowBackup="false"` dan `android:fullBackupContent="false"`. |
| **Verifikasi** | `aapt2 dump xmltree app-release.apk --file AndroidManifest.xml` menampilkan `allowBackup=false`. |
| **Status** | **Diperbaiki.** |

### SEC-003 - Konfigurasi jaringan tidak eksplisit

| Field | Isi |
|---|---|
| **Temuan** | Tidak ada `networkSecurityConfig`, sehingga cleartext bergantung pada default platform dan domain yang dipercaya tidak dideklarasikan. |
| **Bukti** | Folder `res/xml/` tidak ada sebelum Week 15. |
| **Dampak** | Risiko downgrade ke HTTP bila ada kesalahan konfigurasi di kemudian hari. |
| **Kemungkinan** | Rendah. |
| **Severity** | Tinggi. |
| **Mitigasi** | Menambahkan `res/xml/network_security_config.xml` dengan `cleartextTrafficPermitted="false"` dan daftar domain eksplisit. Manifest memakai `android:usesCleartextTraffic="false"` dan menunjuk file tersebut. |
| **Verifikasi** | `aapt2 dump xmltree` menampilkan `usesCleartextTraffic=false` dan `networkSecurityConfig=@0x7f110000`. |
| **Status** | **Diperbaiki.** |

### SEC-004 - Firebase client key tertanam di binary

| Field | Isi |
|---|---|
| **Temuan** | `firebase_options.dart` memuat `apiKey: 'AIzaSy...[MASKED]'` yang ikut terkompilasi ke `libapp.so`. |
| **Bukti** | Pencarian string pada `libapp.so` dari APK release menemukan `AIzaSy...Mz5EqM` (disamarkan di sini; nilai penuh ada pada APK, bukan pada dokumen). |
| **Dampak** | Key dapat diekstrak siapa pun yang memegang APK. Jika aturan API Firebase longgar, kuota dapat disalahgunakan. |
| **Kemungkinan** | Tinggi (key memang selalu ada di APK Firebase). |
| **Severity** | Rendah-Sedang. |
| **Mitigasi** | **Diterima dengan justifikasi.** Firebase client key bukan rahasia server; ia memang harus ada di klien. Pengamanan yang benar adalah membatasi API key di Google Cloud Console (batasi per package name + SHA-1 sertifikat, batasi API yang boleh dipakai) dan menegakkan App Check. Keduanya butuh akses console dan tidak dapat dikerjakan dari kode. Sudah dicatat pada `risk-register.md` sebagai R2. |
| **Verifikasi** | String key memang muncul, dan tidak ada `PRIVATE KEY`, password, atau token JWT di dalam APK. |
| **Status** | **Diterima (risiko sisa terdokumentasi).** |

### SEC-005 - Token berpotensi tersimpan di penyimpanan tidak aman

| Field | Isi |
|---|---|
| **Temuan** | Perlu dibuktikan bahwa token benar-benar tidak berada di SharedPreferences biasa. |
| **Bukti** | `adb shell run-as ... cat shared_prefs/FlutterSecureStorage.xml` menampilkan ciphertext. Pencarian string `probe-access-token-week15` pada seluruh `shared_prefs` tidak menemukan apa pun. Sebagai pembanding, file `demo_plain_prefs.xml` buatan sendiri terbaca plaintext. |
| **Dampak** | Bila token di SharedPreferences, penyerang dengan akses file dapat mengambil alih sesi. |
| **Kemungkinan** | Rendah setelah perbaikan Week 6. |
| **Severity** | Tinggi bila terjadi. |
| **Mitigasi** | `SecureTokenStore` di atas `flutter_secure_storage` (Keystore/Keychain), tanpa fallback ke SharedPreferences. |
| **Verifikasi** | Bukti `run-as` pada `screenshots/Praktikum 2 - Demo SharedPreferences Terbaca.png` dan `screenshots/Praktikum 2 - Secure Storage Terenkripsi.png`. |
| **Status** | **Terverifikasi aman.** |

### SEC-006 - Screenshot layar sensitif

| Field | Isi |
|---|---|
| **Temuan** | Layar Pengaturan AI menampilkan API key. Tanpa proteksi, isi layar bisa tertangkap screenshot atau screen record. |
| **Bukti** | Sebelum perbaikan tidak ada `FLAG_SECURE`. |
| **Dampak** | Kebocoran API key lewat tangkapan layar atau aplikasi perekam. |
| **Kemungkinan** | Sedang. |
| **Severity** | Sedang. |
| **Mitigasi** | `SecureScreenScope` + MethodChannel `secure_screen` menyalakan `FLAG_SECURE` hanya pada layar Pengaturan AI. Key tetap ditampilkan tersamar (`AQ.A...ueng`). |
| **Verifikasi** | Uji manual: screenshot layar Pengaturan AI menjadi hitam, sedangkan layar biasa tetap dapat ditangkap untuk dokumentasi. |
| **Status** | **Diperbaiki.** |

## 4. Ringkasan Status

| ID | Severity | Status |
|:--:|---|---|
| SEC-001 | Tinggi | Diperbaiki |
| SEC-002 | Tinggi | Diperbaiki |
| SEC-003 | Tinggi | Diperbaiki |
| SEC-004 | Rendah-Sedang | Diterima (R2) |
| SEC-005 | Tinggi | Terverifikasi aman |
| SEC-006 | Sedang | Diperbaiki |

Minimal tiga perbaikan nyata terpenuhi: SEC-001, SEC-002, SEC-003, dan SEC-006 (empat perbaikan).

## 5. Pemeriksaan Mesin

```text
PS> flutter analyze --fatal-infos
No issues found!

PS> dart format --set-exit-if-changed lib test
Formatted 61 files (0 changed)

PS> flutter test
00:03 +81: All tests passed!
```

## 6. Temuan yang Tidak Dapat Ditutup dari Kode

| Temuan | Alasan |
|---|---|
| Otorisasi server (M3) | Backend masih tiruan; kontrol nyata harus di server |
| Firebase API key restriction | Butuh akses Google Cloud Console |
| Sertifikat pinning | Butuh CA milik domain nyata dan rencana rotasi; risiko operasional lebih besar dari manfaat pada backend tiruan |
| Symbol native Crashlytics | Butuh unggah symbol lewat Gradle plugin dengan kredensial |

Semua dicatat sebagai risiko diterima pada `risk-register.md`, bukan diabaikan.
