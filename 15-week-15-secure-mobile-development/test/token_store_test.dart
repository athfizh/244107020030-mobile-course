import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure/features/auth/data/token_store.dart';

/// Implementasi palsu untuk membuktikan siklus hidup token tanpa perangkat.
class FakeTokenStore implements TokenStore {
  String? _access;
  String? _refresh;

  @override
  Future<void> save(String access, String refresh) async {
    _access = access;
    _refresh = refresh;
  }

  @override
  Future<String?> readAccess() async => _access;

  @override
  Future<String?> readRefresh() async => _refresh;

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
  }
}

void main() {
  group('TokenStore lifecycle', () {
    test('token tersimpan bisa dibaca kembali', () async {
      final store = FakeTokenStore();
      await store.save('access-1', 'refresh-1');

      expect(await store.readAccess(), 'access-1');
      expect(await store.readRefresh(), 'refresh-1');
    });

    test('logout menghapus access dan refresh sekaligus', () async {
      final store = FakeTokenStore();
      await store.save('access-1', 'refresh-1');

      await store.clear();

      expect(await store.readAccess(), isNull);
      expect(await store.readRefresh(), isNull);
    });

    test('penyimpanan ulang menimpa token lama', () async {
      final store = FakeTokenStore();
      await store.save('access-1', 'refresh-1');
      await store.save('access-2', 'refresh-2');

      expect(await store.readAccess(), 'access-2');
      expect(await store.readRefresh(), 'refresh-2');
    });

    test('store kosong mengembalikan null, bukan string kosong', () async {
      final store = FakeTokenStore();

      expect(await store.readAccess(), isNull);
      expect(await store.readRefresh(), isNull);
    });
  });
}
