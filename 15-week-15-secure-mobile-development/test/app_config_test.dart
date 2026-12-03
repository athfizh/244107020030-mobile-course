import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure/core/app_config.dart';

void main() {
  group('AppConfig', () {
    test('base URL memiliki skema HTTPS', () {
      expect(AppConfig.apiBaseUrl.startsWith('https://'), isTrue);
    });

    test('inventaris memuat kunci yang diaudit', () {
      final inventory = AppConfig.inventory;

      expect(inventory.containsKey('apiBaseUrl'), isTrue);
      expect(inventory.containsKey('mode'), isTrue);
      expect(inventory.containsKey('connectTimeout'), isTrue);
      expect(inventory.containsKey('receiveTimeout'), isTrue);
    });

    test('inventaris tidak memuat nilai rahasia', () {
      final values = AppConfig.inventory.values.join(' ').toLowerCase();

      expect(values.contains('api_key'), isFalse);
      expect(values.contains('secret'), isFalse);
      expect(values.contains('password'), isFalse);
      expect(values.contains('token'), isFalse);
    });

    test('timeout jaringan bernilai positif dan wajar', () {
      expect(AppConfig.connectTimeout.inSeconds, greaterThan(0));
      expect(AppConfig.receiveTimeout.inSeconds, greaterThan(0));
      expect(AppConfig.connectTimeout.inSeconds, lessThanOrEqualTo(30));
    });
  });
}
