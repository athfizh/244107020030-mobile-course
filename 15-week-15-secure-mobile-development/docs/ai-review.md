# AI Review Challenge - Minggu 15

**Nama:** Athaulla Hafizh  
**NIM:** 244107020030  
**Tanggal:** 30 November 2026

---

## 1. Tujuan

Menguji apakah AI dapat memetakan potongan kode ke OWASP Mobile Top 10 (2024)
secara berguna, lalu memverifikasi setiap temuannya secara manual. AI diposisikan
sebagai pemberi hipotesis, bukan pemberi vonis.

## 2. Prompt yang Digunakan

```text
Peran: reviewer keamanan aplikasi mobile.
Konteks: aplikasi Flutter, autentikasi JWT, Dio, penyimpanan lokal.
Tugas: petakan potongan kode berikut ke OWASP Mobile Top 10 (2024).
Untuk setiap temuan, berikan: kategori, alasan, dampak, bukti yang perlu diperiksa,
dan langkah verifikasi. Tandai ketidakpastian. Jangan mengarang API atau perilaku paket.

Kode (sudah disamarkan):
[DAPATKAN_POTONGAN_KODE_RELEVAN]
```

## 3. Potongan Kode yang Dikirim (Disamarkan)

Token, app ID, email, dan URL privat sudah dihapus sebelum dikirim.

```dart
// Sebelum hardening
const secureStorageInstance = FlutterSecureStorage();

class AuthRepositoryImpl implements AuthRepository {
  final FlutterSecureStorage _storage;
  late final Dio _dio;

  AuthRepositoryImpl({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage() {
    _dio = Dio(BaseOptions(baseUrl: 'https://<BASE_URL_REDACTED>'));
  }

  Future<Session> login({required String email, required String password}) async {
    final response = await _dio.post('/login',
        data: {'email': email, 'password': password});
    final rawToken = response.data['token'] as String? ?? 'mock-access';
    await _storage.write(key: 'access_token', value: rawToken);
    return Session(accessToken: rawToken, refreshToken: 'mock-refresh-$rawToken');
  }
}

// Pemakaian log
debugPrint('FRAME build=${timing.buildDuration.inMicroseconds}');
developer.log('Firebase tidak aktif', error: error, stackTrace: stack);
```

Manifest Android sebelum hardening:

```xml
<application android:label="<LABEL>" android:icon="@mipmap/ic_launcher">
```

## 4. Output Awal AI

AI memberi enam temuan:

| No | Kategori AI | Ringkas |
|:--:|---|---|
| 1 | M1 Improper Credential Usage | Token disimpan tanpa opsi enkripsi eksplisit; `FlutterSecureStorage()` polos dianggap tidak aman |
| 2 | M9 Insecure Data Storage | Klaim bahwa `flutter_secure_storage` tetap menulis plaintext bila `encryptedSharedPreferences` tidak diaktifkan |
| 3 | M5 Insecure Communication | Base URL di-hardcode, tidak ada network security config |
| 4 | M6 Inadequate Privacy Controls | `debugPrint` dan `developer.log` mencetak data mentah |
| 5 | M8 Security Misconfiguration | `allowBackup` tidak ditetapkan |
| 6 | M4 Insufficient Input Validation | Email dan password dikirim tanpa validasi klien |

AI juga mengusulkan mengganti `flutter_secure_storage` dengan enkripsi AES manual
berbasis `encrypt` package, dengan alasan "lebih terkontrol".

## 5. Verifikasi Manual

| No | Temuan AI | Verifikasi | Keputusan |
|:--:|---|---|---|
| 1 | `FlutterSecureStorage()` polos tidak aman | Cek dokumentasi paket 9.2.4 dan kode sumber plugin. Pada Android, plugin tetap memakai Keystore untuk membungkus kunci AES; opsi `encryptedSharedPreferences` hanya mengubah mekanisme penyimpanan, bukan menghilangkan enkripsi. | **Ditolak (false positive).** Tetap diganti ke `SecureTokenStore` untuk alasan struktur, bukan karena AI benar |
| 2 | Plaintext bila opsi tidak diaktifkan | Dibuktikan dengan `adb shell run-as` pada perangkat: isi `FlutterSecureStorage.xml` berupa ciphertext, dan pencarian plaintext token tidak menemukan apa pun | **Ditolak.** Klaim AI salah; bukti ada di `screenshots/Praktikum 2 - Secure Storage Terenkripsi.png` |
| 3 | Base URL hardcode + tanpa network config | Dicek di kode: benar, `baseUrl` ditulis langsung dan `res/xml/` belum ada | **Diterima.** Diperbaiki lewat `AppConfig` + `network_security_config.xml` (SEC-003) |
| 4 | Log mencetak data mentah | Dicek: `frame_timing_recorder.dart` memakai `debugPrint`, `monitoring.dart` memakai `developer.log` dengan `error` mentah | **Diterima.** Diperbaiki lewat `SecureLog` (SEC-001) |
| 5 | `allowBackup` tidak ditetapkan | Dicek di manifest: benar tidak ada | **Diterima.** Diperbaiki (SEC-002) |
| 6 | Email/password tanpa validasi klien | Dicek: halaman login memang tidak memvalidasi format email | **Ditolak untuk scope ini.** Validasi format email di klien hanya untuk UX; validasi keamanan wajib di server, dan server di sini tiruan. Dicatat sebagai risiko R3, bukan ditambal setengah-setengah di klien |
| 7 | Ganti ke enkripsi AES manual | Dicek: bertentangan dengan pedoman M10 dan dokumentasi paket | **Ditolak.** Kriptografi buatan sendiri menambah risiko, bukan mengurangi |

