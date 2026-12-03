import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Kontrak penyimpanan token.
///
/// Abstraksi ini memungkinkan pengujian tanpa menyentuh Keystore/Keychain
/// dan memudahkan penggantian implementasi bila diperlukan.
abstract interface class TokenStore {
  Future<void> save(String access, String refresh);
  Future<String?> readAccess();
  Future<String?> readRefresh();
  Future<void> clear();
}

/// Implementasi aman berbasis `flutter_secure_storage`.
///
/// Android memakai Keystore, iOS memakai Keychain. Nilai tidak pernah
/// ditulis ke SharedPreferences maupun file biasa.
class SecureTokenStore implements TokenStore {
  const SecureTokenStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  static const _kAccess = 'access_token';
  static const _kRefresh = 'refresh_token';

  @override
  Future<void> save(String access, String refresh) async {
    await _storage.write(key: _kAccess, value: access);
    await _storage.write(key: _kRefresh, value: refresh);
  }

  @override
  Future<String?> readAccess() => _storage.read(key: _kAccess);

  @override
  Future<String?> readRefresh() => _storage.read(key: _kRefresh);

  @override
  Future<void> clear() async {
    await _storage.delete(key: _kAccess);
    await _storage.delete(key: _kRefresh);
  }
}
