# Learning Journal - Semester Mobile Development

**Athaulla Hafizh | NIM: 244107020030**

---

## Minggu 15 - Secure Mobile Development

**Tanggal:** 30 November 2026

### Yang Dipelajari
- Prinsip "jangan mempercayai klien": otorisasi harus di server, data sensitif disimpan dengan mekanisme OS, dan setiap data di perangkat dianggap dapat dibaca pihak dengan akses fisik.
- OWASP Mobile Top 10 (2024) sebagai kerangka analisis, bukan daftar centang: M1 kredensial, M2 rantai pasok, M3 otorisasi, M4 validasi, M5 komunikasi, M6 privasi, M7 proteksi binary, M8 miskonfigurasi, M9 penyimpanan, M10 kriptografi.
- Threat modeling ringkas dengan empat pertanyaan: apa yang dilindungi, siapa yang menyalahgunakan, bagaimana jalur serangannya, kontrol apa yang tersedia.
- Antipola penyimpanan: SharedPreferences dan file biasa tidak layak untuk token, API key, atau data pribadi.
- `flutter_secure_storage` di atas Keystore/Keychain, dibungkus abstraksi agar mudah diuji dan diganti.
- Siklus hidup token: access pendek, refresh terlindungi dan dirotasi, pencabutan saat logout.
- Pemisahan konfigurasi dan secret; `--dart-define` adalah konfigurasi, bukan tempat rahasia.
- Hardening Android: `allowBackup=false`, `usesCleartextTraffic=false`, `networkSecurityConfig`, `FLAG_SECURE` terarah, obfuscation dan split debug info.
- Prinsip privasi: data minimization, klasifikasi data, dan bahaya kebocoran lewat log, screenshot, serta clipboard.

### Yang Dikerjakan
- [x] Menyusun `docs/threat-model.md` berisi 6 aset, 6 aktor, 7 jalur serangan, dan 9 risiko berprioritas.
- [x] Membuat `lib/core/secure_log.dart` untuk menyamarkan NIK, nomor HP, email, JWT, API key, dan parameter URL bertanda tangan.
- [x] Mengalihkan seluruh log aplikasi dari `debugPrint`/`developer.log` mentah ke `SecureLog`.
- [x] Membuat `lib/core/app_config.dart` sehingga base URL dan timeout berasal dari konfigurasi build.
- [x] Membuat `TokenStore` dan `SecureTokenStore`, lalu menghapus `secure_storage.dart` yang lama.
- [x] Menambahkan `res/xml/network_security_config.xml` dengan cleartext ditolak dan domain eksplisit.
- [x] Menutup backup pada manifest (`allowBackup=false`, `fullBackupContent=false`).
- [x] Menambahkan `FLAG_SECURE` terarah lewat `SecureScreenScope` dan MethodChannel `secure_screen`.
- [x] Membangun APK release dengan `--obfuscate --split-debug-info=build/symbols`.
- [x] Menyusun `docs/security-review.md` (6 temuan) dan `docs/risk-register.md` (8 risiko).
- [x] Menyusun `docs/ai-review.md` berisi prompt, output AI, verifikasi, dan keputusan.
- [x] Menulis 15 unit test baru untuk redaksi, siklus token, dan konfigurasi.
- [x] Membuktikan lewat `run-as` bahwa token tidak muncul sebagai plaintext di `shared_prefs`.

### Kendala & Solusi
- **Masalah:** `FLAG_SECURE` yang dipasang global membuat seluruh screenshot menjadi hitam, sehingga dokumentasi praktikum tidak mungkin diambil.
- **Solusi:** Memindahkan proteksi ke `SecureScreenScope` yang hanya aktif pada layar Pengaturan AI, lalu memakai MethodChannel untuk menyalakan dan mematikan flag. Ini juga praktik yang lebih tepat: proteksi hanya pada layar berisiko.
- **Masalah:** `adb shell run-as ... grep` gagal karena toolbox Android tidak menyediakan `grep` dengan regex.
- **Solusi:** Membaca seluruh isi `shared_prefs` lewat `cat`, lalu mencocokkan string di PowerShell. Hasilnya tetap sah dan bisa direproduksi.
- **Masalah:** `flutter_secure_storage` tetap memakai nama file `FlutterSecureStorage.xml` meski opsi `encryptedSharedPreferences` tidak dipakai, sehingga muncul keraguan apakah nilainya benar-benar terenkripsi.
- **Solusi:** Membuktikan langsung lewat `run-as`: nilai berupa ciphertext dan pencarian plaintext tidak menemukan apa pun. Klaim AI yang menyatakan sebaliknya ditolak berdasarkan bukti ini.
- **Masalah:** Analisis binary menemukan Firebase client key `AIza...` di `libapp.so`.
- **Solusi:** Tidak dihapus, karena key Firebase memang publik menurut desain. Dicatat sebagai SEC-004 dan risiko diterima R2, dengan mitigasi yang benar berada di Google Cloud Console.
- **Masalah:** `aapt2 dump badging` tidak tersedia di PATH.
- **Solusi:** Memakai path lengkap dari `build-tools` versi terbaru di Android SDK.

### Key Takeaway
> Keamanan yang tidak bisa dibuktikan hanyalah klaim. Yang membuat laporan ini bisa dipertanggungjawabkan bukan daftar rekomendasi, melainkan tiga hal: isi file pada perangkat yang dibaca lewat `run-as`, atribut manifest yang dibaca lewat `aapt2`, dan string yang ditemukan pada binary release. Dua temuan AI yang paling yakin justru salah, dan satu temuan paling serius justru tidak disebut AI sama sekali.