## 6. Temuan yang Tidak Disebut AI (False Negative)

| Temuan | Kategori | Catatan |
|---|---|---|
| Firebase client key tertanam di `firebase_options.dart` dan terbukti ada di `libapp.so` | M1 | AI tidak menyebut karena potongan kode Firebase tidak dikirim. Ditemukan lewat `strings` pada APK (SEC-004) |
| Screenshot layar Pengaturan AI tanpa proteksi | M8 | AI tidak menyebut; ditemukan lewat uji manual screenshot (SEC-006) |
| Release belum memakai obfuscation | M7 | AI tidak menyebut; ditemukan lewat pemeriksaan perintah build |

## 7. AI Verification Checklist

Sesuai daftar verifikasi pada jobsheet, dengan bukti konkret:

| No | Pertanyaan verifikasi | Hasil | Bukti |
|:--:|---|---|---|
| 1 | Apakah temuan merujuk kode yang benar-benar ada pada versi saat ini? | Ya, untuk temuan 3, 4, dan 5. Temuan 1 dan 2 merujuk perilaku paket, bukan kode aplikasi | `grep` pada `lib/core/frame_timing_recorder.dart` dan `lib/core/monitoring.dart`; `AndroidManifest.xml` |
| 2 | Apakah ada false positive akibat konteks yang tidak lengkap? | Ya, dua: temuan 1 dan 2 tentang secure storage | Isi `shared_prefs/FlutterSecureStorage.xml` berupa ciphertext; dokumentasi paket 9.2.4 |
| 3 | Apakah ada false negative yang tidak disebut AI? | Ya, tiga: Firebase key di binary, screenshot layar sensitif, build tanpa obfuscation | `strings libapp.so`, uji `screencap`, perintah `flutter build` |
| 4 | Apakah rekomendasi masih berlaku untuk versi paket yang digunakan? | Ya untuk `flutter_secure_storage` 9.2.4, `dio` 5.8.0, dan Flutter 3.47.2 | `pubspec.lock`; dokumentasi paket versi tersebut |
| 5 | Apakah perbaikan berpotensi menimbulkan risiko baru? | Ya, satu: `FLAG_SECURE` global mematikan seluruh screenshot. Diubah menjadi terarah pada layar sensitif | `lib/core/secure_screen.dart` |
| 6 | Apakah tersedia test, bukti reproduksi, atau dokumentasi resmi yang mendukung? | Ya: 16 unit test baru, bukti `run-as`, bukti `aapt2`, dan dokumentasi resmi Android/Flutter | `test/secure_log_test.dart`, `test/token_store_test.dart`, `test/app_config_test.dart` |

## 8. Ringkasan Keputusan

| Keputusan | Jumlah | Rincian |
|---|:--:|---|
| Diterima | 3 | SEC-001, SEC-002, SEC-003 |
| Ditolak (false positive) | 2 | Temuan 1 dan 2 tentang secure storage |
| Ditolak (di luar scope) | 1 | Validasi email di klien |
| Ditolak (berbahaya) | 1 | Enkripsi AES manual |
| Ditemukan sendiri | 3 | SEC-004, SEC-006, obfuscation |

## 9. Pelajaran

AI berguna untuk menyusun hipotesis cepat, tetapi dua dari enam temuannya salah
dengan tingkat keyakinan tinggi. Yang menyelamatkan bukan prompt yang lebih panjang,
melainkan bukti: dokumentasi paket, isi file pada perangkat, dan hasil `aapt2`.
Temuan paling serius (Firebase key di binary) justru tidak muncul dari AI, karena
konteks yang dikirim tidak mencakup berkas itu.

Karena itu, setiap temuan AI pada laporan ini punya kolom bukti. Temuan tanpa bukti
tidak masuk ke `security-review.md`.
