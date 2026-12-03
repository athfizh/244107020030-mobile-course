import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Pencatat log yang menyamarkan data sensitif dan hanya aktif saat debug.
///
/// Tujuan: mencegah token, NIK, nomor HP, email, dan URL bertanda tangan
/// muncul pada logcat maupun screenshot. Semua pemanggilan log di aplikasi
/// harus melewati kelas ini, bukan `print`/`debugPrint` langsung.
class SecureLog {
  const SecureLog._();

  static final _tokenLike = RegExp(
    r'\b(?:Bearer\s+)?[A-Za-z0-9\-_]{20,}\.[A-Za-z0-9\-_]{10,}\.[A-Za-z0-9\-_]{10,}\b',
  );
  static final _longSecret = RegExp(r'\b(?:AQ\.|AIza)[A-Za-z0-9\-_.]{15,}\b');
  static final _nik = RegExp(r'\b\d{16}\b');
  static final _phone = RegExp(r'\b08\d{8,11}\b');
  static final _email = RegExp(r'[\w.+-]+@[\w-]+\.[\w.]+');
  static final _signedUrl = RegExp(
    r'([?&](?:key|token|signature|sig|access_token|api_key)=)[^&\s]+',
    caseSensitive: false,
  );

  /// Menyamarkan nilai sensitif pada teks apa pun.
  static String redact(String input) {
    var out = input;
    out = out.replaceAllMapped(_signedUrl, (m) => '${m[1]}[REDACTED]');
    out = out.replaceAll(_tokenLike, '[TOKEN]');
    out = out.replaceAll(_longSecret, '[SECRET]');
    out = out.replaceAll(_nik, '[NIK]');
    out = out.replaceAll(_phone, '[NO_HP]');
    out = out.replaceAll(_email, '[EMAIL]');
    return out;
  }

  /// Log debug yang sudah tersamarkan. Tidak menghasilkan apa pun pada release.
  static void debug(String message, {String name = 'app'}) {
    if (!kDebugMode) return;
    developer.log(redact(message), name: name);
  }

  /// Log error yang sudah tersamarkan. Hanya aktif pada mode debug/profile.
  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String name = 'app',
  }) {
    if (kReleaseMode) return;
    developer.log(
      redact(message),
      name: name,
      error: error == null ? null : redact('$error'),
      stackTrace: stackTrace,
    );
  }
}
