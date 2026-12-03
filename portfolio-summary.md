# Portfolio Summary — 16 Minggu Mobile Development
**Athaulla Hafizh | NIM: 244107020030**  
**Program Studi:** Teknik Informatika  
**Mata Kuliah:** Pemrograman Mobile

---

## Progress Overview

| Minggu | Topik | Status | Link |
|--------|-------|--------|------|
| 01 | Mobile Development Ecosystem & Flutter Refresh | ✅ Selesai | [Folder](01-week-1-mobile-development-ecosystem-flutter-refresh/) |
| 02 | Declarative UI & Responsive Design | ✅ Selesai | [Folder](02-week-2-declarative-ui-responsive-design/) |
| 03 | Navigation & State Management | ✅ Selesai | [Folder](03-week-3-navigation-state-management/) |
| 04 | Networking & REST API | ✅ Selesai | [Folder](04-week-4-networking-rest-api/) |
| 05 | Local Storage & Offline First | ✅ Selesai | [Folder](05-week-5-local-storage-offline-first/) |
| 06 | Authentication, Security & FCM | ✅ Selesai | [Folder](06-week-6-authentication-security-fcm/) |
| 07 | Clean Architecture | ✅ Selesai | [Folder](07-week-7-clean-architecture/) |
| 08 | Mid-Project Review | ✅ Selesai | [Folder](08-week-8-mid-project-review/) |
| 09 | AI-Assisted Development | ✅ Selesai | [Folder](09-week-9-ai-assisted-development/) |
| 10 | AI Feature Integration | ✅ Selesai | [Folder](10-week-10-ai-feature-integration/) |
| 11 | Performance Optimization | ✅ Selesai | [Folder](11-week-11-performance-optimization/) |
| 12 | Testing & Quality Assurance | ✅ Selesai | [Folder](12-week-12-testing-quality-assurance/) |
| 13 | CI/CD Automation | ✅ Selesai | [Folder](13-week-13-ci-cd-automation/) |
| 14 | Deployment & Monitoring | ✅ Selesai | [Folder](14-week-14-deployment-monitoring/) |
| 15 | Secure Mobile Development | ✅ Selesai | [Folder](15-week-15-secure-mobile-development/) |
| 16 | Final Project Expo | ⏳ Belum | [Folder](16-week-16-final-project-expo/) |

---

## Minggu 1 — Highlight

### Mini Assignment: Aplikasi Profil Mahasiswa
- **NIM:** `244107020030` ditampilkan sebagai badge biru
- **Widget tambahan:** `_InfoCard` reusable untuk Program Studi, Angkatan, Minat Utama, Platform
- **Test:** 8 widget tests memverifikasi nama, NIM, AppBar, ikon, dan struktur widget
- **Screenshot:** tersedia di `01-week-1.../screenshots/`

### Refleksi Kunci Minggu 1
1. **Native vs Cross-platform** → Pilih native untuk performa kritis & API platform terbaru; Flutter untuk produktivitas tim & codebase tunggal
2. **State & Widget Tree** → `UI = f(state)` — setState() memicu rebuild, Flutter diff tree untuk update minimal
3. **Commit Disiplin** → Commit kecil + pesan Conventional Commits = portfolio profesional + kolaborasi tim yang efektif

---

## Minggu 2 — Highlight

### Tugas Utama: Academic Overview & Dashboard Responsif
- **Layout Responsif:** Menggunakan `LayoutBuilder` dengan breakpoint `700px` (`kWideBreakpoint`) untuk beralih antara 1 kolom (layar sempit) dan 2 kolom (layar lebar).
- **Interaktivitas Tema:** Implementasi `StatefulWidget` dengan `CupertinoSwitch` untuk mengganti tema terang dan gelap secara *real-time*.
- **Aksesibilitas & Reusable Widget:** Ekstraksi komponen kartu menjadi widget `InfoCard` serta penambahan `Semantics` untuk *screen reader*.
- **Testing & Analisis:** Berhasil melewati verifikasi `flutter analyze` tanpa error serta lulus seluruh widget test di folder `test/`.

