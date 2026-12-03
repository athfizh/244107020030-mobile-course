# Refleksi - Minggu 15: Secure Mobile Development

**Nama:** Athaulla Hafizh  
**NIM:** 244107020030  
**Tanggal:** 30 November 2026

---

## 1. Risiko keamanan apa yang paling berdampak pada aplikasi Anda dan mengapa?
Risiko yang paling berdampak adalah otorisasi yang hanya berada di klien (R3). Aplikasi menyimpan token dengan aman dan menolak cleartext, tetapi semua keputusan "siapa boleh mengakses apa" masih bergantung pada backend tiruan yang tidak memeriksa kepemilikan objek. Penyerang yang sudah login bisa mengubah ID pada request dan membaca data pengguna lain bila backend nyata tidak memvalidasi. Ini lebih berbahaya daripada token bocor, karena kebocoran token hanya mengenai satu pengguna, sedangkan otorisasi yang hilang mengenai semua pengguna sekaligus.

## 2. Kontrol mana yang gagal atau belum ada, dan bagaimana Anda memprioritaskan perbaikannya?
Kontrol yang benar-benar gagal ada dua: log mentah (SEC-001) dan backup terbuka (SEC-002). Keduanya berprioritas tinggi karena bisa dieksploitasi tanpa perangkat ter-*root* dan tanpa membongkar APK. Saya urutkan berdasarkan kemudahan eksploitasi dikali dampak: log dan backup lebih dulu karena cukup dengan `adb`, lalu konfigurasi jaringan (SEC-003), lalu proteksi layar (SEC-006). Firebase key (SEC-004) sengaja ditunda karena perbaikannya bukan di kode, melainkan di Google Cloud Console.

## 3. Bagian mana dari hasil AI yang Anda tolak setelah verifikasi, dan apa alasannya?
Saya menolak dua temuan AI yang paling yakin: klaim bahwa `flutter_secure_storage` menulis plaintext tanpa opsi tambahan, dan usulan mengganti ke enkripsi AES manual. Yang pertama dibantah dengan membaca file pada perangkat lewat `run-as`; isinya ciphertext dan pencarian plaintext tidak menemukan apa pun. Yang kedua ditolak karena bertentangan dengan M10 dan pedoman paket: kriptografi buatan sendiri memindahkan risiko dari library yang teruji ke kode yang belum teruji. Saya juga menolak saran validasi email di klien, karena validasi keamanan wajib di server dan menambalnya di klien hanya memberi rasa aman palsu.

## 4. Risiko sisa apa yang Anda terima, dan dengan justifikasi apa?
Tiga risiko diterima: R2 (Firebase client key), R3 (otorisasi klien), dan R4 (tanpa pinning). Ketiganya punya pola sama: perbaikan sejati berada di luar kode aplikasi. R2 butuh akses Google Cloud Console untuk membatasi key per package dan SHA-1 serta mengaktifkan App Check. R3 butuh backend milik sendiri. R4 butuh CA milik sendiri dan rencana rotasi; mem-pin CA pihak ketiga justru melanggar pedoman modul dan berisiko memutus akses seluruh pengguna saat sertifikat berganti. Menerima risiko di sini berarti mencatatnya eksplisit beserta pemicu peninjauan ulang, bukan melupakannya.
