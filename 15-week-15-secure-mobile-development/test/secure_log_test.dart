import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure/core/secure_log.dart';

void main() {
  group('SecureLog.redact', () {
    test('menyamarkan NIK 16 digit', () {
      expect(SecureLog.redact('NIK 3573012345678901'), 'NIK [NIK]');
    });

    test('menyamarkan nomor HP berawalan 08', () {
      expect(SecureLog.redact('HP 081234567890'), 'HP [NO_HP]');
    });

    test('menyamarkan alamat email', () {
      expect(
        SecureLog.redact('kirim ke atha@kampus.ac.id'),
        'kirim ke [EMAIL]',
      );
    });

    test('menyamarkan JWT bearer token', () {
      const jwt =
          'Bearer eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.abc123def456';
      final result = SecureLog.redact('Authorization: $jwt');

      expect(result.contains('eyJhbGciOiJIUzI1NiJ9'), isFalse);
      expect(result, contains('[TOKEN]'));
    });

    test('menyamarkan API key berscope', () {
      final result = SecureLog.redact(
        'key AIzaSyDEMO0PLACEHOLDER0VALUE000000000000',
      );

      expect(result.contains('DEMO0PLACEHOLDER0VALUE'), isFalse);
      expect(result, contains('[SECRET]'));
    });

    test('menyamarkan parameter URL bertanda tangan', () {
      final result = SecureLog.redact(
        'GET https://api.example.com/x?token=rahasia123&size=2',
      );

      expect(result.contains('rahasia123'), isFalse);
      expect(result, contains('token=[REDACTED]'));
      expect(result, contains('size=2'));
    });

    test('teks biasa tidak berubah', () {
      const plain = 'Memuat daftar pengumuman';
      expect(SecureLog.redact(plain), plain);
    });

    test('beberapa data sensitif sekaligus disamarkan', () {
      final result = SecureLog.redact(
        'NIK 3573012345678901 HP 081234567890 email a@b.co',
      );

      expect(result, contains('[NIK]'));
      expect(result, contains('[NO_HP]'));
      expect(result, contains('[EMAIL]'));
      expect(result.contains('3573012345678901'), isFalse);
      expect(result.contains('081234567890'), isFalse);
      expect(result.contains('a@b.co'), isFalse);
    });
  });
}