### Refleksi & Referensi Minggu 2
1. **Imperative vs Declarative UI** → Imperative mengubah UI langkah demi langkah secara manual; Declarative merekonstruksi UI secara reaktif berdasarkan state saat ini (`UI = f(state)`).
2. **Peran Expanded** → Sangat membantu dalam membagi ruang proporsional di dalam `Row`/`Column`, namun memicu error constraint unconstrained jika diletakkan di dalam container scroll horizontal/vertikal yang tak bertepi.
3. **Breakpoint & Theme** → Memastikan adaptasi visual optimal di berbagai ukuran perangkat serta meningkatkan kenyamanan dan aksesibilitas pengguna.

---

## Minggu 3 — Highlight

### Tugas Utama: Navigation & State Management
- **Routing Deklaratif:** Integrasi `go_router` untuk menghubungkan navigasi statis dan jalur parameter dalam aplikasi.
- **Manajemen State Terpusat:** Penanaman arsitektur `Riverpod` via `ProviderScope` untuk memastikan ketersediaan akses data skala global.
- **Transisi Dinamis:** Pemisahan fungsional kalkulasi hitungan dan perpindahan warna layar menuju pengontrol state tersendiri.
- **Testing & Ekstraksi Fungsi:** Sistem terbukti aman dari *error linter* dan sukses meloloskan komputasi pengujian otomatis `flutter test`.

### Refleksi Kunci Minggu 3
1. **Konsistensi Layar:** Mempertahankan riwayat informasi sebelumnya dengan tambahan ikon berputar jauh lebih baik daripada layar kosong untuk mencegah kepanikan dari sisi visual pemakai.
2. **Keunggulan Deklaratif GoRouter:** Routing terpusat memangkas resiko jalan buntu dari riwayat tumpukan halaman yang umumnya terjadi pada cara pemanggilan tradisional.

---

## Minggu 4 — Highlight

### Tugas Utama: Networking & REST API
- **Klien API Terpusat:** Implementasi kerangka pengatur jaringan terpusat pada antarmuka `Dio` untuk menetapkan url dasar dan penanganan pembatas waktu.
- **Model JSON Defensive:** Perlindungan proses bongkar *payload* dengan metode nilai ganti alternatif sehingga data yang hampa dapat terselamatkan.
- **Paginasi Gulir Berulang:** Adopsi penarikan lanjutan secara reaktif saat pandangan gulir halaman mulai menemui pinggiran ujung tumpukan visual.
- **Pemetaan Kesalahan Berbahasa:** Ekstraksi status error ke dalam kalimat penjelas informatif.

### Refleksi Kunci Minggu 4
1. **Isolasi Repository:** Pelarangan interaksi langsung antara antarmuka dan penarik data `Dio` menyelamatkan seluruh perakitan apabila pihak penyedia server mengubah kerangka datanya.
2. **Defensive Casting:** Menerapkan skema mitigasi secara dini mencegah komplikasi fatal berujung terminasi paksa di sisi pengguna saat variabel dihilangkan diam-diam.

---


---

## Minggu 5 — Highlight

### Tugas Utama: Local Storage & Offline First
- **Preferensi Ringkas:** Penempatan tombol perpindahan mode visual disematkan menembus penutupan aplikasi dengan memanfaatkan *SharedPreferences*.
- **Database Relasional:** Konstruksi entitas lokal mengandalkan `sqflite` (SQLite) agar proses memori terkontrol tanpa risiko kepenuhan kapasitas (OOM).
- **Asinkron Latar Belakang:** Penerapan metode *AsyncNotifier* (Riverpod) demi menahan aliran unggah ke awan secara tak kentara (*background sync*).
- **Skenario Tahan Banting:** Berhasil menekan risiko layar *blank/loading* saat modul jaringan ditutup secara paksa.

### Refleksi Kunci Minggu 5
1. **SharedPreferences vs SQLite:** Pemakaian SharedPreferences pada data skala relasional json ribuan entitas tidak dapat ditoleransi karena arsitekturnya yang merender seluruh data ke memori RAM sekali muat.
2. **Defensive Offline:** Memprioritaskan penampakan layar lokal (*cache-first*) mencegah pengguna merasa aplikasinya tersendat maupun lumpuh secara fungsionalitas.

---

## Minggu 6 — Highlight

