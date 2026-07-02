import 'package:catalyst/core/keys/cache_constant.dart';
import 'package:catalyst/core/utils/secure_storage_service.dart';

class SessionService {
  final SecureStorageService secureStorage;

  SessionService({required this.secureStorage});

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
  }) async {
    await secureStorage.write(key: Constant.tokenKey, value: accessToken);

    await secureStorage.write(
      key: Constant.refreshTokenKey,
      value: refreshToken,
    );
  }

  Future<void> clearSession() async {
    await secureStorage.delete(Constant.tokenKey);

    await secureStorage.delete(Constant.refreshTokenKey);
  }

  Future<String?> getAccessToken() {
    return secureStorage.read(Constant.tokenKey);
  }

  Future<String?> getRefreshToken() {
    return secureStorage.read(Constant.refreshTokenKey);
  }

  Future<bool> isAuthenticated() async {
    final token = await getAccessToken();

    return token != null && token.isNotEmpty;
  }
}
