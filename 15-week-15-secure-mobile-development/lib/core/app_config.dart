/// Konfigurasi aplikasi yang diberikan saat build.
///
/// Nilai di sini adalah **konfigurasi**, bukan rahasia. `--dart-define` ikut
/// terkompilasi ke aplikasi dan dapat diekstrak dari binary, sehingga API key
/// atau kredensial tidak boleh diletakkan di sini. Rahasia sejati hanya boleh
/// hidup di backend perantara atau di secure storage milik perangkat.
class AppConfig {
  const AppConfig._();

  /// Base URL API. Dapat dioverride saat build:
  /// `flutter build appbundle --release --dart-define=API_BASE_URL=...`
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://jsonplaceholder.typicode.com',
  );

  /// Menandai build release agar UI tidak menampilkan jejak debug.
  static const isProduction = bool.fromEnvironment('dart.vm.product');

  /// Batas waktu jaringan yang dipakai bersama.
  static const connectTimeout = Duration(seconds: 10);
  static const receiveTimeout = Duration(seconds: 15);

  /// Nilai efektif untuk laporan review keamanan.
  static Map<String, String> get inventory => {
    'apiBaseUrl': apiBaseUrl,
    'mode': isProduction ? 'release' : 'debug/profile',
    'connectTimeout': '${connectTimeout.inSeconds}s',
    'receiveTimeout': '${receiveTimeout.inSeconds}s',
  };
}