### Tugas Utama: Authentication, Security & FCM
- **Token JWT Terselubung:** Isolasi parameter token sensitif rahasia ke ranah native enkripsi Keychain/Keystore (modul *flutter_secure_storage*).
- **Siklus Hidup Notifikasi:** Penanganan *deep linking* dari notifikasi *Push* FCM menembus tiga lapis keamanan kesadaran perangkat (Foreground, Background, dan Terminated).
- **Pengunci Antarmuka:** Modul *GoRouter Redirect Guard* menyaring identitas anonim sebelum membiarkan mereka melenggang menuju halaman rumah utama.
- **Penyegar Otomatis:** Perancangan modul tangkapan pada Dio (Interceptor) merespons error 401 dan melakukan injeksi silang penggantian Token secara senyap ke server backend tiruan.

### Refleksi Kunci Minggu 6
1. **Rahasia Identitas:** Menyimpan tiket otentikasi di repositori yang tak ber-enkripsi (*plain-text*) adalah bencana maut bagi aplikasi standar industri/perbankan.
2. **Segmentasi Saluran Komunikasi FCM:** Memisahkan jalur berita umum (*Topic*) dari jalur berita rahasia (*Device Token*) menyehatkan infrastruktur dan efisiensi *bandwith* notifikasi skala masif.

*Diperbarui: 30 November 2026*
## Minggu 7 — Highlight

### Tugas Utama: Clean Architecture
- **Feature-First:** Fitur `auth`, `announcement`, dan `notes` dipecah menjadi tiga lapisan (`presentation`, `domain`, `data`).
- **Domain Steril:** *Entity*, *Use Case*, dan kontrak *Repository* bebas dari impor Flutter, Dio, dan SQLite, dibuktikan lewat `grep`.
- **Failure Terpusat:** Seluruh error infrastruktur diterjemahkan menjadi *Sealed Class* `Failure` di *Domain Layer*.
- **Dart Records:** Nilai balik ganda sukses/gagal memakai `({T? data, Failure? failure})` tanpa *package* tambahan seperti `dartz`.
- **Testing:** 11 unit test lulus memakai `FakeRepository` tanpa menyentuh database maupun jaringan.

### Refleksi Kunci Minggu 7
1. **Interface di Domain:** Kontrak *Repository* harus tinggal di *Domain* agar *Use Case* tidak perlu mengimpor *Data Layer*, sehingga *Dependency Rule* tetap terjaga dan *mocking* tetap mudah.
2. **Kapan Use Case Perlu:** *Use Case* wajib saat operasi melibatkan lebih dari satu *Repository* atau logika bisnis kompleks. Untuk CRUD satu baris murni, *Notifier* boleh memanggil *Repository* langsung.

---

## Minggu 8 — Highlight

