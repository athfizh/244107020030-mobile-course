// Implementasi kontrak AuthRepository yang didefinisikan domain.
// Boleh menyentuh Dio, flutter_secure_storage, dsb.

import 'package:dio/dio.dart';

import '../../../../core/app_config.dart';
import '../../domain/entities/session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/session_model.dart';
import '../token_store.dart';

class AuthRepositoryImpl implements AuthRepository {
  final TokenStore _tokenStore;
  late final Dio _dio;

  AuthRepositoryImpl({TokenStore? tokenStore, Dio? dio})
    : _tokenStore = tokenStore ?? const SecureTokenStore() {
    _dio =
        dio ??
        Dio(
          BaseOptions(
            baseUrl: 'https://reqres.in/api',
            connectTimeout: AppConfig.connectTimeout,
            receiveTimeout: AppConfig.receiveTimeout,
          ),
        );
  }

  @override
  Future<Session> login({
    required String email,
    required String password,
  }) async {
    // Simulasi login dengan endpoint publik reqres.in (mengembalikan token)
    final response = await _dio.post(
      '/login',
      data: {'email': email, 'password': password},
    );

    // reqres.in mengembalikan {token: "..."}; kita bungkus sebagai Session
    final rawToken = response.data['token'] as String? ?? 'mock-access';
    final model = SessionModel(
      accessToken: rawToken,
      refreshToken: 'mock-refresh-$rawToken',
    );

    // Token hanya disimpan pada secure storage, tidak pernah di log.
    await _tokenStore.save(model.accessToken, model.refreshToken);

    return model.toEntity();
  }

  @override
  Future<String?> getAccessToken() => _tokenStore.readAccess();

  @override
  Future<void> clearTokens() => _tokenStore.clear();
}