### Tugas Utama: Mid Project Review & Code Review
- **Git Flow:** `develop` dibuat sebagai target default PR, dengan branch `chore/*`, `style/*`, `feat/*`, `fix/*`, dan `docs/*` berumur pendek.
- **Issue dan PR Asli:** Dua issue (#1, #2) dan lima Pull Request (#3 sampai #7) di-merge ke `develop`, lalu dirilis ke `main` lewat PR #8.
- **Validasi Judul:** `AddNote` di *Domain Layer* menolak judul kosong dengan `ValidationFailure`, diuji lewat tiga unit test.
- **Perbaikan Route:** `AppRoutes.announcementDetailPath()` menggantikan string literal yang salah escape sehingga halaman detail kembali terbuka.
- **Mesin Hijau:** `flutter analyze` bersih, `dart format` nol perubahan, 19 tes lulus, dan workflow CI GitHub Actions sukses dalam 1 menit 18 detik.
- **Bug Nyata Ditemukan:** Controller dialog di-*dispose* saat animasi keluar sehingga memicu `'_dependents.isEmpty': is not true`, diperbaiki dengan memindahkan controller ke `StatefulWidget` dialog.

### Refleksi Kunci Minggu 8
1. **Approve Bertanggung Jawab:** Reviewer wajib membuka diff, menjalankan mesin, dan menguji manual. Dua dari tiga bug Minggu 8 tidak akan terlihat lewat `analyze` maupun `test`.
2. **Batas Request Changes:** Wajib `request changes` untuk kebenaran yang terlihat pengguna, pelanggaran *dependency rule*, dan test jalur gagal yang hilang. Temuan gaya diserahkan ke `dart format` dan CI.

---

## Minggu 9 — Highlight

### Tugas Utama: AI-Assisted Development / Vibe Coding
- **Prompt 5 Slot:** Peran, konteks, tugas, batas, dan format output disusun eksplisit agar AI tidak melebar ke fitur lain.
- **Pencarian Catatan:** `SearchNotes` di *Domain Layer* mencocokkan judul dan isi, tidak membedakan huruf besar/kecil, dan mengabaikan spasi tepi.
- **Empty State Kontekstual:** Pesan berbeda untuk "belum ada catatan" dan "tidak ada hasil untuk kata kunci tertentu".
- **Halusinasi Terbukti:** Klaim AI bahwa `contains` sudah *case-insensitive* dibantah lewat test merah (`Expected: length of 2, Actual: []`).
- **Verifikasi Mesin:** `flutter analyze` bersih, `dart format` nol perubahan, 27 tes lulus, dan *Domain* tetap steril dari impor framework.

### Refleksi Kunci Minggu 9
1. **Test Merah sebagai Bukti:** Klaim AI baru bisa disebut salah setelah ada test yang gagal. Tanpa itu, verifikasi hanya asumsi.
2. **Batas Prompt Menentukan Kualitas:** Larangan mengubah arsitektur dan batas 80 baris membuat output AI mudah direview dan langsung bisa diuji.

---

## Minggu 10 — Highlight

### Tugas Utama: Integrasi Fitur AI
- **Chat Asisten Kampus:** Integrasi Gemini `gemini-3.8-flash` dengan `streamGenerateContent` dan parsing SSE.
- **Kunci Aman:** API key disimpan di `flutter_secure_storage` dan dikirim lewat header `x-goog-api-key`, bukan *query string*.
- **Privasi Berlapis:** `RedactSensitive` menyamarkan NIK, nomor HP, dan email sebelum request.
- **Hemat Kuota:** `AiCache` dengan TTL 1 hari plus batas 10 permintaan per sesi.
- **Tahan Gangguan:** Pemetaan status 401/403, 404, 429, 503, *retry* 3x untuk 503, dan Mode Demo saat key kosong.

### Refleksi Kunci Minggu 10
1. **Menunggu adalah UX:** Gelembung `...` muncul segera agar pengguna tahu sistem bekerja, dan jawaban ditampilkan bertahap.
2. **Fallback Menentukan Kualitas:** Fitur AI terasa seperti produk ketika tetap berguna saat API lambat, menolak, atau tidak tersedia.

---

## Minggu 11 — Highlight

### Tugas Utama: Performance Optimization
- **Pengukuran Objektif:** `FrameTimingRecorder` mencatat `build`, `raster`, dan `total` setiap frame pada build profile di Pixel 8.
- **Baseline Jujur:** 111 frame dengan rata-rata raster 16,50 ms dan 93,7% frame melewati anggaran 16,67 ms.
- **Delapan Optimasi:** widget `const` terpisah, `ListView.builder` + `itemExtent`, `RepaintBoundary`, Riverpod `select`, paginasi `_limit`/`_start`, cache *stale-while-revalidate*, `RefreshIndicator`, dan alat ukur frame.
- **Hasil Terukur:** raster turun 49,6% (16,50 menjadi 8,32 ms), total turun 42,3%, jank turun dari 93,7% ke 37,1%.
- **Trade-off Diakui:** PSS naik 5,2% karena cache, dicatat eksplisit di `docs/performance-report.md`.

### Refleksi Kunci Minggu 11
1. **Raster, bukan Build:** Perbaikan terbesar datang dari `itemExtent` dan `RepaintBoundary` karena bottleneck ada di GPU thread, bukan di `build`.
2. **Bukti, Bukan Rasa:** Optimasi hanya sah bila diukur pada skenario dan perangkat yang sama, dengan metrik yang sama.

---

---

---

## Minggu 12 - Highlight

### Tugas Utama: Testing & Quality Assurance
- **65 Tes Hijau:** 57 tes lama dari Minggu 11 ditambah 8 tes baru untuk login, dialog catatan, dan state halaman pengumuman.
- **Fake Repository:** Autentikasi, catatan, dan pengumuman diuji tanpa jaringan maupun SQLite asli.
- **Widget Test:** Validasi judul kosong, loading login, error kredensial, serta state loading/error pengumuman.
- **Integration Test:** Alur login sampai catatan tersimpan berjalan di emulator Pixel 8.
- **Coverage:** 318 dari 471 baris atau 67,52%, dengan cabang yang belum tercakup dicatat jujur.

### Refleksi Kunci Minggu 12
1. **Test sebagai Pengunci Perilaku:** Test yang tidak akan gagal saat fitur rusak tidak memberi perlindungan.
2. **Fake untuk Determinisme:** Dependensi luar diganti fake agar test cepat, stabil, dan bisa dipaksa gagal.

---

## Minggu 13 - Highlight

### Tugas Utama: CI/CD & Automation
- **Workflow CI:** Format, analyze, test, build APK/AAB, dan upload artefak dalam satu pipeline.
- **Versi 1.1.0+2:** Semantic versioning diterapkan dan diverifikasi lewat `dumpsys package` di perangkat.
- **Artefak Nyata:** APK 51,05 MB dan AAB 50,21 MB dengan checksum SHA-256.
- **Izin Minimum:** `contents: read` dan `concurrency` membatasi akses serta run usang.
- **Temuan Nyata:** Build release gagal login karena izin `INTERNET` hanya ada di manifest debug; diperbaiki di manifest utama.

### Refleksi Kunci Minggu 13
1. **CI Bukan Pengganti Uji Perangkat:** Build yang lolos kompilasi belum tentu bisa login di release.
2. **Versi Harus Bisa Ditelusuri:** Commit, versi, build number, dan artefak harus saling terhubung.

---

## Minggu 14 - Highlight

### Tugas Utama: Deployment & Monitoring
- **Kandidat 1.2.0+3:** APK 52,23 MB dan AAB 52,21 MB, dipasang pada emulator Pixel 8.
- **Crashlytics:** Dashboard menampilkan issue `Monitoring.recordTestError` non-fatal pada versi `1.2.0 (3)`, 2 event / 2 installation ID.
- **Analytics:** Event `beta_feedback_sent` muncul di DebugView dan hanya membawa `screen_name`, tanpa data pribadi.
- **Fallback Lokal:** Aplikasi tetap berjalan bila Firebase gagal diinisialisasi.
- **Keputusan Jujur:** Beta internal dilanjutkan, rilis publik ditahan karena signing, dashboard, dan tester eksternal belum siap.

### Refleksi Kunci Minggu 14
1. **Bukti Mengalahkan Klaim:** Dashboard membuktikan event dan error diterima; HTTP 204 di logcat tetap milik Analytics, bukan Crashlytics.
2. **Keterbatasan Harus Ditulis:** Dashboard dan Play Console tidak tersedia, dan itu dicatat, bukan ditutupi.

---

## Minggu 15 - Highlight

### Tugas Utama: Secure Mobile Development
- **Threat Model:** 6 aset, 6 aktor, 7 jalur serangan, dan 9 risiko berprioritas di `docs/threat-model.md`.
- **Security Review:** 6 temuan dengan bukti, dampak, mitigasi, dan status di `docs/security-review.md`.
- **Risk Register:** 8 risiko, termasuk 3 risiko yang diterima dengan justifikasi tertulis.
- **Redaksi Log:** `SecureLog` menyamarkan NIK, nomor HP, email, JWT, API key, dan parameter URL bertanda tangan; log nonaktif di release.
- **Hardening Android:** `allowBackup=false`, `usesCleartextTraffic=false`, `networkSecurityConfig` eksplisit, dan `FLAG_SECURE` terarah pada layar sensitif.
- **Build Terobfuscate:** APK 49,20 MB dengan `--obfuscate --split-debug-info`, SHA-256 `CAD72C6D...60EBD8`.
- **Bukti Nyata:** `run-as` membuktikan token tidak ada di SharedPreferences, dan `aapt2` membuktikan atribut manifest release.

### Refleksi Kunci Minggu 15
1. **Bukti Mengalahkan Keyakinan AI:** Dua temuan AI yang paling yakin justru salah, dibantah isi file pada perangkat dan dokumentasi paket.
2. **Risiko Diterima Harus Ditulis:** Firebase client key, otorisasi klien, dan tanpa pinning diterima dengan pemicu peninjauan ulang, bukan diabaikan.